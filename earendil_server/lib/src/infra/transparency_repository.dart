import 'package:serverpod/serverpod.dart';

import '../connectors/gleif_connector.dart';
import '../connectors/registry_connector.dart';
import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import '../generated/protocol.dart';

/// PostgreSQL persistence & live connector hydration service for Earendil.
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

    // Truncate oversized raw payloads defensively to keep rows lean.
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

    // Check if any identifier already maps to an existing CanonicalEntity.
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
          privacySuppressed: false,
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else if (entity.canonicalName != record.canonicalName ||
        entity.status != record.status ||
        (record.legalForm != null && entity.legalForm == null)) {
      entity = await CanonicalEntity.db.updateRow(
        session,
        entity.copyWith(
          canonicalName: record.canonicalName,
          status: record.status,
          legalForm: entity.legalForm ?? record.legalForm,
          incorporatedAt: entity.incorporatedAt ?? record.incorporatedAt,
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
    if (existing != null) return;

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
      final cleanId = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
      if (cleanId.length >= 4) {
        final idMatches = await EntityIdentifier.db.find(
          session,
          where: (t) {
            var cond = t.value.ilike('%$cleanId%');
            if (scheme != null) cond = cond & t.scheme.equals(scheme);
            return cond;
          },
          limit: limit,
        );
        for (final m in idMatches) {
          if (matchedIds.add(m.entityId)) {
            final e = await CanonicalEntity.db.findById(session, m.entityId);
            if (e != null && _matchesFilters(e, country: country, kind: kind)) {
              orderedEntities.add(e);
            }
          }
        }
      }

      final nameMatches = await CanonicalEntity.db.find(
        session,
        where: (t) {
          var cond = t.canonicalName.ilike('%$trimmed%');
          if (country != null && country.trim().length == 2) {
            cond = cond & t.primaryJurisdiction.equals(country.trim().toUpperCase());
          }
          if (kind != null) {
            cond = cond & t.entityKind.equals(kind);
          }
          return cond;
        },
        orderBy: (t) => t.updatedAt.desc(),
        limit: limit,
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
            cond = cond & t.primaryJurisdiction.equals(country.trim().toUpperCase());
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

    final capped = orderedEntities.take(limit).toList();
    return _hydrateSearchDtos(session, capped);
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
      results.add(
        EntitySearchResultDto(
          entity: entity,
          identifiers: identifiers,
          parentCount: parentCount,
          childCount: childCount,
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

  /// Returns a complete entity dossier with identifiers, source assertions, and direct edges.
  Future<EntityDossierDto?> getEntityDossier(
    Session session, {
    required UuidValue entityId,
  }) async {
    final entity = await CanonicalEntity.db.findById(session, entityId);
    if (entity == null) return null;

    if (entity.entityKind == EntityKind.naturalPerson) {
      await _logPiiAccess(session, entityId: entityId, action: 'getEntityDossier');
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
        // Keep payload lightweight over the wire for dossier provenance badges.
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
      if (r != null) relatedEntities.add(r);
    }

    return EntityDossierDto(
      entity: entity,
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
    var containsPersonPii = false;

    for (final id in visited) {
      final e = await CanonicalEntity.db.findById(session, id);
      if (e != null) {
        nodes.add(e);
        if (e.entityKind == EntityKind.naturalPerson) {
          containsPersonPii = true;
        }
        final eIds = await EntityIdentifier.db.find(
          session,
          where: (t) => t.entityId.equals(id),
        );
        identifiers.addAll(eIds);
      }
    }

    if (containsPersonPii) {
      await _logPiiAccess(
        session,
        entityId: entityId,
        action: 'getOwnershipGraph',
      );
    }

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

    final evalTime = (asOf ?? DateTime.now()).toUtc();
    final stakes = <OwnershipStakeDto>[];
    final ubos = <OwnershipStakeDto>[];
    final officers = <OfficerAppointmentDto>[];
    final personCompanies = <PersonCompanyLinkDto>[];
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
      focusEntity: focus,
      nodes: nodes,
      identifiers: identifiers,
      edges: collectedEdges.values.toList(),
      stakes: stakes,
      ubos: ubos,
      officers: officers,
      personCompanies: personCompanies,
      detectedCyclesCount: cyclesCount,
      asOf: evalTime,
    );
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

  /// Ensures the database has real, live CC0-1.0 GLEIF corporate groups hydrated on first visit.
  Future<List<EntitySearchResultDto>> ensureShowcaseSeeded(
    Session session, {
    required GleifConnector gleif,
  }) async {
    final existingCount = await CanonicalEntity.db.count(session);
    if (existingCount == 0) {
      // Hydrate two iconic ANZ corporate groups from live GLEIF Level 1 + Level 2 APIs:
      // 1) Fonterra Co-operative Group Limited (549300NCQQ9E4O5JX172)
      // 2) Air New Zealand Limited (2549005EEIR2FNT5R792)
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
        final lookup = await gleif.lookupByIdentifier(norm);
        if (lookup != null && lookup.entities.isNotEmpty) {
          await ingestFetchResult(session, lookup);
          final rels = await gleif.fetchRelationships(norm);
          await ingestFetchResult(session, rels);
        }
      }
    }

    return searchLocal(session, query: '', limit: 12);
  }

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
