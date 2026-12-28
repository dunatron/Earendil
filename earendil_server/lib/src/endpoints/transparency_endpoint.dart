import 'package:serverpod/serverpod.dart';

import '../connectors/connector_registry.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import '../generated/protocol.dart';
import '../infra/transparency_repository.dart';

/// Core Earendil company & people transparency RPC endpoint.
class TransparencyEndpoint extends Endpoint {
  TransparencyEndpoint({
    EarendilConnectorRegistry? connectors,
    TransparencyRepository? repository,
  })  : _connectors = connectors ?? EarendilConnectorRegistry.fromEnvironment(),
        _repository = repository ?? const TransparencyRepository();

  final EarendilConnectorRegistry _connectors;
  final TransparencyRepository _repository;

  Future<String> health(Session session) async => 'ok';

  Future<NormalizedIdentifierDto> normalizeIdentifier(
    Session session, {
    required String country,
    required IdentifierScheme scheme,
    required String value,
  }) async {
    final result = IdentifierNormalizer.normalize(
      country: country,
      scheme: _toDomainScheme(scheme),
      value: value,
    );
    return NormalizedIdentifierDto(
      country: result.country,
      scheme: scheme,
      rawValue: result.rawValue,
      normalizedValue: result.normalizedValue,
      isValid: result.isValid,
      validationMessage: result.validationMessage,
    );
  }

  /// Searches persisted entities and queries live GLEIF + configured/sandbox connectors.
  Future<List<EntitySearchResultDto>> searchEntities(
    Session session, {
    required String query,
    String? country,
    IdentifierScheme? scheme,
    EntityKind? kind,
    bool includeLiveGleif = true,
    int limit = 20,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      if (includeLiveGleif && kind != EntityKind.naturalPerson) {
        final live = await _connectors.gleif.searchByName(
          query: trimmed,
          country: country,
          limit: limit.clamp(1, 15),
        );
        if (live.entities.isNotEmpty) {
          await _repository.ingestFetchResult(session, live);
        }

        final secLive = await _connectors.usSecEdgar.searchByName(
          query: trimmed,
          country: country,
          limit: limit.clamp(1, 3),
        );
        if (secLive.entities.isNotEmpty || secLive.relationships.isNotEmpty) {
          await _repository.ingestFetchResult(session, secLive);
        }
      }

      for (final connector in _connectors.swappableConnectors) {
        if (!connector.isConfigured) continue;
        final res = await connector.searchByName(
          query: trimmed,
          country: country,
          includeNaturalPersons: kind == null || kind == EntityKind.naturalPerson,
          limit: limit.clamp(1, 15),
        );
        if (res.entities.isNotEmpty || res.relationships.isNotEmpty) {
          await _repository.ingestFetchResult(session, res);
        }
      }
    }

    return _repository.searchLocal(
      session,
      query: trimmed,
      country: country,
      scheme: scheme,
      kind: kind,
      limit: limit.clamp(1, 50),
    );
  }

  /// Returns an entity's full dossier, optionally hydrating live GLEIF Level 2 edges first.
  Future<EntityDossierDto?> getEntityDossier(
    Session session, {
    required UuidValue entityId,
    bool hydrateLive = true,
  }) async {
    if (hydrateLive) {
      await _repository.reconcileCrossRegistryEntity(
        session,
        entityId: entityId,
        gleif: _connectors.gleif,
        secEdgar: _connectors.usSecEdgar,
      );
      await _repository.hydrateGleifRelationships(
        session,
        entityId: entityId,
        gleif: _connectors.gleif,
      );
      await _repository.hydrateSecEdgarSubsidiaries(
        session,
        entityId: entityId,
        secEdgar: _connectors.usSecEdgar,
      );
    }
    return _repository.getEntityDossier(session, entityId: entityId);
  }

