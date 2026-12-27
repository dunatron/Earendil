/// Swappable Sandbox Mock implementations of [RegistryConnector] for
/// NZ MBIE, AU ABR, and UK Companies House.
///
/// Each adapter implements the exact [RegistryConnector] interface and is
/// automatically swapped out for its live HTTP counterpart by
/// [EarendilConnectorRegistry.fromEnvironment] as soon as the corresponding
/// free API key environment variable is set.
library;

import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import 'registry_connector.dart';
import 'sandbox_transparency_fixtures.dart';

abstract class _BaseSandboxMockConnector implements RegistryConnector {
  const _BaseSandboxMockConnector({
    required this.mockSourceRegistry,
    required this.requiredEnvVar,
  });

  final String mockSourceRegistry;
  final String requiredEnvVar;

  List<ConnectorEntityRecord> get fixtureEntities;
  List<ConnectorRelationshipRecord> get fixtureRelationships;

  @override
  String get licenseId => SandboxTransparencyFixtures.sandboxLicenseId;

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Sandbox Mock';

  @override
  Future<ConnectorFetchResult?> lookupByIdentifier(
    NormalizedIdentifier identifier,
  ) async {
    final matches = fixtureEntities
        .where(
          (e) => e.identifiers.any(
            (id) =>
                id.scheme == identifier.scheme &&
                id.normalizedValue == identifier.normalizedValue,
          ),
        )
        .toList();
    if (matches.isEmpty) return null;
    return SandboxTransparencyFixtures.buildFetchResult(
      sourceRegistry: mockSourceRegistry,
      sourceUrl: 'sandbox://$registryId/lookup/${identifier.canonicalKey}',
      entities: matches,
    );
  }

  @override
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 20,
  }) async {
    final q = query.trim().toLowerCase();
    final cleanId = query.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final countryUpper = country?.trim().toUpperCase();

    final matches = fixtureEntities.where((e) {
      if (!includeNaturalPersons &&
          e.entityKind == GraphEntityKind.naturalPerson) {
        return false;
      }
      if (countryUpper != null &&
          countryUpper.length == 2 &&
          e.primaryJurisdiction.toUpperCase() != countryUpper) {
        return false;
      }
      if (q.isEmpty) return true;
      // Never match suppressed natural persons by raw name.
      final searchableName =
          e.privacySuppressed ? '[suppressed]' : e.canonicalName.toLowerCase();
      if (searchableName.contains(q)) return true;
      if (cleanId.length >= 4 &&
          e.identifiers.any((id) => id.normalizedValue.contains(cleanId))) {
        return true;
      }
      return false;
    }).take(limit).toList();

    return SandboxTransparencyFixtures.buildFetchResult(
      sourceRegistry: mockSourceRegistry,
      sourceUrl: 'sandbox://$registryId/search?q=${Uri.encodeQueryComponent(query)}',
      entities: matches,
    );
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) async {
    final rels = fixtureRelationships.where((r) {
      final matchesTarget =
          r.targetIdentifier.scheme == identifier.scheme &&
          r.targetIdentifier.normalizedValue == identifier.normalizedValue;
      final matchesSource =
          r.sourceIdentifier != null &&
          r.sourceIdentifier!.scheme == identifier.scheme &&
          r.sourceIdentifier!.normalizedValue == identifier.normalizedValue;
      return matchesTarget || matchesSource;
    }).toList();

    return SandboxTransparencyFixtures.buildFetchResult(
      sourceRegistry: mockSourceRegistry,
      sourceUrl:
          'sandbox://$registryId/relationships/${identifier.canonicalKey}',
      entities: fixtureEntities,
      relationships: rels,
    );
  }
}

class MockNzMbieConnector extends _BaseSandboxMockConnector {
  const MockNzMbieConnector()
      : super(
          mockSourceRegistry: 'nz_mbie_mock',
          requiredEnvVar: 'NZ_MBIE_API_KEY',
        );

  @override
  String get registryId => 'nz_mbie';

  @override
  String get displayName => 'NZ MBIE Companies Office & NZBN';

  @override
  String get statusNotes =>
      'Sandbox mock active (Southern Cross NZ entities, directors & shareholdings) — set NZ_MBIE_API_KEY to swap to live MBIE API.';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {
        DomainIdentifierScheme.nzbn,
        DomainIdentifierScheme.nzCompanyNumber,
      };

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 60,
        window: Duration(minutes: 1),
      );

  @override
  List<ConnectorEntityRecord> get fixtureEntities =>
      SandboxTransparencyFixtures.nzEntities;

  @override
  List<ConnectorRelationshipRecord> get fixtureRelationships =>
      SandboxTransparencyFixtures.nzRelationships;
}

class MockAuAbrConnector extends _BaseSandboxMockConnector {
  const MockAuAbrConnector()
      : super(
          mockSourceRegistry: 'au_abr_mock',
          requiredEnvVar: 'AU_ABR_GUID',
        );

  @override
  String get registryId => 'au_abr';

  @override
  String get displayName => 'AU Australian Business Register (ABR)';

  @override
  String get statusNotes =>
      'Sandbox mock active (Southern Cross AU ABN/ACN holdings & cross-border directors) — set AU_ABR_GUID to swap to live ABR Web Services.';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {
        DomainIdentifierScheme.auAbn,
        DomainIdentifierScheme.auAcn,
      };

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 120,
        window: Duration(minutes: 1),
      );

  @override
  List<ConnectorEntityRecord> get fixtureEntities =>
      SandboxTransparencyFixtures.auEntities;

  @override
  List<ConnectorRelationshipRecord> get fixtureRelationships =>
      SandboxTransparencyFixtures.auRelationships;
}

class MockUkCompaniesHouseConnector extends _BaseSandboxMockConnector {
  const MockUkCompaniesHouseConnector()
      : super(
          mockSourceRegistry: 'uk_ch_mock',
          requiredEnvVar: 'UK_CH_API_KEY',
        );

  @override
  String get registryId => 'uk_companies_house';

  @override
  String get displayName => 'UK Companies House & PSC Register';

  @override
  String get statusNotes =>
      'Sandbox mock active (UK TopCo, 25%–50% PSC band & cross-border officers) — set UK_CH_API_KEY to swap to live Companies House API.';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {
        DomainIdentifierScheme.ukCrn,
      };

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 600,
        window: Duration(minutes: 5),
        supportsBulkSnapshot: true,
        supportsStreamingDelta: true,
      );

  @override
  List<ConnectorEntityRecord> get fixtureEntities =>
      SandboxTransparencyFixtures.ukEntities;

  @override
  List<ConnectorRelationshipRecord> get fixtureRelationships =>
      SandboxTransparencyFixtures.ukRelationships;
}
