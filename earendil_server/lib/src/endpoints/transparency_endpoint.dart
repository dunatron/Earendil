import 'package:serverpod/serverpod.dart';

import '../connectors/env_gated_connectors.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import '../generated/protocol.dart';
import '../infra/transparency_repository.dart';

/// Core Earendil company & people transparency RPC endpoint.
class TransparencyEndpoint extends Endpoint {
  TransparencyEndpoint({
    EarendilConnectorRegistry? connectors,
    TransparencyRepository? repository,
  })  : _connectors = connectors ?? EarendilConnectorRegistry(),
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

  /// Searches persisted entities and optionally queries live GLEIF API to enrich Postgres.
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
    if (trimmed.isNotEmpty && includeLiveGleif && kind != EntityKind.naturalPerson) {
      final live = await _connectors.gleif.searchByName(
        query: trimmed,
        country: country,
        limit: limit.clamp(1, 15),
      );
      if (live.entities.isNotEmpty) {
        await _repository.ingestFetchResult(session, live);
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
      await _repository.hydrateGleifRelationships(
        session,
        entityId: entityId,
        gleif: _connectors.gleif,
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
      await _repository.hydrateGleifRelationships(
        session,
        entityId: entityId,
        gleif: _connectors.gleif,
      );
    }
    return _repository.getOwnershipGraph(
      session,
      entityId: entityId,
      asOf: asOf,
    );
  }

  /// Lists all official open connectors and their live configuration status.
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

  /// Idempotently hydrates real public GLEIF corporate groups on first visit.
  Future<List<EntitySearchResultDto>> ensureShowcaseSeeded(
    Session session,
  ) async {
    return _repository.ensureShowcaseSeeded(
      session,
      gleif: _connectors.gleif,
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
        IdentifierScheme.other => DomainIdentifierScheme.other,
      };
}