  /// Returns the ownership & people transparency graph around an entity.
  Future<OwnershipGraphDto?> getOwnershipGraph(
    Session session, {
    required UuidValue entityId,
    DateTime? asOf,
    bool hydrateLive = true,
  }) async {
    if (hydrateLive) {
      await _repository.reconcileCrossRegistryEntity(
        session,
        entityId: entityId,
        gleif: _connectors.gleif,
        secEdgar: _connectors.usSecEdgar,
      );
      await _repository.hydrateGleifRelationships(
        session,
        entityId: entityId,
        gleif: _connectors.gleif,
      );
      await _repository.hydrateSecEdgarSubsidiaries(
        session,
        entityId: entityId,
        secEdgar: _connectors.usSecEdgar,
      );
    }
    return _repository.getOwnershipGraph(
      session,
      entityId: entityId,
      asOf: asOf,
    );
  }

  /// Compares effective ownership stakes and officers between two historical dates.
  Future<OwnershipDiffDto?> getOwnershipDiff(
    Session session, {
    required UuidValue entityId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    return _repository.getOwnershipDiff(
      session,
      entityId: entityId,
      fromDate: fromDate,
      toDate: toDate,
    );
  }

  /// Lists all companies and people currently tracked on the PostgreSQL watchlist.
  Future<List<WatchlistItemDto>> listWatchlist(Session session) async {
    return _repository.listWatchlist(session);
  }

  /// Adds or removes an entity from the PostgreSQL watchlist.
  Future<bool> toggleWatchlist(
    Session session, {
    required UuidValue entityId,
    String? note,
  }) async {
    return _repository.toggleWatchlist(
      session,
      entityId: entityId,
      note: note,
    );
  }

  /// Updates the investigator note on a watched entity in PostgreSQL.
  Future<WatchlistItemDto?> updateWatchlistNote(
    Session session, {
    required UuidValue entityId,
    String? note,
  }) async {
    return _repository.updateWatchlistNote(
      session,
      entityId: entityId,
      note: note,
    );
  }

  /// Screens an entity and all connected UBOs, officers, and subsidiaries in
  /// its active ownership graph against the live US Treasury OFAC SDN list.
  Future<SanctionsScreeningResultDto> screenEntitySanctions(
    Session session, {
    required UuidValue entityId,
  }) async {
    return _repository.screenEntitySanctions(
      session,
      entityId: entityId,
      ofacConnector: _connectors.usOfacSdn,
      unConnector: _connectors.unSanctions,
      ukOfsiConnector: _connectors.ukOfsiSanctions,
    );
  }


  /// Batch-screens every entity on the PostgreSQL watchlist against the live
  /// US OFAC SDN + UN Consolidated + UK OFSI sanctions lists.
  Future<WatchlistScreeningResultDto> screenWatchlist(Session session) async {
    return _repository.screenWatchlist(
      session,
      ofacConnector: _connectors.usOfacSdn,
      unConnector: _connectors.unSanctions,
      ukOfsiConnector: _connectors.ukOfsiSanctions,
    );
  }

  /// Screens any arbitrary company or natural-person name against the live
  /// US Treasury OFAC SDN list.
  Future<SanctionsScreeningResultDto> screenAdHocName(
    Session session, {
    required String queryName,
  }) async {
    return _repository.screenAdHocName(
      session,
      queryName: queryName,
      ofacConnector: _connectors.usOfacSdn,
      unConnector: _connectors.unSanctions,
      ukOfsiConnector: _connectors.ukOfsiSanctions,
    );
  }

  /// Parses and ingests an AU ASIC bulk CSV snapshot with CC-BY-4.0 SHA-256 provenance.
  Future<AsicIngestSummaryDto> ingestAuAsicCsv(
    Session session, {
    required String csvContent,
  }) async {
    return _repository.ingestAuAsicCsv(
      session,
      csvContent: csvContent,
      connector: _connectors.auAsic,
    );
  }

  /// Reconciles cross-registry identifiers (e.g., US SEC CIK <-> GLEIF LEI) onto
  /// the same canonical entity and safely merges any duplicate record.
  Future<CanonicalEntity?> reconcileCrossRegistryEntity(
    Session session, {
    required UuidValue entityId,
  }) async {
    return _repository.reconcileCrossRegistryEntity(
      session,
      entityId: entityId,
      gleif: _connectors.gleif,
      secEdgar: _connectors.usSecEdgar,
    );
  }

  /// Performs bounded live multi-hop corporate tree expansion across GLEIF Level 2
  /// and US SEC EDGAR Exhibit 21 filings, persisting discovered entities & edges.
  Future<TreeExpansionSummaryDto> expandCorporateTree(
    Session session, {
    required UuidValue entityId,
    int maxDepth = 2,
  }) async {
    return _repository.expandCorporateTree(
      session,
      entityId: entityId,
      gleif: _connectors.gleif,
      secEdgar: _connectors.usSecEdgar,
      maxDepth: maxDepth,
    );
  }

  /// Finds shortest connection paths between two entities ("How are A & B connected?").
  Future<List<ConnectionPathDto>> findConnectionPaths(
    Session session, {
    required UuidValue fromEntityId,
    required UuidValue toEntityId,
    DateTime? asOf,
  }) async {
    return _repository.findConnectionPaths(
      session,
      fromEntityId: fromEntityId,
      toEntityId: toEntityId,
      asOf: asOf,
    );
  }

  /// Exports a structured, SHA-256 provenance-verified JSON transparency dossier.
  Future<String?> exportDossierJson(
    Session session, {
    required UuidValue entityId,
  }) async {
    return _repository.exportDossierJson(session, entityId: entityId);
  }

  /// Exports an OpenOwnership Beneficial Ownership Data Standard (BODS) v0.4 JSON array.
  Future<String?> exportBodsV04Json(
    Session session, {
    required UuidValue entityId,
    DateTime? asOf,
  }) async {
    return _repository.exportBodsV04Json(
      session,
      entityId: entityId,
      asOf: asOf,
    );
  }

  /// Lists all official open connectors and their Live vs Sandbox Mock status.
  Future<List<ConnectorStatusDto>> listConnectorStatuses(
    Session session,
  ) async {
    return _connectors.all
        .map(
          (c) => ConnectorStatusDto(
            registryId: c.registryId,
            displayName: c.displayName,
            licenseId: c.licenseId,
            isConfigured: c.isConfigured,
            statusLabel: c.statusLabel,
            supportedSchemes: c.supportedSchemes.map((s) => s.name).toList(),
            notes: c.statusNotes,
          ),
        )
        .toList();
  }

  /// Returns live PostgreSQL entity, identifier, assertion, and edge telemetry.
  Future<TransparencyStatsDto> getStats(Session session) async {
    final all = _connectors.all;
    final active = all.where((c) => c.isConfigured).length;
    return _repository.getStats(
      session,
      activeConnectors: active,
      totalConnectors: all.length,
    );
  }

  /// Idempotently seeds the cross-border NZ/AU/UK sandbox group.
  Future<List<EntitySearchResultDto>> seedSandboxDemo(Session session) async {
    await _repository.seedSandboxDemo(session);
    return _repository.searchLocal(session, query: 'Southern Cross', limit: 12);
  }

  /// Idempotently hydrates live GLEIF groups + sandbox demo group on first visit.
  Future<List<EntitySearchResultDto>> ensureShowcaseSeeded(
    Session session,
  ) async {
    return _repository.ensureShowcaseSeeded(
      session,
      connectors: _connectors,
    );
  }

  DomainIdentifierScheme _toDomainScheme(IdentifierScheme scheme) =>
      switch (scheme) {
        IdentifierScheme.nzbn => DomainIdentifierScheme.nzbn,
        IdentifierScheme.nzCompanyNumber =>
          DomainIdentifierScheme.nzCompanyNumber,
        IdentifierScheme.auAbn => DomainIdentifierScheme.auAbn,
        IdentifierScheme.auAcn => DomainIdentifierScheme.auAcn,
        IdentifierScheme.gleifLei => DomainIdentifierScheme.gleifLei,
        IdentifierScheme.ukCrn => DomainIdentifierScheme.ukCrn,
        IdentifierScheme.usCik => DomainIdentifierScheme.usCik,
        IdentifierScheme.usEin => DomainIdentifierScheme.usEin,
        IdentifierScheme.other => DomainIdentifierScheme.other,
      };
}
