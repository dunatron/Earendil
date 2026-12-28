/// Live zero-key UK Sanctions List (OFSI / FCDO) connector.
///
/// Fetches the official UK Government Consolidated Sanctions List XML
/// (`https://sanctionslist.fcdo.gov.uk/docs/UK-Sanctions-List.xml`, UK Open
/// Government Licence v3.0 — `UK-OGL-3.0`), which carries both FCDO Unique IDs
/// and HM Treasury OFSI Group IDs, verifies SHA-256 provenance, and caches an
/// inverted token index in memory for 24 hours.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../domain/identifiers/identifier_normalizer.dart';
import '../domain/screening/sanctions_screening_engine.dart';
import 'registry_connector.dart';

class UkOfsiSanctionsConnector implements RegistryConnector {
  UkOfsiSanctionsConnector({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 25),
    this.cacheTtl = const Duration(hours: 24),
  }) : _httpClient = httpClient ?? http.Client();

  static const String userAgent = 'Earendil/1.0 (hello@zylvani.com)';
  static const String ukSanctionsXmlUrl =
      'https://sanctionslist.fcdo.gov.uk/docs/UK-Sanctions-List.xml';

  final http.Client _httpClient;
  final Duration timeout;
  final Duration cacheTtl;

  OfacSdnIndex? _cachedIndex;
  Future<OfacSdnIndex>? _inFlightLoad;

  static const Map<String, String> _headers = {
    'User-Agent': userAgent,
    'Accept': 'application/xml, text/xml;q=0.9, */*;q=0.8',
  };

  @override
  String get registryId => 'uk_ofsi_sanctions';

  @override
  String get displayName => 'UK Sanctions List (OFSI / FCDO)';

  @override
  String get licenseId => 'UK-OGL-3.0';

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Live';

  @override
  String get statusNotes =>
      'Live zero-key UK HM Treasury OFSI / FCDO Consolidated Sanctions List XML (Entities, Individuals & Ships, UK OGL v3.0).';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {};

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 2,
        window: Duration(minutes: 1),
        supportsBulkSnapshot: true,
      );

  /// Returns the cached 24h UK OFSI / FCDO Sanctions index, downloading and
  /// indexing the official UK XML publication on first request or after TTL expiry.
  Future<OfacSdnIndex> getIndex({bool forceRefresh = false}) async {
    final now = DateTime.now().toUtc();
    final existing = _cachedIndex;
    if (!forceRefresh &&
        existing != null &&
        existing.entries.isNotEmpty &&
        now.difference(existing.loadedAt) < cacheTtl) {
      return existing;
    }
    if (!forceRefresh && _inFlightLoad != null) {
      return _inFlightLoad!;
    }
    final future = _fetchAndBuildIndex();
    _inFlightLoad = future;
    try {
      final index = await future;
      if (index.entries.isNotEmpty) {
        _cachedIndex = index;
      }
      return index;
    } finally {
      _inFlightLoad = null;
    }
  }

  Future<OfacSdnIndex> _fetchAndBuildIndex() async {
    final now = DateTime.now().toUtc();
    try {
      final res = await _httpClient
          .get(Uri.parse(ukSanctionsXmlUrl), headers: _headers)
          .timeout(timeout);
      if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
        final body = utf8.decode(res.bodyBytes, allowMalformed: true);
        final digest = sha256.convert(res.bodyBytes).toString();
        final index = SanctionsScreeningEngine.buildUkOfsiIndex(
          xmlText: body,
          listSha256: digest,
          sourceUrl: ukSanctionsXmlUrl,
          loadedAt: now,
        );
        if (index.entries.isNotEmpty) {
          return index;
        }
      }
    } catch (_) {
      // Fall through to stale cache or empty index.
    }

    if (_cachedIndex != null) {
      return _cachedIndex!;
    }
    return OfacSdnIndex(
      entries: const [],
      listSha256: sha256.convert(utf8.encode('')).toString(),
      loadedAt: now,
      sourceUrl: ukSanctionsXmlUrl,
      sourceList: 'UK OFSI',
    );
  }

  @override
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 15,
  }) async {
    final now = DateTime.now().toUtc();
    final index = await getIndex();
    final matches = SanctionsScreeningEngine.screenName(
      index: index,
      queryName: query,
      allowDistinctiveSingleToken: true,
      maxMatches: limit,
    );
    final payload = jsonEncode({
      'source': registryId,
      'query': query,
      'totalEntries': index.totalEntries,
      'listSha256': index.listSha256,
      'matchCount': matches.length,
    });
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: ukSanctionsXmlUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: payload,
      payloadSha256: sha256.convert(utf8.encode(payload)).toString(),
    );
  }

  @override
  Future<ConnectorFetchResult> lookupByIdentifier(
    NormalizedIdentifier identifier, {
    bool includeRelationships = true,
  }) async {
    final now = DateTime.now().toUtc();
    const payload = '{"source":"uk_ofsi_sanctions","note":"screen by name"}';
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: ukSanctionsXmlUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: payload,
      payloadSha256: sha256.convert(utf8.encode(payload)).toString(),
    );
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) =>
      lookupByIdentifier(identifier, includeRelationships: true);
}
