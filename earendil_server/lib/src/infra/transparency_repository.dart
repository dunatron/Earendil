import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../connectors/au_asic_connector.dart';
import '../connectors/connector_registry.dart';
import '../connectors/gleif_connector.dart';
import '../connectors/us_sec_edgar_connector.dart';
import '../connectors/uk_ofsi_sanctions_connector.dart';
import '../connectors/un_sanctions_connector.dart';
import '../domain/search/search_ranker.dart';
import '../connectors/us_ofac_sdn_connector.dart';
import '../domain/screening/sanctions_screening_engine.dart';
import '../domain/export/bods_v04_exporter.dart';
import '../connectors/registry_connector.dart';
import '../connectors/sandbox_transparency_fixtures.dart';
import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import '../domain/resolution/entity_resolution_engine.dart';
import '../generated/protocol.dart';

/// PostgreSQL persistence & live/sandbox connector hydration service for Earendil.
class TransparencyRepository {
  const TransparencyRepository();

  /// Idempotently ingests a [ConnectorFetchResult] into PostgreSQL, recording
  /// the immutable [SourceAssertion] and upserting entities, identifiers, and edges.
  Future<List<CanonicalEntity>> ingestFetchResult(
    Session session,
    ConnectorFetchResult result,
  ) async {
    if (result.entities.isEmpty && result.relationships.isEmpty) {
      return const [];
    }

    final assertion = await _upsertAssertion(session, result);
    final assertionId = assertion.id!;
    final savedEntities = <CanonicalEntity>[];

    for (final record in result.entities) {
      final entity = await _upsertEntityRecord(
        session,
        record: record,
        assertionId: assertionId,
      );
      if (entity != null) {
        savedEntities.add(entity);
      }
    }

    for (final rel in result.relationships) {
      await _upsertRelationship(
        session,
        rel: rel,
        assertionId: assertionId,
      );
    }

    return savedEntities;
  }

  /// Idempotently seeds the cross-border NZ/AU/UK sandbox group.
  Future<List<CanonicalEntity>> seedSandboxDemo(Session session) async {
    final saved = <CanonicalEntity>[];
    for (final result in SandboxTransparencyFixtures.buildSeedFetchResults()) {
      final ingested = await ingestFetchResult(session, result);
      saved.addAll(ingested);
    }
    return saved;
  }

