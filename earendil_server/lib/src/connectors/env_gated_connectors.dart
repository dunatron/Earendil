import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../domain/identifiers/identifier_normalizer.dart';
import 'au_asic_connector.dart';
import 'gleif_connector.dart';
import 'registry_connector.dart';

abstract class _EnvGatedConnector implements RegistryConnector {
  const _EnvGatedConnector({required this.envVarName});

  final String envVarName;

  @override
  bool get isConfigured {
    final val = Platform.environment[envVarName];
    return val != null && val.trim().isNotEmpty;
  }

  @override
  String get statusLabel => isConfigured ? 'Configured' : 'Awaiting Free Key';

  @override
  Future<ConnectorFetchResult?> lookupByIdentifier(
    NormalizedIdentifier identifier,
  ) async =>
      null;

  @override
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 20,
  }) async =>
      _unconfiguredResult();

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) async =>
      _unconfiguredResult();

  ConnectorFetchResult _unconfiguredResult() {
    final body = jsonEncode({
      'registry': registryId,
      'configured': isConfigured,
      'envVar': envVarName,
    });
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: 'env://$envVarName',
      licenseId: licenseId,
      observedAt: DateTime.now().toUtc(),
      rawPayloadJson: body,
      payloadSha256: sha256.convert(utf8.encode(body)).toString(),
    );
  }
}

class NzMbieConnector extends _EnvGatedConnector {
  const NzMbieConnector() : super(envVarName: 'NZ_MBIE_API_KEY');

  @override
  String get registryId => 'nz_mbie';

  @override
  String get displayName => 'NZ MBIE Companies Office & NZBN';

  @override
  String get licenseId => 'CC-BY-4.0';

  @override
  String get statusNotes => isConfigured
      ? 'NZ_MBIE_API_KEY present — ready for live NZBN, directors & shareholding lookups.'
      : 'Set free NZ_MBIE_API_KEY (api.business.govt.nz) to enable live NZ directors & shareholdings.';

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
}

class AuAbrConnector extends _EnvGatedConnector {
  const AuAbrConnector() : super(envVarName: 'AU_ABR_GUID');

  @override
  String get registryId => 'au_abr';

  @override
  String get displayName => 'AU Australian Business Register (ABR)';

  @override
  String get licenseId => 'CC-BY-4.0';

  @override
  String get statusNotes => isConfigured
      ? 'AU_ABR_GUID present — ready for live ABN & ACN resolution.'
      : 'Set free AU_ABR_GUID (abr.business.gov.au) to enable live ABN/ACN resolution.';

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
}

class UkCompaniesHouseConnector extends _EnvGatedConnector {
  const UkCompaniesHouseConnector() : super(envVarName: 'UK_CH_API_KEY');

  @override
  String get registryId => 'uk_companies_house';

  @override
  String get displayName => 'UK Companies House & PSC Register';

  @override
  String get licenseId => 'OGL-UK-3.0';

  @override
  String get statusNotes => isConfigured
      ? 'UK_CH_API_KEY present — ready for live UK CRN, officers & PSC UBO lookups.'
      : 'Set free UK_CH_API_KEY (developer.company-information.service.gov.uk) to enable UK PSC & directors.';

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
}

class EarendilConnectorRegistry {
  EarendilConnectorRegistry({
    GleifConnector? gleif,
    AuAsicConnector? auAsic,
    NzMbieConnector? nzMbie,
    AuAbrConnector? auAbr,
    UkCompaniesHouseConnector? ukCh,
  })  : gleif = gleif ?? GleifConnector(),
        auAsic = auAsic ?? const AuAsicConnector(),
        nzMbie = nzMbie ?? const NzMbieConnector(),
        auAbr = auAbr ?? const AuAbrConnector(),
        ukCh = ukCh ?? const UkCompaniesHouseConnector();

  final GleifConnector gleif;
  final AuAsicConnector auAsic;
  final NzMbieConnector nzMbie;
  final AuAbrConnector auAbr;
  final UkCompaniesHouseConnector ukCh;

  List<RegistryConnector> get all => [gleif, auAsic, nzMbie, auAbr, ukCh];
}
