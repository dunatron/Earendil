/// Environment-driven connector factory for Earendil.
///
/// Automatically instantiates live HTTP connectors when their free API key
/// environment variable is present, and falls back to clearly-labeled
/// Sandbox Mock implementations of the exact same [RegistryConnector] interface
/// when keys are not yet configured.
library;

import 'dart:io';

import 'au_asic_connector.dart';
import 'env_gated_connectors.dart';
import 'gleif_connector.dart';
import 'registry_connector.dart';
import 'uk_ofsi_sanctions_connector.dart';
import 'un_sanctions_connector.dart';
import 'us_ofac_sdn_connector.dart';
import 'us_sec_edgar_connector.dart';

class EarendilConnectorRegistry {
  EarendilConnectorRegistry({
    GleifConnector? gleif,
    UsSecEdgarConnector? usSecEdgar,
    UsOfacSdnConnector? usOfacSdn,
    UnSanctionsConnector? unSanctions,
    UkOfsiSanctionsConnector? ukOfsiSanctions,
    AuAsicConnector? auAsic,
    RegistryConnector? nzMbie,
    RegistryConnector? auAbr,
    RegistryConnector? ukCh,
  })  : gleif = gleif ?? GleifConnector(),
        usSecEdgar = usSecEdgar ?? UsSecEdgarConnector(),
        usOfacSdn = usOfacSdn ?? UsOfacSdnConnector(),
        unSanctions = unSanctions ?? UnSanctionsConnector(),
        ukOfsiSanctions = ukOfsiSanctions ?? UkOfsiSanctionsConnector(),
        auAsic = auAsic ?? const AuAsicConnector(),
        nzMbie = nzMbie ?? _resolveNzMbie(Platform.environment),
        auAbr = auAbr ?? _resolveAuAbr(Platform.environment),
        ukCh = ukCh ?? _resolveUkCh(Platform.environment);

  factory EarendilConnectorRegistry.fromEnvironment({
    Map<String, String>? environment,
    GleifConnector? gleif,
    UsSecEdgarConnector? usSecEdgar,
    UsOfacSdnConnector? usOfacSdn,
    UnSanctionsConnector? unSanctions,
    UkOfsiSanctionsConnector? ukOfsiSanctions,
    AuAsicConnector? auAsic,
  }) {
    final env = environment ?? Platform.environment;
    return EarendilConnectorRegistry(
      gleif: gleif ?? GleifConnector(),
      usSecEdgar: usSecEdgar ?? UsSecEdgarConnector(),
      usOfacSdn: usOfacSdn ?? UsOfacSdnConnector(),
      unSanctions: unSanctions ?? UnSanctionsConnector(),
      ukOfsiSanctions: ukOfsiSanctions ?? UkOfsiSanctionsConnector(),
      auAsic: auAsic ?? const AuAsicConnector(),
      nzMbie: _resolveNzMbie(env),
      auAbr: _resolveAuAbr(env),
      ukCh: _resolveUkCh(env),
    );
  }

  final GleifConnector gleif;
  final UsSecEdgarConnector usSecEdgar;
  final UsOfacSdnConnector usOfacSdn;
  final UnSanctionsConnector unSanctions;
  final UkOfsiSanctionsConnector ukOfsiSanctions;
  final AuAsicConnector auAsic;
  final RegistryConnector nzMbie;
  final RegistryConnector auAbr;
  final RegistryConnector ukCh;

  List<RegistryConnector> get all => [
        gleif,
        usSecEdgar,
        usOfacSdn,
        unSanctions,
        ukOfsiSanctions,
        auAsic,
        nzMbie,
        auAbr,
        ukCh,
      ];

  /// Connectors backed by swappable env-gated live/sandbox implementations.
  List<RegistryConnector> get swappableConnectors => [nzMbie, auAbr, ukCh];

  bool get hasAnySandboxMock =>
      swappableConnectors.any((c) => c.licenseId == 'SANDBOX-MOCK');

  static bool _hasKey(Map<String, String> env, String key) {
    final val = env[key];
    return val != null && val.trim().isNotEmpty;
  }

  static RegistryConnector _resolveNzMbie(Map<String, String> env) =>
      _hasKey(env, 'NZ_MBIE_API_KEY')
          ? NzMbieConnector(environment: env)
          : const MockNzMbieConnector();

  static RegistryConnector _resolveAuAbr(Map<String, String> env) =>
      _hasKey(env, 'AU_ABR_GUID')
          ? AuAbrConnector(environment: env)
          : const MockAuAbrConnector();

  static RegistryConnector _resolveUkCh(Map<String, String> env) =>
      _hasKey(env, 'UK_CH_API_KEY')
          ? UkCompaniesHouseConnector(environment: env)
          : const MockUkCompaniesHouseConnector();
}