  Future<SourceAssertion> _upsertAssertion(
    Session session,
    ConnectorFetchResult result,
  ) async {
    final existing = await SourceAssertion.db.findFirstRow(
      session,
      where: (t) =>
          t.sourceRegistry.equals(result.sourceRegistry) &
          t.payloadSha256.equals(result.payloadSha256),
    );
    if (existing != null) return existing;

    final payload = result.rawPayloadJson.length > 200000
        ? result.rawPayloadJson.substring(0, 200000)
        : result.rawPayloadJson;

    return SourceAssertion.db.insertRow(
      session,
      SourceAssertion(
        sourceRegistry: result.sourceRegistry,
        sourceUrl: result.sourceUrl,
        payloadSha256: result.payloadSha256,
        rawPayloadJson: payload,
        licenseId: result.licenseId,
        observedAt: result.observedAt,
        ingestedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<CanonicalEntity?> _upsertEntityRecord(
    Session session, {
    required ConnectorEntityRecord record,
    required UuidValue assertionId,
  }) async {
    if (record.identifiers.isEmpty) return null;

    CanonicalEntity? entity;
    for (final id in record.identifiers) {
      final existingId = await EntityIdentifier.db.findFirstRow(
        session,
        where: (t) =>
            t.country.equals(id.country) &
            t.scheme.equals(_toProtocolScheme(id.scheme)) &
            t.value.equals(id.normalizedValue),
      );
      if (existingId != null) {
        entity = await CanonicalEntity.db.findById(session, existingId.entityId);
        if (entity != null) break;
      }
    }

    if (entity == null &&
        record.entityKind != GraphEntityKind.naturalPerson &&
        EntityResolutionEngine.normalizeJurisdiction(record.primaryJurisdiction) !=
            'GLOBAL') {
      final protoKind = _toProtocolKind(record.entityKind);
      final localCandidates = await CanonicalEntity.db.find(
        session,
        where: (t) =>
            t.primaryJurisdiction.equals(record.primaryJurisdiction) &
            t.entityKind.equals(protoKind),
        limit: 400,
      );
      if (localCandidates.isNotEmpty) {
        final target = ResolutionCandidate(
          id: '__incoming__',
          canonicalName: record.canonicalName,
          jurisdiction: record.primaryJurisdiction,
          entityKind: record.entityKind,
          identifierKeys: {
            for (final id in record.identifiers)
              '${id.country}:${id.scheme.name}:${id.normalizedValue}',
          },
        );
        final best = EntityResolutionEngine.selectBestMatch(
          target,
          localCandidates.where((c) => c.id != null).map(
                (c) => ResolutionCandidate(
                  id: c.id!.toString(),
                  canonicalName: c.canonicalName,
                  jurisdiction: c.primaryJurisdiction,
                  entityKind: _toDomainKind(c.entityKind),
                ),
              ),
        );
        if (best != null) {
          entity = localCandidates.firstWhere(
            (c) => c.id?.toString() == best.candidate.id,
          );
        }
      }
    }

    final now = DateTime.now().toUtc();
    if (entity == null) {
      entity = await CanonicalEntity.db.insertRow(
        session,
        CanonicalEntity(
          canonicalName: record.canonicalName,
          legalForm: record.legalForm,
          primaryJurisdiction: record.primaryJurisdiction,
          status: record.status,
          entityKind: _toProtocolKind(record.entityKind),
          incorporatedAt: record.incorporatedAt,
          dissolvedAt: record.dissolvedAt,
          privacySuppressed: record.privacySuppressed,
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else if (entity.canonicalName != record.canonicalName ||
        entity.status != record.status ||
        entity.privacySuppressed != record.privacySuppressed ||
        (record.legalForm != null && entity.legalForm == null)) {
      entity = await CanonicalEntity.db.updateRow(
        session,
        entity.copyWith(
          canonicalName: record.canonicalName,
          status: record.status,
          legalForm: entity.legalForm ?? record.legalForm,
          incorporatedAt: entity.incorporatedAt ?? record.incorporatedAt,
          privacySuppressed: record.privacySuppressed,
          updatedAt: now,
        ),
      );
    }

    final entityId = entity.id!;
    for (var i = 0; i < record.identifiers.length; i++) {
      final id = record.identifiers[i];
      final protoScheme = _toProtocolScheme(id.scheme);
      final existing = await EntityIdentifier.db.findFirstRow(
        session,
        where: (t) =>
            t.country.equals(id.country) &
            t.scheme.equals(protoScheme) &
            t.value.equals(id.normalizedValue),
      );
      if (existing == null) {
        await EntityIdentifier.db.insertRow(
          session,
          EntityIdentifier(
            entityId: entityId,
            country: id.country,
            scheme: protoScheme,
            value: id.normalizedValue,
            status: record.status,
            isPrimary: i == 0,
            sourceAssertionId: assertionId,
          ),
        );
      }
    }

    return entity;
  }

  Future<void> _upsertRelationship(
    Session session, {
    required ConnectorRelationshipRecord rel,
    required UuidValue assertionId,
  }) async {
    final sourceId = rel.sourceIdentifier == null
        ? null
        : await _findEntityIdByIdentifier(session, rel.sourceIdentifier!);
    final targetId = await _findEntityIdByIdentifier(
      session,
      rel.targetIdentifier,
    );
    if (sourceId == null || targetId == null || sourceId == targetId) {
      return;
    }

    final relType = _toProtocolRelationshipType(rel.relationshipType);
    final existing = await OwnershipEdge.db.findFirstRow(
      session,
      where: (t) =>
          t.sourceEntityId.equals(sourceId) &
          t.targetEntityId.equals(targetId) &
          t.relationshipType.equals(relType),
    );
    if (existing != null) {
      if (existing.validFrom != rel.validFrom ||
          existing.validTo != rel.validTo ||
          existing.sharePctMin != rel.sharePctMin ||
          existing.sharePctMax != rel.sharePctMax ||
          existing.votingPctMin != rel.votingPctMin ||
          existing.votingPctMax != rel.votingPctMax ||
          existing.controlBasis != rel.controlBasis) {
        await OwnershipEdge.db.updateRow(
          session,
          existing.copyWith(
            sharePctMin: rel.sharePctMin,
            sharePctMax: rel.sharePctMax,
            votingPctMin: rel.votingPctMin,
            votingPctMax: rel.votingPctMax,
            controlBasis: rel.controlBasis,
            validFrom: rel.validFrom,
            validTo: rel.validTo,
            sourceAssertionId: assertionId,
          ),
        );
      }
      return;
    }

    await OwnershipEdge.db.insertRow(
      session,
      OwnershipEdge(
        sourceEntityId: sourceId,
        targetEntityId: targetId,
        relationshipType: relType,
        sharePctMin: rel.sharePctMin,
        sharePctMax: rel.sharePctMax,
        votingPctMin: rel.votingPctMin,
        votingPctMax: rel.votingPctMax,
        controlBasis: rel.controlBasis,
        assertionState: AssertionState.verified,
        validFrom: rel.validFrom,
        validTo: rel.validTo,
        sourceAssertionId: assertionId,
      ),
    );
  }

  Future<UuidValue?> _findEntityIdByIdentifier(
    Session session,
    NormalizedIdentifier id,
  ) async {
    final row = await EntityIdentifier.db.findFirstRow(
      session,
      where: (t) =>
          t.country.equals(id.country) &
          t.scheme.equals(_toProtocolScheme(id.scheme)) &
          t.value.equals(id.normalizedValue),
    );
    return row?.entityId;
  }

  /// Searches persisted entities by canonical name or identifier value.
  Future<List<EntitySearchResultDto>> searchLocal(
    Session session, {
    required String query,
    String? country,
    IdentifierScheme? scheme,
    EntityKind? kind,
    int limit = 20,
  }) async {
    final trimmed = query.trim();
    final matchedIds = <UuidValue>{};
    final orderedEntities = <CanonicalEntity>[];

    if (trimmed.isNotEmpty) {
      final cleanId =
          trimmed.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
      if (cleanId.length >= 4) {
        final idMatches = await EntityIdentifier.db.find(
          session,
          where: (t) {
            var cond = t.value.ilike('%$cleanId%');
            if (scheme != null) cond = cond & t.scheme.equals(scheme);
            return cond;
          },
          limit: (limit * 3).clamp(limit, 60),
        );
        for (final m in idMatches) {
          if (matchedIds.add(m.entityId)) {
            final e = await CanonicalEntity.db.findById(session, m.entityId);
            if (e != null &&
                !e.privacySuppressed &&
                _matchesFilters(e, country: country, kind: kind)) {
              orderedEntities.add(e);
            }
          }
        }
      }

      final nameMatches = await CanonicalEntity.db.find(
        session,
        where: (t) {
          var cond =
              (t.canonicalName.ilike('%$trimmed%') | t.legalForm.ilike('%$trimmed%')) &
              t.privacySuppressed.equals(false);
          if (country != null && country.trim().length == 2) {
            cond = cond &
                t.primaryJurisdiction.equals(country.trim().toUpperCase());
          }
          if (kind != null) {
            cond = cond & t.entityKind.equals(kind);
          }
          return cond;
        },
        orderBy: (t) => t.updatedAt.desc(),
        limit: (limit * 3).clamp(limit, 60),
      );
      for (final e in nameMatches) {
        if (e.id != null && matchedIds.add(e.id!)) {
          orderedEntities.add(e);
        }
      }
    } else {
      final recent = await CanonicalEntity.db.find(
        session,
        where: (t) {
          Expression cond = Constant.bool(true);
          if (country != null && country.trim().length == 2) {
            cond = cond &
                t.primaryJurisdiction.equals(country.trim().toUpperCase());
          }
          if (kind != null) {
            cond = cond & t.entityKind.equals(kind);
          }
          return cond;
        },
        orderBy: (t) => t.updatedAt.desc(),
        limit: limit,
      );
      orderedEntities.addAll(recent);
    }

    final poolLimit = trimmed.isEmpty ? limit : (limit * 3).clamp(limit, 60);
    final hydrated = await _hydrateSearchDtos(
      session,
      orderedEntities.take(poolLimit).toList(),
    );
    if (trimmed.isEmpty) {
      return hydrated.take(limit).toList();
    }
    final ranked = SearchRanker.rank<EntitySearchResultDto>(
      query: trimmed,
      candidates: [
        for (final dto in hydrated)
          SearchCandidate<EntitySearchResultDto>(
            payload: dto,
            canonicalName: dto.entity.canonicalName,
            legalForm: dto.entity.legalForm,
            status: dto.entity.status,
            identifierValues: [for (final id in dto.identifiers) id.value],
            identifierCount: dto.identifiers.length,
            edgeCount: dto.parentCount + dto.childCount,
            isSandboxData: dto.isSandbox,
            distinctRegistryCount: dto.identifiers
                .map((i) => i.sourceAssertionId)
                .toSet()
                .length
                .clamp(1, 10),
          ),
      ],
    );
    return ranked.take(limit).toList();
  }

  Future<List<EntitySearchResultDto>> _hydrateSearchDtos(
    Session session,
    List<CanonicalEntity> entities,
  ) async {
    final results = <EntitySearchResultDto>[];
    for (final entity in entities) {
      final id = entity.id;
      if (id == null) continue;
      final identifiers = await EntityIdentifier.db.find(
        session,
        where: (t) => t.entityId.equals(id),
      );
      final parentCount = await OwnershipEdge.db.count(
        session,
        where: (t) => t.targetEntityId.equals(id),
      );
      final childCount = await OwnershipEdge.db.count(
        session,
        where: (t) => t.sourceEntityId.equals(id),
      );

      String? sourceRegistry;
      String? licenseId;
      var isSandbox = false;
      if (identifiers.isNotEmpty) {
        final assertion = await SourceAssertion.db.findById(
          session,
          identifiers.first.sourceAssertionId,
        );
        if (assertion != null) {
          sourceRegistry = assertion.sourceRegistry;
          licenseId = assertion.licenseId;
          isSandbox = _isSandboxAssertion(assertion);
        }
      }

      results.add(
        EntitySearchResultDto(
          entity: _redactEntity(entity),
          identifiers: identifiers,
          parentCount: parentCount,
          childCount: childCount,
          sourceRegistry: sourceRegistry,
          licenseId: licenseId,
          isSandbox: isSandbox,
        ),
      );
    }
    return results;
  }

  bool _matchesFilters(
    CanonicalEntity e, {
    String? country,
    EntityKind? kind,
  }) {
    if (country != null &&
        country.trim().length == 2 &&
        e.primaryJurisdiction.toUpperCase() != country.trim().toUpperCase()) {
      return false;
    }
    if (kind != null && e.entityKind != kind) return false;
    return true;
  }

  /// Hydrates GLEIF Level 2 parent-child relationships on demand for an entity with an LEI.
  Future<void> hydrateGleifRelationships(
    Session session, {
    required UuidValue entityId,
    required GleifConnector gleif,
  }) async {
    final leiRow = await EntityIdentifier.db.findFirstRow(
      session,
      where: (t) =>
          t.entityId.equals(entityId) &
          t.scheme.equals(IdentifierScheme.gleifLei),
    );
    if (leiRow == null) return;

    final normLei = IdentifierNormalizer.normalize(
      country: 'GLOBAL',
      scheme: DomainIdentifierScheme.gleifLei,
      value: leiRow.value,
    );
    if (!normLei.isValid) return;

    final relResult = await gleif.fetchRelationships(normLei);
    await ingestFetchResult(session, relResult);
  }

  /// Hydrates US SEC EDGAR Form 10-K Exhibit 21 subsidiaries on demand for an entity with a US CIK.
  Future<void> hydrateSecEdgarSubsidiaries(
    Session session, {
    required UuidValue entityId,
    required UsSecEdgarConnector secEdgar,
  }) async {
    final cikRow = await EntityIdentifier.db.findFirstRow(
      session,
      where: (t) =>
          t.entityId.equals(entityId) &
          t.scheme.equals(IdentifierScheme.usCik),
    );
    if (cikRow == null) return;

    // Skip only when both subsidiaries AND Schedule 13G/13D beneficial owners
    // have already been checked for this SEC entity.
    final existingChildren = await OwnershipEdge.db.count(
      session,
      where: (t) => t.sourceEntityId.equals(entityId),
    );
    if (existingChildren > 0) {
      final existingS13Edges = await OwnershipEdge.db.count(
        session,
        where: (t) =>
            t.targetEntityId.equals(entityId) &
            t.relationshipType.equals(RelationshipType.shareholding),
      );
      if (existingS13Edges > 0) return;

      final recentSecAssertions = await SourceAssertion.db.find(
        session,
        where: (t) => t.sourceRegistry.equals('us_sec_edgar'),
        orderBy: (t) => t.observedAt.desc(),
        limit: 50,
      );
      final alreadyCheckedS13 = recentSecAssertions.any(
        (a) =>
            a.rawPayloadJson.contains('"cik":"${cikRow.value}"') &&
            a.rawPayloadJson.contains('"schedule13Checked":true'),
      );
      if (alreadyCheckedS13) return;
    }

    final normCik = IdentifierNormalizer.normalize(
      country: 'US',
      scheme: DomainIdentifierScheme.usCik,
      value: cikRow.value,
    );
    if (!normCik.isValid) return;

    final result = await secEdgar.lookupByIdentifier(
      normCik,
      includeRelationships: true,
    );
    await ingestFetchResult(session, result);
  }


  /// Reconciles cross-registry identifiers (e.g., US SEC CIK <-> GLEIF LEI) onto
  /// a single canonical entity using [EntityResolutionEngine], safely merging any
  /// local duplicate entity without losing identifiers, edges, or assertions.
  Future<CanonicalEntity?> reconcileCrossRegistryEntity(
    Session session, {
    required UuidValue entityId,
    required GleifConnector gleif,
    required UsSecEdgarConnector secEdgar,
  }) async {
    var entity = await CanonicalEntity.db.findById(session, entityId);
    if (entity == null || entity.entityKind == EntityKind.naturalPerson) {
      return entity;
    }

    final normJur = EntityResolutionEngine.normalizeJurisdiction(
      entity.primaryJurisdiction,
    );

    // 1. Consolidate any existing local duplicate in the same jurisdiction.
    if (normJur != 'GLOBAL') {
      final peers = await CanonicalEntity.db.find(
        session,
        where: (t) =>
            t.primaryJurisdiction.equals(entity.primaryJurisdiction) &
            t.entityKind.equals(entity.entityKind),
        limit: 400,
      );
      final targetCand = ResolutionCandidate(
        id: entityId.toString(),
        canonicalName: entity.canonicalName,
        jurisdiction: entity.primaryJurisdiction,
        entityKind: _toDomainKind(entity.entityKind),
      );
      for (final peer in peers) {
        if (peer.id == null || peer.id == entityId) continue;
        final match = EntityResolutionEngine.evaluateMatch(
          targetCand,
          ResolutionCandidate(
            id: peer.id!.toString(),
            canonicalName: peer.canonicalName,
            jurisdiction: peer.primaryJurisdiction,
            entityKind: _toDomainKind(peer.entityKind),
          ),
        );
        if (match.isMatch &&
            match.confidence >= EntityResolutionEngine.highConfidenceThreshold) {
          await _mergeDuplicateEntityInto(
            session,
            keepEntityId: entityId,
            duplicateEntityId: peer.id!,
          );
        }
      }
    }

    var identifiers = await EntityIdentifier.db.find(
      session,
      where: (t) => t.entityId.equals(entityId),
    );
    var hasLei = identifiers.any((i) => i.scheme == IdentifierScheme.gleifLei);
    var hasCik = identifiers.any((i) => i.scheme == IdentifierScheme.usCik);

    // 2. If entity has a US CIK (or is a US corporate) without an LEI, query GLEIF.
    if (!hasLei && (hasCik || normJur == 'US')) {
      final gleifRes = await gleif.searchByLegalName(
        legalName: entity.canonicalName,
        country: normJur == 'GLOBAL' ? null : normJur,
        limit: 8,
      );
      if (gleifRes.entities.isNotEmpty) {
        final target = ResolutionCandidate(
          id: entityId.toString(),
          canonicalName: entity.canonicalName,
          jurisdiction: entity.primaryJurisdiction,
          entityKind: _toDomainKind(entity.entityKind),
        );
        final candidates = <ResolutionCandidate>[
          for (var i = 0; i < gleifRes.entities.length; i++)
            ResolutionCandidate(
              id: 'gleif_$i',
              canonicalName: gleifRes.entities[i].canonicalName,
              jurisdiction: gleifRes.entities[i].primaryJurisdiction,
              entityKind: gleifRes.entities[i].entityKind,
            ),
        ];
        final best = EntityResolutionEngine.selectBestMatch(target, candidates);
        if (best != null) {
          final idx = int.parse(best.candidate.id.replaceFirst('gleif_', ''));
          final matchedRecord = gleifRes.entities[idx];
          final assertion = await _upsertAssertion(session, gleifRes);
          await _attachIdentifiersToEntity(
            session,
            targetEntityId: entityId,
            record: matchedRecord,
            assertionId: assertion.id!,
          );
          hasLei = true;
        }
      }
    }

    // 3. If entity is a US GLEIF entity without a US SEC CIK, query SEC EDGAR.
    if (hasLei && !hasCik && normJur == 'US') {
      final secRes = await secEdgar.searchByName(
        query: entity.canonicalName,
        country: 'US',
        limit: 3,
      );
      if (secRes.entities.isNotEmpty) {
        final target = ResolutionCandidate(
          id: entityId.toString(),
          canonicalName: entity.canonicalName,
          jurisdiction: entity.primaryJurisdiction,
          entityKind: _toDomainKind(entity.entityKind),
        );
        final candidates = <ResolutionCandidate>[
          for (var i = 0; i < secRes.entities.length; i++)
            ResolutionCandidate(
              id: 'sec_$i',
              canonicalName: secRes.entities[i].canonicalName,
              jurisdiction: secRes.entities[i].primaryJurisdiction,
              entityKind: secRes.entities[i].entityKind,
            ),
        ];
        final best = EntityResolutionEngine.selectBestMatch(target, candidates);
        if (best != null) {
          final idx = int.parse(best.candidate.id.replaceFirst('sec_', ''));
          final matchedRecord = secRes.entities[idx];
          final assertion = await _upsertAssertion(session, secRes);
          await _attachIdentifiersToEntity(
            session,
            targetEntityId: entityId,
            record: matchedRecord,
            assertionId: assertion.id!,
          );
          hasCik = true;
        }
      }
    }

    return CanonicalEntity.db.findById(session, entityId);
  }

  Future<void> _attachIdentifiersToEntity(
    Session session, {
    required UuidValue targetEntityId,
    required ConnectorEntityRecord record,
    required UuidValue assertionId,
  }) async {
    for (final id in record.identifiers) {
      final protoScheme = _toProtocolScheme(id.scheme);
      final existing = await EntityIdentifier.db.findFirstRow(
        session,
        where: (t) =>
            t.country.equals(id.country) &
            t.scheme.equals(protoScheme) &
            t.value.equals(id.normalizedValue),
      );
      if (existing == null) {
        await EntityIdentifier.db.insertRow(
          session,
          EntityIdentifier(
            entityId: targetEntityId,
            country: id.country,
            scheme: protoScheme,
            value: id.normalizedValue,
            status: record.status,
            isPrimary: false,
            sourceAssertionId: assertionId,
          ),
        );
      } else if (existing.entityId != targetEntityId) {
        await _mergeDuplicateEntityInto(
          session,
          keepEntityId: targetEntityId,
          duplicateEntityId: existing.entityId,
        );
      }
    }
  }

  Future<void> _mergeDuplicateEntityInto(
    Session session, {
    required UuidValue keepEntityId,
    required UuidValue duplicateEntityId,
  }) async {
    if (keepEntityId == duplicateEntityId) return;

    // 1. Re-point identifiers.
    final dupIds = await EntityIdentifier.db.find(
      session,
      where: (t) => t.entityId.equals(duplicateEntityId),
    );
    for (final ident in dupIds) {
      final alreadyOnKeep = await EntityIdentifier.db.findFirstRow(
        session,
        where: (t) =>
            t.entityId.equals(keepEntityId) &
            t.country.equals(ident.country) &
            t.scheme.equals(ident.scheme) &
            t.value.equals(ident.value),
      );
      if (alreadyOnKeep != null) {
        await EntityIdentifier.db.deleteRow(session, ident);
      } else {
        await EntityIdentifier.db.updateRow(
          session,
          ident.copyWith(entityId: keepEntityId, isPrimary: false),
        );
      }
    }

    // 2. Re-point outgoing & incoming edges safely (no self-loops or duplicates).
    final dupEdges = await OwnershipEdge.db.find(
      session,
      where: (t) =>
          t.sourceEntityId.equals(duplicateEntityId) |
          t.targetEntityId.equals(duplicateEntityId),
    );
    for (final edge in dupEdges) {
      final nextSource =
          edge.sourceEntityId == duplicateEntityId ? keepEntityId : edge.sourceEntityId;
      final nextTarget =
          edge.targetEntityId == duplicateEntityId ? keepEntityId : edge.targetEntityId;
      if (nextSource == nextTarget) {
        await OwnershipEdge.db.deleteRow(session, edge);
        continue;
      }
      final existing = await OwnershipEdge.db.findFirstRow(
        session,
        where: (t) =>
            t.sourceEntityId.equals(nextSource) &
            t.targetEntityId.equals(nextTarget) &
            t.relationshipType.equals(edge.relationshipType),
      );
      if (existing != null && existing.id != edge.id) {
        await OwnershipEdge.db.deleteRow(session, edge);
      } else {
        await OwnershipEdge.db.updateRow(
          session,
          edge.copyWith(
            sourceEntityId: nextSource,
            targetEntityId: nextTarget,
          ),
        );
      }
    }

    // 3. Re-point watchlist entries.
    final dupWatch = await WatchlistEntry.db.find(
      session,
      where: (t) => t.entityId.equals(duplicateEntityId),
    );
    for (final w in dupWatch) {
      final keepWatch = await WatchlistEntry.db.findFirstRow(
        session,
        where: (t) => t.entityId.equals(keepEntityId),
      );
      if (keepWatch != null) {
        await WatchlistEntry.db.deleteRow(session, w);
      } else {
        await WatchlistEntry.db.updateRow(
          session,
          w.copyWith(entityId: keepEntityId),
        );
      }
    }

    // 4. Delete the merged duplicate entity row.
    final dupEntity = await CanonicalEntity.db.findById(session, duplicateEntityId);
    if (dupEntity != null) {
      await CanonicalEntity.db.deleteRow(session, dupEntity);
    }
  }

  /// Performs bounded live multi-hop corporate tree expansion around [entityId]
  /// across GLEIF Level 2 parents/children and US SEC EDGAR Exhibit 21 subsidiaries.
  Future<TreeExpansionSummaryDto> expandCorporateTree(
    Session session, {
    required UuidValue entityId,
    required GleifConnector gleif,
    required UsSecEdgarConnector secEdgar,
    int maxDepth = 2,
    int maxExpandedNodes = 12,
  }) async {
    final plan = EntityResolutionEngine.clampExpansionPlan(
      requestedDepth: maxDepth,
      requestedMaxNodes: maxExpandedNodes,
    );

    final entity = await CanonicalEntity.db.findById(session, entityId);
    if (entity == null) {
      return TreeExpansionSummaryDto(
        focusEntityId: entityId,
        expandedNodesCount: 0,
        newEntitiesCount: 0,
        newEdgesCount: 0,
        sourcesUsed: const [],
        note: 'Entity not found.',
      );
    }

    final beforeEntities = await CanonicalEntity.db.count(session);
    final beforeEdges = await OwnershipEdge.db.count(session);
    final sourcesUsed = <String>{};

    // Step 1: Cross-registry reconciliation (e.g., US SEC CIK <-> GLEIF LEI).
    await reconcileCrossRegistryEntity(
      session,
      entityId: entityId,
      gleif: gleif,
      secEdgar: secEdgar,
    );

    // Step 2: Hydrate US SEC EDGAR subsidiaries if the focus entity has a CIK.
    final focusCik = await EntityIdentifier.db.findFirstRow(
      session,
      where: (t) =>
          t.entityId.equals(entityId) &
          t.scheme.equals(IdentifierScheme.usCik),
    );
    if (focusCik != null) {
      final normCik = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usCik,
        value: focusCik.value,
      );
      if (normCik.isValid) {
        final secResult = await secEdgar.lookupByIdentifier(
          normCik,
          includeRelationships: true,
        );
        if (secResult.entities.isNotEmpty || secResult.relationships.isNotEmpty) {
          await ingestFetchResult(session, secResult);
          sourcesUsed.add('US_SEC_EDGAR');
        }
      }
    }

    // Step 3: Bounded BFS over GLEIF Level 2 parents & children.
    final queue = <({UuidValue id, int depth})>[(id: entityId, depth: 0)];
    final visited = <UuidValue>{entityId};
    var expandedNodesCount = 0;

    while (queue.isNotEmpty && expandedNodesCount < plan.maxExpandedNodes) {
      final current = queue.removeAt(0);
      final leiRow = await EntityIdentifier.db.findFirstRow(
        session,
        where: (t) =>
            t.entityId.equals(current.id) &
            t.scheme.equals(IdentifierScheme.gleifLei),
      );
      if (leiRow != null) {
        final normLei = IdentifierNormalizer.normalize(
          country: 'GLOBAL',
          scheme: DomainIdentifierScheme.gleifLei,
          value: leiRow.value,
        );
        if (normLei.isValid) {
          final relResult = await gleif.fetchRelationships(normLei);
          if (relResult.entities.isNotEmpty ||
              relResult.relationships.isNotEmpty) {
            await ingestFetchResult(session, relResult);
          }
          expandedNodesCount++;
          sourcesUsed.add('GLEIF');
        }
      }

      if (current.depth < plan.maxDepth) {
        final edges = await OwnershipEdge.db.find(
          session,
          where: (t) =>
              t.sourceEntityId.equals(current.id) |
              t.targetEntityId.equals(current.id),
        );
        for (final e in edges) {
          final neighbor =
              e.sourceEntityId == current.id ? e.targetEntityId : e.sourceEntityId;
          if (visited.add(neighbor)) {
            queue.add((id: neighbor, depth: current.depth + 1));
          }
        }
      }
    }

    final afterEntities = await CanonicalEntity.db.count(session);
    final afterEdges = await OwnershipEdge.db.count(session);
    final newEntities =
        afterEntities > beforeEntities ? afterEntities - beforeEntities : 0;
    final newEdges = afterEdges > beforeEdges ? afterEdges - beforeEdges : 0;
    final orderedSources = sourcesUsed.toList()..sort();

    final note = expandedNodesCount == 0 && sourcesUsed.isEmpty
        ? 'No live GLEIF LEI or US SEC CIK identifiers were available to expand.'
        : 'Queried $expandedNodesCount live node${expandedNodesCount == 1 ? '' : 's'} (depth ≤ ${plan.maxDepth}) · +$newEntities new entit${newEntities == 1 ? 'y' : 'ies'} · +$newEdges new edge${newEdges == 1 ? '' : 's'}.';

    return TreeExpansionSummaryDto(
      focusEntityId: entityId,
      expandedNodesCount: expandedNodesCount,
      newEntitiesCount: newEntities,
      newEdgesCount: newEdges,
      sourcesUsed: orderedSources,
      note: note,
    );
  }

  /// Returns a complete entity dossier with identifiers, source assertions, and direct edges.
  Future<EntityDossierDto?> getEntityDossier(
    Session session, {
    required UuidValue entityId,
  }) async {
    final entity = await CanonicalEntity.db.findById(session, entityId);
    if (entity == null) return null;

    if (entity.entityKind == EntityKind.naturalPerson) {
      await _logPiiAccess(
        session,
        entityId: entityId,
        action: 'getEntityDossier',
      );
    }

    final identifiers = await EntityIdentifier.db.find(
      session,
      where: (t) => t.entityId.equals(entityId),
    );
    final incomingEdges = await OwnershipEdge.db.find(
      session,
      where: (t) => t.targetEntityId.equals(entityId),
    );
    final outgoingEdges = await OwnershipEdge.db.find(
      session,
      where: (t) => t.sourceEntityId.equals(entityId),
    );

    final assertionIds = <UuidValue>{
      for (final id in identifiers) id.sourceAssertionId,
      for (final e in incomingEdges) e.sourceAssertionId,
      for (final e in outgoingEdges) e.sourceAssertionId,
    };
    final assertions = <SourceAssertion>[];
    for (final aId in assertionIds) {
      final a = await SourceAssertion.db.findById(session, aId);
      if (a != null) {
        assertions.add(a.copyWith(rawPayloadJson: '{}'));
      }
    }

    final relatedIds = <UuidValue>{
      for (final e in incomingEdges) e.sourceEntityId,
      for (final e in outgoingEdges) e.targetEntityId,
    };
    final relatedEntities = <CanonicalEntity>[];
    for (final rId in relatedIds) {
      final r = await CanonicalEntity.db.findById(session, rId);
      if (r != null) relatedEntities.add(_redactEntity(r));
    }

    return EntityDossierDto(
      entity: _redactEntity(entity),
      identifiers: identifiers,
      assertions: assertions,
      incomingEdges: incomingEdges,
      outgoingEdges: outgoingEdges,
      relatedEntities: relatedEntities,
    );
  }

  /// Loads a bounded connected component from PostgreSQL and computes UBO / person network analysis.
  Future<OwnershipGraphDto?> getOwnershipGraph(
    Session session, {
    required UuidValue entityId,
    DateTime? asOf,
    int maxDepth = 4,
  }) async {
    final focus = await CanonicalEntity.db.findById(session, entityId);
    if (focus == null) return null;

    final evalTime = (asOf ?? DateTime.now()).toUtc();
    final visited = <UuidValue>{entityId};
    var frontier = <UuidValue>{entityId};
    final collectedEdges = <UuidValue, OwnershipEdge>{};

    for (var depth = 0; depth < maxDepth && frontier.isNotEmpty; depth++) {
      final nextFrontier = <UuidValue>{};
      for (final nodeId in frontier) {
        final inc = await OwnershipEdge.db.find(
          session,
          where: (t) => t.targetEntityId.equals(nodeId),
        );
        final out = await OwnershipEdge.db.find(
          session,
          where: (t) => t.sourceEntityId.equals(nodeId),
        );
        for (final edge in [...inc, ...out]) {
          if (!_isEdgeActiveAt(edge, evalTime)) continue;
          if (edge.id != null) collectedEdges[edge.id!] = edge;
          if (visited.add(edge.sourceEntityId)) {
            nextFrontier.add(edge.sourceEntityId);
          }
          if (visited.add(edge.targetEntityId)) {
            nextFrontier.add(edge.targetEntityId);
          }
        }
      }
      frontier = nextFrontier;
      if (visited.length >= 60) break;
    }

    final nodes = <CanonicalEntity>[];
    final identifiers = <EntityIdentifier>[];
    final assertionIds = <UuidValue>{
      for (final e in collectedEdges.values) e.sourceAssertionId,
    };
    var containsPersonPii = false;

    for (final id in visited) {
      final e = await CanonicalEntity.db.findById(session, id);
      if (e != null) {
        nodes.add(_redactEntity(e));
        if (e.entityKind == EntityKind.naturalPerson) {
          containsPersonPii = true;
        }
        final eIds = await EntityIdentifier.db.find(
          session,
          where: (t) => t.entityId.equals(id),
        );
        identifiers.addAll(eIds);
        for (final ident in eIds) {
          assertionIds.add(ident.sourceAssertionId);
        }
      }
    }

    var isSandboxData = false;
    final provenanceRegistries = <String>{};
    for (final aId in assertionIds) {
      final a = await SourceAssertion.db.findById(session, aId);
      if (a != null) {
        provenanceRegistries.add(a.sourceRegistry);
        if (_isSandboxAssertion(a)) {
          isSandboxData = true;
        }
      }
    }

    if (containsPersonPii) {
      await _logPiiAccess(
        session,
        entityId: entityId,
        action: 'getOwnershipGraph',
      );
    }

    final nodeMapById = {for (final n in nodes) n.id!.toString(): n};
    final graphNodes = <String, GraphNode>{
      for (final n in nodes)
        n.id!.toString(): GraphNode(
          id: n.id!.toString(),
          name: n.canonicalName,
          kind: _toDomainKind(n.entityKind),
          jurisdiction: n.primaryJurisdiction,
          privacySuppressed: n.privacySuppressed,
        ),
    };
    final graphEdges = collectedEdges.values
        .map(
          (e) => GraphEdge(
            sourceId: e.sourceEntityId.toString(),
            targetId: e.targetEntityId.toString(),
            type: _toDomainRelationshipType(e.relationshipType),
            sharePctMin: e.sharePctMin,
            sharePctMax: e.sharePctMax,
            votingPctMin: e.votingPctMin,
            votingPctMax: e.votingPctMax,
            controlBasis: e.controlBasis,
            validFrom: e.validFrom,
            validTo: e.validTo,
          ),
        )
        .toList();

    final stakes = <OwnershipStakeDto>[];
    final ubos = <OwnershipStakeDto>[];
    final officers = <OfficerAppointmentDto>[];
    final personCompanies = <PersonCompanyLinkDto>[];
    final sharedConnections = <SharedConnectionDto>[];
    var cyclesCount = 0;

    if (focus.entityKind == EntityKind.naturalPerson) {
      final analysis = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: entityId.toString(),
        nodes: graphNodes,
        edges: graphEdges,
        asOf: evalTime,
      );
      cyclesCount = analysis.detectedCycles.length;
      for (final c in analysis.companies) {
        personCompanies.add(
          PersonCompanyLinkDto(
            companyId: UuidValue.fromString(c.companyId),
            companyName: c.companyName,
            jurisdiction: c.jurisdiction,
            isDirectorOrOfficer: c.isDirectorOrOfficer,
            effectiveMinPct: c.effectiveMinPct,
            effectiveMaxPct: c.effectiveMaxPct,
            isUbo: c.isUbo,
            roleLabel: c.roleLabel,
            roleDetail: c.roleDetail,
          ),
        );
      }
      for (final sc in analysis.sharedConnections) {
        final other = nodeMapById[sc.otherEntityId];
        sharedConnections.add(
          SharedConnectionDto(
            otherEntityId: UuidValue.fromString(sc.otherEntityId),
            otherEntityName: sc.otherEntityName,
            otherEntityKind: _toProtocolKind(sc.otherEntityKind),
            privacySuppressed: other?.privacySuppressed ?? false,
            sharedCompanyIds:
                sc.sharedCompanyIds.map(UuidValue.fromString).toList(),
            sharedCompanyNames: sc.sharedCompanyIds
                .map((cid) => nodeMapById[cid]?.canonicalName ?? cid)
                .toList(),
            connectionLabel: sc.connectionLabel,
          ),
        );
      }
    } else {
      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: entityId.toString(),
        nodes: graphNodes,
        edges: graphEdges,
        asOf: evalTime,
      );
      cyclesCount = analysis.detectedCycles.length;
      for (final s in analysis.stakes) {
        stakes.add(_toStakeDto(s));
      }
      for (final u in analysis.ubos) {
        ubos.add(_toStakeDto(u));
      }
      for (final o in analysis.officers) {
        officers.add(
          OfficerAppointmentDto(
            officerId: UuidValue.fromString(o.officerId),
            officerName: o.officerName,
            officerKind: _toProtocolKind(o.officerKind),
            companyId: UuidValue.fromString(o.companyId),
            companyName: o.companyName,
            roleBasis: o.roleBasis,
          ),
        );
      }
    }

    return OwnershipGraphDto(
      focusEntity: _redactEntity(focus),
      nodes: nodes,
      identifiers: identifiers,
      edges: collectedEdges.values.toList(),
      stakes: stakes,
      ubos: ubos,
      officers: officers,
      personCompanies: personCompanies,
      sharedConnections: sharedConnections,
      detectedCyclesCount: cyclesCount,
      isSandboxData: isSandboxData,
      provenanceRegistries: provenanceRegistries.toList()..sort(),
      asOf: evalTime,
    );
  }


  /// Compares effective ownership stakes and officers for a company between
  /// `fromDate` and `toDate` across all temporal edges.
  Future<OwnershipDiffDto?> getOwnershipDiff(
    Session session, {
    required UuidValue entityId,
    required DateTime fromDate,
    required DateTime toDate,
    int maxDepth = 4,
  }) async {
    final focus = await CanonicalEntity.db.findById(session, entityId);
    if (focus == null) return null;

    final visited = <UuidValue>{entityId};
    var frontier = <UuidValue>{entityId};
    final collectedEdges = <UuidValue, OwnershipEdge>{};

    for (var depth = 0; depth < maxDepth && frontier.isNotEmpty; depth++) {
      final nextFrontier = <UuidValue>{};
      for (final nodeId in frontier) {
        final inc = await OwnershipEdge.db.find(
          session,
          where: (t) => t.targetEntityId.equals(nodeId),
        );
        for (final edge in inc) {
          if (edge.id != null) collectedEdges[edge.id!] = edge;
          if (visited.add(edge.sourceEntityId)) {
            nextFrontier.add(edge.sourceEntityId);
          }
        }
      }
      frontier = nextFrontier;
      if (visited.length >= 60) break;
    }

    final graphNodes = <String, GraphNode>{};
    for (final id in visited) {
      final e = await CanonicalEntity.db.findById(session, id);
      if (e != null) {
        final redacted = _redactEntity(e);
        graphNodes[id.toString()] = GraphNode(
          id: id.toString(),
          name: redacted.canonicalName,
          kind: _toDomainKind(redacted.entityKind),
          jurisdiction: redacted.primaryJurisdiction,
          privacySuppressed: redacted.privacySuppressed,
        );
      }
    }

    final graphEdges = collectedEdges.values
        .map(
          (e) => GraphEdge(
            sourceId: e.sourceEntityId.toString(),
            targetId: e.targetEntityId.toString(),
            type: _toDomainRelationshipType(e.relationshipType),
            sharePctMin: e.sharePctMin,
            sharePctMax: e.sharePctMax,
            votingPctMin: e.votingPctMin,
            votingPctMax: e.votingPctMax,
            controlBasis: e.controlBasis,
            validFrom: e.validFrom,
            validTo: e.validTo,
          ),
        )
        .toList();

    final diff = OwnershipGraphEngine.compareCompanyOwnership(
      targetEntityId: entityId.toString(),
      nodes: graphNodes,
      edges: graphEdges,
      fromDate: fromDate.toUtc(),
      toDate: toDate.toUtc(),
    );

    OwnershipDiffItemDto toItem(OwnershipDiffEntry e) => OwnershipDiffItemDto(
          entityId: UuidValue.fromString(e.entityId),
          entityName: e.entityName,
          entityKind: _toProtocolKind(e.entityKind),
          previousMinPct: e.previousMinPct,
          previousMaxPct: e.previousMaxPct,
          currentMinPct: e.currentMinPct,
          currentMaxPct: e.currentMaxPct,
          roleBasis: e.roleBasis,
          changeSummary: e.changeSummary,
        );

    return OwnershipDiffDto(
      targetEntityId: entityId,
      targetEntityName: _redactEntity(focus).canonicalName,
      fromDate: fromDate.toUtc(),
      toDate: toDate.toUtc(),
      addedOwners: diff.addedOwners.map(toItem).toList(),
      removedOwners: diff.removedOwners.map(toItem).toList(),
      changedStakes: diff.changedStakes.map(toItem).toList(),
      addedOfficers: diff.addedOfficers.map(toItem).toList(),
      removedOfficers: diff.removedOfficers.map(toItem).toList(),
    );
  }

  /// Lists all entities currently tracked on the PostgreSQL watchlist.
  Future<List<WatchlistItemDto>> listWatchlist(Session session) async {
    final entries = await WatchlistEntry.db.find(
      session,
      orderBy: (t) => t.createdAt,
    );
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final items = <WatchlistItemDto>[];
    for (final entry in entries) {
      final entity = await CanonicalEntity.db.findById(session, entry.entityId);
      if (entity == null) continue;
      final redacted = _redactEntity(entity);
      final idents = await EntityIdentifier.db.find(
        session,
        where: (t) => t.entityId.equals(entry.entityId),
      );
      final primaryId = idents.isEmpty
          ? null
          : idents
              .firstWhere((i) => i.isPrimary, orElse: () => idents.first)
              .value;
      final currentCount = await _countAssertionsForEntity(
        session,
        entry.entityId,
        idents: idents,
      );
      items.add(
        WatchlistItemDto(
          id: entry.id!,
          entityId: entry.entityId,
          canonicalName: redacted.canonicalName,
          entityKind: redacted.entityKind,
          primaryJurisdiction: redacted.primaryJurisdiction,
          primaryIdentifier: primaryId,
          note: entry.note,
          lastObservedAssertionCount: entry.lastObservedAssertionCount,
          currentAssertionCount: currentCount,
          createdAt: entry.createdAt,
        ),
      );
    }
    return items;
  }

  /// Toggles an entity on the PostgreSQL watchlist. Returns `true` if now watched.
  Future<bool> toggleWatchlist(
    Session session, {
    required UuidValue entityId,
    String? note,
  }) async {
    final existing = await WatchlistEntry.db.findFirstRow(
      session,
      where: (t) => t.entityId.equals(entityId),
    );
    if (existing != null) {
      await WatchlistEntry.db.deleteRow(session, existing);
      return false;
    }

    final currentCount = await _countAssertionsForEntity(session, entityId);
    await WatchlistEntry.db.insertRow(
      session,
      WatchlistEntry(
        entityId: entityId,
        note: note?.trim().isEmpty ?? true ? null : note!.trim(),
        lastObservedAssertionCount: currentCount,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    return true;
  }

  /// Updates the investigator note for an existing watchlist entry.
  /// If the entity is not yet watched, adds it with the given note.
  Future<WatchlistItemDto?> updateWatchlistNote(
    Session session, {
    required UuidValue entityId,
    String? note,
  }) async {
    final cleanedNote =
        (note == null || note.trim().isEmpty) ? null : note.trim();
    var entry = await WatchlistEntry.db.findFirstRow(
      session,
      where: (t) => t.entityId.equals(entityId),
    );
    if (entry == null) {
      final currentCount = await _countAssertionsForEntity(session, entityId);
      entry = await WatchlistEntry.db.insertRow(
        session,
        WatchlistEntry(
          entityId: entityId,
          note: cleanedNote,
          lastObservedAssertionCount: currentCount,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    } else {
      entry = await WatchlistEntry.db.updateRow(
        session,
        entry.copyWith(note: cleanedNote),
      );
    }

    final entity = await CanonicalEntity.db.findById(session, entityId);
    if (entity == null) return null;
    final redacted = _redactEntity(entity);
    final idents = await EntityIdentifier.db.find(
      session,
      where: (t) => t.entityId.equals(entityId),
    );
    final primaryId = idents.isEmpty
        ? null
        : idents
            .firstWhere((i) => i.isPrimary, orElse: () => idents.first)
            .value;
    final currentCount = await _countAssertionsForEntity(
      session,
      entityId,
      idents: idents,
    );
    return WatchlistItemDto(
      id: entry.id!,
      entityId: entry.entityId,
      canonicalName: redacted.canonicalName,
      entityKind: redacted.entityKind,
      primaryJurisdiction: redacted.primaryJurisdiction,
      primaryIdentifier: primaryId,
      note: entry.note,
      lastObservedAssertionCount: entry.lastObservedAssertionCount,
      currentAssertionCount: currentCount,
      createdAt: entry.createdAt,
    );
  }

  /// Screens the focused entity and all connected nodes in its active ownership
  /// & officer graph against both the live US Treasury OFAC SDN list and the
  /// live UN Security Council Consolidated Sanctions List.
  Future<SanctionsScreeningResultDto> screenEntitySanctions(
    Session session, {
    required UuidValue entityId,
    required UsOfacSdnConnector ofacConnector,
    UnSanctionsConnector? unConnector,
    UkOfsiSanctionsConnector? ukOfsiConnector,
  }) async {
    final indexes = await Future.wait([
      ofacConnector.getIndex(),
      if (unConnector != null) unConnector.getIndex(),
      if (ukOfsiConnector != null) ukOfsiConnector.getIndex(),
    ]);
    final ofacIndex = indexes.first;
    final unIndex = unConnector != null ? indexes[1] : null;
    final ukIndex = ukOfsiConnector != null
        ? indexes[unConnector != null ? 2 : 1]
        : null;

    final graph = await getOwnershipGraph(
      session,
      entityId: entityId,
      maxDepth: 4,
    );
    final focus = await CanonicalEntity.db.findById(session, entityId);
    final entitiesToScreen = <UuidValue, CanonicalEntity>{};
    if (focus != null) {
      entitiesToScreen[focus.id!] = focus;
    }
    if (graph != null) {
      for (final node in graph.nodes) {
        if (node.id != null) {
          entitiesToScreen[node.id!] = node;
        }
      }
    }

    final matches = <SanctionsMatchDto>[];
    for (final entity in entitiesToScreen.values) {
      if (entity.privacySuppressed) continue;
      final hits = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: indexes,
        queryName: entity.canonicalName,
        entityId: entity.id?.toString(),
        isNaturalPerson: entity.entityKind == EntityKind.naturalPerson,
        allowDistinctiveSingleToken: false,
        maxMatches: 6,
      );
      for (final h in hits) {
        matches.add(
          SanctionsMatchDto(
            matchedEntityId: entity.id,
            matchedEntityName: h.matchedEntityName,
            sdnUid: h.sdnUid,
            sdnName: h.sdnName,
            sdnType: h.sdnType,
            program: h.program,
            remarks: h.remarks,
            matchType: h.matchType,
            confidence: h.confidence,
            sourceList: h.sourceList,
          ),
        );
      }
    }

    matches.sort((a, b) => b.confidence.compareTo(a.confidence));
    final meta = _summarizeSanctionsIndexes(
      ofacIndex: ofacIndex,
      unIndex: unIndex,
      ukIndex: ukIndex,
      ofacLicense: ofacConnector.licenseId,
    );

    return SanctionsScreeningResultDto(
      queryLabel: focus?.canonicalName ?? entityId.toString(),
      screenedEntitiesCount: entitiesToScreen.length,
      totalSdnEntries: meta.totalEntries,
      listSha256: meta.combinedSha,
      licenseId: meta.licenseId,
      sourceUrl: ofacIndex.sourceUrl,
      checkedAt: DateTime.now().toUtc(),
      isClear: matches.isEmpty,
      matches: matches,
      sourcesSummary: meta.sourcesSummary,
    );
  }


  /// Batch-screens every entity currently on the PostgreSQL watchlist against
  /// the unified 3-list global sanctions engine (US OFAC SDN + UN + UK OFSI).
  Future<WatchlistScreeningResultDto> screenWatchlist(
    Session session, {
    required UsOfacSdnConnector ofacConnector,
    UnSanctionsConnector? unConnector,
    UkOfsiSanctionsConnector? ukOfsiConnector,
  }) async {
    final indexes = await Future.wait([
      ofacConnector.getIndex(),
      if (unConnector != null) unConnector.getIndex(),
      if (ukOfsiConnector != null) ukOfsiConnector.getIndex(),
    ]);
    final ofacIndex = indexes.first;
    final unIndex = unConnector != null ? indexes[1] : null;
    final ukIndex = ukOfsiConnector != null
        ? indexes[unConnector != null ? 2 : 1]
        : null;

    final watchlistEntries = await WatchlistEntry.db.find(
      session,
      orderBy: (t) => t.createdAt.desc(),
    );

    final items = <WatchlistScreeningItemDto>[];
    var clearCount = 0;
    var flaggedCount = 0;

    for (final entry in watchlistEntries) {
      final entity = await CanonicalEntity.db.findById(session, entry.entityId);
      if (entity == null || entity.id == null) continue;

      if (entity.privacySuppressed) {
        clearCount++;
        items.add(
          WatchlistScreeningItemDto(
            entityId: entity.id!,
            canonicalName: entity.canonicalName,
            isClear: true,
            matchCount: 0,
          ),
        );
        continue;
      }

      final hits = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: indexes,
        queryName: entity.canonicalName,
        entityId: entity.id?.toString(),
        isNaturalPerson: entity.entityKind == EntityKind.naturalPerson,
        allowDistinctiveSingleToken: false,
        maxMatches: 5,
      );

      if (hits.isEmpty) {
        clearCount++;
        items.add(
          WatchlistScreeningItemDto(
            entityId: entity.id!,
            canonicalName: entity.canonicalName,
            isClear: true,
            matchCount: 0,
          ),
        );
      } else {
        flaggedCount++;
        final top = hits.first;
        items.add(
          WatchlistScreeningItemDto(
            entityId: entity.id!,
            canonicalName: entity.canonicalName,
            isClear: false,
            matchCount: hits.length,
            topMatchSummary: '${top.sdnName} (${top.sourceList} · ${top.program})',
            topConfidence: top.confidence,
          ),
        );
      }
    }

    final meta = _summarizeSanctionsIndexes(
      ofacIndex: ofacIndex,
      unIndex: unIndex,
      ukIndex: ukIndex,
      ofacLicense: ofacConnector.licenseId,
    );

    return WatchlistScreeningResultDto(
      totalWatched: items.length,
      clearCount: clearCount,
      flaggedCount: flaggedCount,
      totalSanctionsEntries: meta.totalEntries,
      sourcesSummary: meta.sourcesSummary,
      licenseId: meta.licenseId,
      checkedAt: DateTime.now().toUtc(),
      items: items,
    );
  }

  /// Screens any arbitrary company or natural-person name against both the live
  /// US Treasury OFAC SDN list and the UN Security Council Consolidated list.
  Future<SanctionsScreeningResultDto> screenAdHocName(
    Session session, {
    required String queryName,
    required UsOfacSdnConnector ofacConnector,
    UnSanctionsConnector? unConnector,
    UkOfsiSanctionsConnector? ukOfsiConnector,
  }) async {
    final trimmed = queryName.trim();
    final indexes = await Future.wait([
      ofacConnector.getIndex(),
      if (unConnector != null) unConnector.getIndex(),
      if (ukOfsiConnector != null) ukOfsiConnector.getIndex(),
    ]);
    final ofacIndex = indexes.first;
    final unIndex = unConnector != null ? indexes[1] : null;
    final ukIndex = ukOfsiConnector != null
        ? indexes[unConnector != null ? 2 : 1]
        : null;

    final hits = trimmed.length < 3
        ? const <SanctionsMatchRecord>[]
        : SanctionsScreeningEngine.screenNameAcrossIndexes(
            indexes: indexes,
            queryName: trimmed,
            allowDistinctiveSingleToken: true,
            maxMatches: 18,
          );

    final matches = [
      for (final h in hits)
        SanctionsMatchDto(
          matchedEntityName: h.matchedEntityName,
          sdnUid: h.sdnUid,
          sdnName: h.sdnName,
          sdnType: h.sdnType,
          program: h.program,
          remarks: h.remarks,
          matchType: h.matchType,
          confidence: h.confidence,
          sourceList: h.sourceList,
        ),
    ];

    final meta = _summarizeSanctionsIndexes(
      ofacIndex: ofacIndex,
      unIndex: unIndex,
      ukIndex: ukIndex,
      ofacLicense: ofacConnector.licenseId,
    );

    return SanctionsScreeningResultDto(
      queryLabel: trimmed,
      screenedEntitiesCount: 1,
      totalSdnEntries: meta.totalEntries,
      listSha256: meta.combinedSha,
      licenseId: meta.licenseId,
      sourceUrl: ofacIndex.sourceUrl,
      checkedAt: DateTime.now().toUtc(),
      isClear: matches.isEmpty,
      matches: matches,
      sourcesSummary: meta.sourcesSummary,
    );
  }

  static ({
    int totalEntries,
    String combinedSha,
    String sourcesSummary,
    String licenseId,
  }) _summarizeSanctionsIndexes({
    required OfacSdnIndex ofacIndex,
    required OfacSdnIndex? unIndex,
    required OfacSdnIndex? ukIndex,
    required String ofacLicense,
  }) {
    final totalEntries = ofacIndex.totalEntries +
        (unIndex?.totalEntries ?? 0) +
        (ukIndex?.totalEntries ?? 0);

    final shaParts = <String>[
      'OFAC:${ofacIndex.listSha256.substring(0, 10)}',
      if (unIndex != null && unIndex.totalEntries > 0)
        'UN:${unIndex.listSha256.substring(0, 10)}',
      if (ukIndex != null && ukIndex.totalEntries > 0)
        'UK:${ukIndex.listSha256.substring(0, 10)}',
    ];
    final summaryParts = <String>[
      'US OFAC SDN (${ofacIndex.totalEntries})',
      if (unIndex != null) 'UN Consolidated (${unIndex.totalEntries})',
      if (ukIndex != null) 'UK OFSI (${ukIndex.totalEntries})',
    ];
    final licenseParts = <String>[
      ofacLicense,
      if (unIndex != null) 'UN-PUBLIC-DOMAIN',
      if (ukIndex != null) 'UK-OGL-3.0',
    ];

    return (
      totalEntries: totalEntries,
      combinedSha: shaParts.join(' · '),
      sourcesSummary: summaryParts.join(' + '),
      licenseId: licenseParts.join(' + '),
    );
  }

  Future<int> _countAssertionsForEntity(
    Session session,
    UuidValue entityId, {
    List<EntityIdentifier>? idents,
  }) async {
    final ids = idents ??
        await EntityIdentifier.db.find(
          session,
          where: (t) => t.entityId.equals(entityId),
        );
    final inc = await OwnershipEdge.db.find(
      session,
      where: (t) => t.targetEntityId.equals(entityId),
    );
    final out = await OwnershipEdge.db.find(
      session,
      where: (t) => t.sourceEntityId.equals(entityId),
    );
    final assertionIds = <UuidValue>{
      for (final i in ids) i.sourceAssertionId,
      for (final e in inc) e.sourceAssertionId,
      for (final e in out) e.sourceAssertionId,
    };
    return assertionIds.length;
  }

  /// Parses and ingests an AU ASIC bulk CSV snapshot with CC-BY-4.0 SHA-256 provenance.
  Future<AsicIngestSummaryDto> ingestAuAsicCsv(
    Session session, {
    required String csvContent,
    required AuAsicConnector connector,
  }) async {
    final nonEmptyLines = const LineSplitter()
        .convert(csvContent)
        .where((l) => l.trim().isNotEmpty)
        .toList();
    final totalDataRows = nonEmptyLines.length > 1 ? nonEmptyLines.length - 1 : 0;

    final fetchResult = connector.parseCsvSnapshot(csvContent);
    final saved = await ingestFetchResult(session, fetchResult);
    final skipped = (totalDataRows - fetchResult.entities.length).clamp(0, totalDataRows);

    return AsicIngestSummaryDto(
      ingestedCount: saved.length,
      skippedInvalidCount: skipped,
      entityIds: saved.map((e) => e.id!).toList(),
      importedEntityNames: saved.map((e) => e.canonicalName).toList(),
      payloadSha256: fetchResult.payloadSha256,
      licenseId: fetchResult.licenseId,
    );
  }

  bool _isEdgeActiveAt(OwnershipEdge edge, DateTime asOf) {
    if (edge.validFrom != null && asOf.isBefore(edge.validFrom!)) return false;
    if (edge.validTo != null && !asOf.isBefore(edge.validTo!)) return false;
    return true;
  }


  /// Finds up to 3 shortest connection paths between two entities using BFS
  /// over active edges as of [asOf] (defaulting to current UTC time).
  Future<List<ConnectionPathDto>> findConnectionPaths(
    Session session, {
    required UuidValue fromEntityId,
    required UuidValue toEntityId,
    DateTime? asOf,
    int maxHops = 6,
    int maxPaths = 3,
  }) async {
    final evalTime = (asOf ?? DateTime.now()).toUtc();
    final allEntities = await CanonicalEntity.db.find(session, limit: 500);
    final allEdges = await OwnershipEdge.db.find(session, limit: 2000);

    final graphNodes = <String, GraphNode>{};
    for (final n in allEntities) {
      if (n.id == null) continue;
      graphNodes[n.id.toString()] = GraphNode(
        id: n.id.toString(),
        name: n.canonicalName,
        kind: _toDomainKind(n.entityKind),
        jurisdiction: n.primaryJurisdiction,
        privacySuppressed: n.privacySuppressed,
      );
    }

    final graphEdges = allEdges
        .map(
          (e) => GraphEdge(
            sourceId: e.sourceEntityId.toString(),
            targetId: e.targetEntityId.toString(),
            type: _toDomainRelationshipType(e.relationshipType),
            sharePctMin: e.sharePctMin,
            sharePctMax: e.sharePctMax,
            votingPctMin: e.votingPctMin,
            votingPctMax: e.votingPctMax,
            controlBasis: e.controlBasis,
            validFrom: e.validFrom,
            validTo: e.validTo,
          ),
        )
        .toList();

    final paths = OwnershipGraphEngine.findConnectionPaths(
      fromEntityId: fromEntityId.toString(),
      toEntityId: toEntityId.toString(),
      nodes: graphNodes,
      edges: graphEdges,
      asOf: evalTime,
      maxHops: maxHops,
      maxPaths: maxPaths,
    );

    return paths
        .map(
          (p) => ConnectionPathDto(
            fromEntityId: UuidValue.fromString(p.fromEntityId),
            toEntityId: UuidValue.fromString(p.toEntityId),
            hopCount: p.hopCount,
            hops: p.hops
                .map(
                  (h) => ConnectionHopDto(
                    fromEntityId: UuidValue.fromString(h.fromEntityId),
                    fromEntityName: h.fromEntityName,
                    fromEntityKind: _toProtocolKind(h.fromEntityKind),
                    toEntityId: UuidValue.fromString(h.toEntityId),
                    toEntityName: h.toEntityName,
                    toEntityKind: _toProtocolKind(h.toEntityKind),
                    edgeSourceId: UuidValue.fromString(h.edgeSourceId),
                    edgeTargetId: UuidValue.fromString(h.edgeTargetId),
                    isForward: h.isForward,
                    relationshipType:
                        _toProtocolRelationshipType(h.relationshipType),
                    relationshipLabel: h.relationshipLabel,
                    sharePctMin: h.sharePctMin,
                    sharePctMax: h.sharePctMax,
                    controlBasis: h.controlBasis,
                  ),
                )
                .toList(),
          ),
        )
        .toList();
  }

  /// Exports an OpenOwnership Beneficial Ownership Data Standard (BODS) v0.4
  /// JSON statement array for the transparency graph around [entityId].
  Future<String?> exportBodsV04Json(
    Session session, {
    required UuidValue entityId,
    DateTime? asOf,
  }) async {
    final graph = await getOwnershipGraph(
      session,
      entityId: entityId,
      asOf: asOf,
    );
    if (graph == null) return null;

    final containsPii = graph.nodes.any(
      (n) => n.entityKind == EntityKind.naturalPerson,
    );
    if (containsPii) {
      await _logPiiAccess(
        session,
        entityId: entityId,
        action: 'exportBodsV04Json',
      );
    }

    final identsByEntity = <String, List<BodsIdentifierInput>>{};
    for (final id in graph.identifiers) {
      identsByEntity.putIfAbsent(id.entityId.toString(), () => []).add(
            BodsIdentifierInput(
              scheme: id.scheme.name,
              value: id.value,
              country: id.country,
            ),
          );
    }

    final assertionMap = <UuidValue, SourceAssertion>{};
    for (final edge in graph.edges) {
      if (!assertionMap.containsKey(edge.sourceAssertionId)) {
        final a = await SourceAssertion.db.findById(
          session,
          edge.sourceAssertionId,
        );
        if (a != null) assertionMap[edge.sourceAssertionId] = a;
      }
    }
    for (final id in graph.identifiers) {
      if (!assertionMap.containsKey(id.sourceAssertionId)) {
        final a = await SourceAssertion.db.findById(
          session,
          id.sourceAssertionId,
        );
        if (a != null) assertionMap[id.sourceAssertionId] = a;
      }
    }

    final primaryAssertion =
        assertionMap.values.isNotEmpty ? assertionMap.values.first : null;

    final bodsEntities = graph.nodes
        .map(
          (n) => BodsEntityInput(
            id: n.id.toString(),
            name: n.canonicalName,
            kind: _toDomainKind(n.entityKind),
            jurisdiction: n.primaryJurisdiction,
            privacySuppressed: n.privacySuppressed,
            status: n.status,
            incorporatedAt: n.incorporatedAt,
            dissolvedAt: n.dissolvedAt,
            identifiers: identsByEntity[n.id.toString()] ?? const [],
          ),
        )
        .toList();

    final bodsEdges = graph.edges.map((e) {
      final a = assertionMap[e.sourceAssertionId];
      return BodsEdgeInput(
        sourceId: e.sourceEntityId.toString(),
        targetId: e.targetEntityId.toString(),
        type: _toDomainRelationshipType(e.relationshipType),
        sharePctMin: e.sharePctMin,
        sharePctMax: e.sharePctMax,
        votingPctMin: e.votingPctMin,
        votingPctMax: e.votingPctMax,
        controlBasis: e.controlBasis,
        validFrom: e.validFrom,
        validTo: e.validTo,
        sourceRegistry: a?.sourceRegistry,
        sourceUrl: a?.sourceUrl,
        sourceSha256: a?.payloadSha256,
        observedAt: a?.observedAt,
      );
    }).toList();

    return BodsV04Exporter.exportJson(
      focusEntityId: entityId.toString(),
      entities: bodsEntities,
      edges: bodsEdges,
      generatedAt: DateTime.now().toUtc(),
      asOf: graph.asOf,
      primarySourceSha256: primaryAssertion?.payloadSha256,
      primarySourceRegistry: primaryAssertion?.sourceRegistry,
    );
  }

  /// Exports a structured, provenance-hashed JSON dossier for an entity.
  Future<String?> exportDossierJson(
    Session session, {
    required UuidValue entityId,
  }) async {
    final dossier = await getEntityDossier(session, entityId: entityId);
    if (dossier == null) return null;
    final graph = await getOwnershipGraph(session, entityId: entityId);

    final containsPii = dossier.entity.entityKind == EntityKind.naturalPerson ||
        (graph?.nodes.any((n) => n.entityKind == EntityKind.naturalPerson) ??
            false);
    await AccessAuditLog.db.insertRow(
      session,
      AccessAuditLog(
        actorRef: 'public_explorer',
        action: 'exportDossierJson',
        targetEntityId: entityId,
        containsNaturalPersonPii: containsPii,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    final hasSandbox = dossier.assertions.any(_isSandboxAssertion);
    final hasLive = dossier.assertions.any((a) => !_isSandboxAssertion(a));
    final provenanceMode = hasSandbox && hasLive
        ? 'MIXED'
        : hasSandbox
            ? 'SANDBOX_MOCK'
            : 'LIVE';

    final payload = {
      'schemaVersion': 'earendil-dossier-v1',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'provenanceMode': provenanceMode,
      'entity': {
        'id': dossier.entity.id?.toString(),
        'canonicalName': dossier.entity.canonicalName,
        'entityKind': dossier.entity.entityKind.name,
        'primaryJurisdiction': dossier.entity.primaryJurisdiction,
        'status': dossier.entity.status,
        'legalForm': dossier.entity.legalForm,
        'privacySuppressed': dossier.entity.privacySuppressed,
      },
      'identifiers': dossier.identifiers
          .map(
            (i) => {
              'country': i.country,
              'scheme': i.scheme.name,
              'value': i.value,
              'status': i.status,
              'isPrimary': i.isPrimary,
            },
          )
          .toList(),
      'ownershipAnalysis': graph == null
          ? null
          : {
              'asOf': graph.asOf.toIso8601String(),
              'detectedCyclesCount': graph.detectedCyclesCount,
              'provenanceRegistries': graph.provenanceRegistries,
              'ubos': graph.ubos
                  .map(
                    (u) => {
                      'ownerId': u.ownerId.toString(),
                      'ownerName': u.ownerName,
                      'ownerKind': u.ownerKind.name,
                      'effectiveMinPct': u.effectiveMinPct,
                      'effectiveMaxPct': u.effectiveMaxPct,
                      'isConfirmedUbo': u.isConfirmedUbo,
                      'pathCount': u.pathCount,
                    },
                  )
                  .toList(),
              'stakes': graph.stakes
                  .map(
                    (s) => {
                      'ownerId': s.ownerId.toString(),
                      'ownerName': s.ownerName,
                      'ownerKind': s.ownerKind.name,
                      'effectiveMinPct': s.effectiveMinPct,
                      'effectiveMaxPct': s.effectiveMaxPct,
                      'isUbo': s.isUbo,
                      'pathCount': s.pathCount,
                    },
                  )
                  .toList(),
              'officers': graph.officers
                  .map(
                    (o) => {
                      'officerId': o.officerId.toString(),
                      'officerName': o.officerName,
                      'roleBasis': o.roleBasis,
                    },
                  )
                  .toList(),
              'personCompanies': graph.personCompanies
                  .map(
                    (c) => {
                      'companyId': c.companyId.toString(),
                      'companyName': c.companyName,
                      'jurisdiction': c.jurisdiction,
                      'isDirectorOrOfficer': c.isDirectorOrOfficer,
                      'effectiveMinPct': c.effectiveMinPct,
                      'effectiveMaxPct': c.effectiveMaxPct,
                      'isUbo': c.isUbo,
                    },
                  )
                  .toList(),
              'sharedConnections': graph.sharedConnections
                  .map(
                    (sc) => {
                      'otherEntityId': sc.otherEntityId.toString(),
                      'otherEntityName': sc.otherEntityName,
                      'otherEntityKind': sc.otherEntityKind.name,
                      'privacySuppressed': sc.privacySuppressed,
                      'sharedCompanyNames': sc.sharedCompanyNames,
                    },
                  )
                  .toList(),
            },
      'sourceAssertions': dossier.assertions
          .map(
            (a) => {
              'sourceRegistry': a.sourceRegistry,
              'licenseId': a.licenseId,
              'sourceUrl': a.sourceUrl,
              'observedAt': a.observedAt.toIso8601String(),
              'payloadSha256': a.payloadSha256,
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<TransparencyStatsDto> getStats(
    Session session, {
    required int activeConnectors,
    required int totalConnectors,
  }) async {
    final total = await CanonicalEntity.db.count(session);
    final corporate = await CanonicalEntity.db.count(
      session,
      where: (t) => t.entityKind.equals(EntityKind.corporate),
    );
    final persons = await CanonicalEntity.db.count(
      session,
      where: (t) => t.entityKind.equals(EntityKind.naturalPerson),
    );
    final identifiers = await EntityIdentifier.db.count(session);
    final assertions = await SourceAssertion.db.count(session);
    final edges = await OwnershipEdge.db.count(session);

    return TransparencyStatsDto(
      canonicalEntities: total,
      corporateEntities: corporate,
      naturalPersons: persons,
      identifiers: identifiers,
      sourceAssertions: assertions,
      ownershipEdges: edges,
      activeConnectors: activeConnectors,
      totalConnectors: totalConnectors,
    );
  }

  /// Ensures live CC0-1.0 GLEIF groups and (when mock connectors are active) the
  /// cross-border NZ/AU/UK sandbox group are hydrated idempotently.
  Future<List<EntitySearchResultDto>> ensureShowcaseSeeded(
    Session session, {
    required EarendilConnectorRegistry connectors,
  }) async {
    final gleifCount = await SourceAssertion.db.count(
      session,
      where: (t) => t.sourceRegistry.equals('gleif'),
    );
    if (gleifCount == 0) {
      const showcaseLeis = [
        '549300NCQQ9E4O5JX172',
        '2549005EEIR2FNT5R792',
      ];
      for (final leiStr in showcaseLeis) {
        final norm = IdentifierNormalizer.normalize(
          country: 'GLOBAL',
          scheme: DomainIdentifierScheme.gleifLei,
          value: leiStr,
        );
        final lookup = await connectors.gleif.lookupByIdentifier(norm);
        if (lookup != null && lookup.entities.isNotEmpty) {
          await ingestFetchResult(session, lookup);
          final rels = await connectors.gleif.fetchRelationships(norm);
          await ingestFetchResult(session, rels);
        }
      }
    }

    if (connectors.hasAnySandboxMock) {
      await seedSandboxDemo(session);
    }

    return searchLocal(session, query: '', limit: 16);
  }

  CanonicalEntity _redactEntity(CanonicalEntity e) =>
      e.privacySuppressed ? e.copyWith(canonicalName: '[Suppressed]') : e;

  bool _isSandboxAssertion(SourceAssertion a) =>
      a.licenseId == SandboxTransparencyFixtures.sandboxLicenseId ||
      a.sourceRegistry.endsWith('_mock');

  Future<void> _logPiiAccess(
    Session session, {
    required UuidValue entityId,
    required String action,
  }) async {
    await AccessAuditLog.db.insertRow(
      session,
      AccessAuditLog(
        actorRef: 'public_explorer',
        action: action,
        targetEntityId: entityId,
        containsNaturalPersonPii: true,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  OwnershipStakeDto _toStakeDto(EffectiveOwnershipStake s) => OwnershipStakeDto(
        ownerId: UuidValue.fromString(s.ownerId),
        ownerName: s.ownerName,
        ownerKind: _toProtocolKind(s.ownerKind),
        effectiveMinPct: s.effectiveMinPct,
        effectiveMaxPct: s.effectiveMaxPct,
        isUbo: s.isUbo,
        isConfirmedUbo: s.isConfirmedUbo,
        isTerminalOwner: s.isTerminalOwner,
        pathCount: s.paths.length,
      );

  static IdentifierScheme _toProtocolScheme(DomainIdentifierScheme s) =>
      switch (s) {
        DomainIdentifierScheme.nzbn => IdentifierScheme.nzbn,
        DomainIdentifierScheme.nzCompanyNumber =>
          IdentifierScheme.nzCompanyNumber,
        DomainIdentifierScheme.auAbn => IdentifierScheme.auAbn,
        DomainIdentifierScheme.auAcn => IdentifierScheme.auAcn,
        DomainIdentifierScheme.gleifLei => IdentifierScheme.gleifLei,
        DomainIdentifierScheme.ukCrn => IdentifierScheme.ukCrn,
        DomainIdentifierScheme.usCik => IdentifierScheme.usCik,
        DomainIdentifierScheme.usEin => IdentifierScheme.usEin,
        DomainIdentifierScheme.other => IdentifierScheme.other,
      };

  static EntityKind _toProtocolKind(GraphEntityKind k) => switch (k) {
        GraphEntityKind.corporate => EntityKind.corporate,
        GraphEntityKind.naturalPerson => EntityKind.naturalPerson,
        GraphEntityKind.trust => EntityKind.trust,
        GraphEntityKind.unknown => EntityKind.unknown,
      };

  static GraphEntityKind _toDomainKind(EntityKind k) => switch (k) {
        EntityKind.corporate => GraphEntityKind.corporate,
        EntityKind.naturalPerson => GraphEntityKind.naturalPerson,
        EntityKind.trust => GraphEntityKind.trust,
        EntityKind.unknown => GraphEntityKind.unknown,
      };

  static RelationshipType _toProtocolRelationshipType(
    GraphRelationshipType r,
  ) =>
      switch (r) {
        GraphRelationshipType.shareholding => RelationshipType.shareholding,
        GraphRelationshipType.votingRights => RelationshipType.votingRights,
        GraphRelationshipType.controlRight => RelationshipType.controlRight,
        GraphRelationshipType.parentConsolidating =>
          RelationshipType.parentConsolidating,
        GraphRelationshipType.ultimateParent => RelationshipType.ultimateParent,
        GraphRelationshipType.officerDirector =>
          RelationshipType.officerDirector,
      };

  static GraphRelationshipType _toDomainRelationshipType(RelationshipType r) =>
      switch (r) {
        RelationshipType.shareholding => GraphRelationshipType.shareholding,
        RelationshipType.votingRights => GraphRelationshipType.votingRights,
        RelationshipType.controlRight => GraphRelationshipType.controlRight,
        RelationshipType.parentConsolidating =>
          GraphRelationshipType.parentConsolidating,
        RelationshipType.ultimateParent => GraphRelationshipType.ultimateParent,
        RelationshipType.officerDirector =>
          GraphRelationshipType.officerDirector,
      };
}
