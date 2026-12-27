/// Abstract port for official zero-cost open company & people registry connectors.
///
/// Supported adapters implementing this interface:
/// - GLEIF LEI (Level 1 + Level 2 direct/ultimate consolidating parents, no key)
/// - AU ASIC data.gov.au bulk CSV (CC-BY-4.0, no key)
/// - NZ MBIE (NZBN + Companies Register, live when NZ_MBIE_API_KEY is set, else Sandbox Mock)
/// - AU ABR Web Services (live when AU_ABR_GUID is set, else Sandbox Mock)
/// - UK Companies House + PSC (live when UK_CH_API_KEY is set, else Sandbox Mock)
library;

import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';

class RegistryRateLimitPolicy {
  const RegistryRateLimitPolicy({
    required this.maxRequestsPerWindow,
    required this.window,
    this.supportsBulkSnapshot = false,
    this.supportsStreamingDelta = false,
  });

  final int maxRequestsPerWindow;
  final Duration window;
  final bool supportsBulkSnapshot;
  final bool supportsStreamingDelta;
}

class ConnectorEntityRecord {
  const ConnectorEntityRecord({
    required this.canonicalName,
    required this.entityKind,
    required this.primaryJurisdiction,
    required this.status,
    required this.identifiers,
    this.legalForm,
    this.incorporatedAt,
    this.dissolvedAt,
    this.privacySuppressed = false,
  });

  final String canonicalName;
  final GraphEntityKind entityKind;
  final String primaryJurisdiction;
  final String status;
  final List<NormalizedIdentifier> identifiers;
  final String? legalForm;
  final DateTime? incorporatedAt;
  final DateTime? dissolvedAt;
  final bool privacySuppressed;
}

class ConnectorRelationshipRecord {
  const ConnectorRelationshipRecord({
    required this.sourceEntityName,
    required this.sourceEntityKind,
    required this.targetIdentifier,
    required this.relationshipType,
    this.sourceIdentifier,
    this.sharePctMin,
    this.sharePctMax,
    this.votingPctMin,
    this.votingPctMax,
    this.controlBasis,
    this.validFrom,
    this.validTo,
  });

  final String sourceEntityName;
  final GraphEntityKind sourceEntityKind;
  final NormalizedIdentifier? sourceIdentifier;
  final NormalizedIdentifier targetIdentifier;
  final GraphRelationshipType relationshipType;
  final double? sharePctMin;
  final double? sharePctMax;
  final double? votingPctMin;
  final double? votingPctMax;
  final String? controlBasis;
  final DateTime? validFrom;
  final DateTime? validTo;
}

class ConnectorFetchResult {
  const ConnectorFetchResult({
    required this.sourceRegistry,
    required this.sourceUrl,
    required this.licenseId,
    required this.observedAt,
    required this.rawPayloadJson,
    required this.payloadSha256,
    this.entities = const [],
    this.relationships = const [],
  });

  final String sourceRegistry;
  final String sourceUrl;
  final String licenseId;
  final DateTime observedAt;
  final String rawPayloadJson;
  final String payloadSha256;
  final List<ConnectorEntityRecord> entities;
  final List<ConnectorRelationshipRecord> relationships;
}

abstract interface class RegistryConnector {
  /// Stable registry key (e.g. 'gleif', 'au_asic', 'nz_mbie', 'au_abr', 'uk_companies_house').
  String get registryId;

  /// Human-readable display name.
  String get displayName;

  /// Open data license identifier (e.g. 'CC0-1.0', 'OGL-UK-3.0', 'CC-BY-4.0', 'SANDBOX-MOCK').
  String get licenseId;

  /// Whether this connector is currently configured and ready for queries.
  bool get isConfigured;

  /// Short human-readable status label (e.g. 'Live', 'Bulk Ready', 'Sandbox Mock').
  String get statusLabel;

  /// Short operational note explaining coverage or required env var.
  String get statusNotes;

  /// Identifier schemes this connector can resolve directly.
  Set<DomainIdentifierScheme> get supportedSchemes;

  /// Rate limit & bulk/streaming capabilities.
  RegistryRateLimitPolicy get rateLimitPolicy;

  /// Looks up an entity by a normalized official identifier.
  Future<ConnectorFetchResult?> lookupByIdentifier(
    NormalizedIdentifier identifier,
  );

  /// Searches companies or natural persons (directors/PSCs) by name.
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 20,
  });

  /// Fetches parent-child, shareholding, UBO, and officer/director edges.
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  );
}
