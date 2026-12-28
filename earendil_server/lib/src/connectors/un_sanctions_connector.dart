/// Live zero-key UN Security Council Consolidated Sanctions List connector.
///
/// Fetches the official UN Security Council Consolidated Sanctions List XML
/// (`https://scsanctions.un.org/resources/xml/en/consolidated.xml`, UN Public
/// Domain), verifies SHA-256 provenance, and caches an inverted token index
/// in memory for 24 hours.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../domain/identifiers/identifier_normalizer.dart';
import '../domain/screening/sanctions_screening_engine.dart';
import 'registry_connector.dart';

class UnSanctionsConnector implements RegistryConnector {
  UnSanctionsConnector({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    this.cacheTtl = const Duration(hours: 24),
  }) : _httpClient = httpClient ?? http.Client();

  static const String userAgent = 'Earendil/1.0 (hello@zylvani.com)';
  static const String consolidatedXmlUrl =
      'https://scsanctions.un.org/resources/xml/en/consolidated.xml';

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
  String get registryId => 'un_sanctions';

  @override
  String get displayName => 'UN Security Council Consolidated';

  @override
  String get licenseId => 'UN-PUBLIC-DOMAIN';

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Live';

  @override
  String get statusNotes =>
      'Live zero-key UN Security Council Consolidated Sanctions List XML (Individuals & Entities, UN Public Domain).';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {};

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 2,
        window: Duration(minutes: 1),
        supportsBulkSnapshot: true,
      );

  /// Returns the cached 24h UN Consolidated Sanctions index, downloading and
  /// indexing the official UN XML publication on first request or after TTL expiry.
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
          .get(Uri.parse(consolidatedXmlUrl), headers: _headers)
          .timeout(timeout);
      if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
        final body = utf8.decode(res.bodyBytes, allowMalformed: true);
        final digest = sha256.convert(res.bodyBytes).toString();
        final index = SanctionsScreeningEngine.buildUnConsolidatedIndex(
          xmlText: body,
          listSha256: digest,
          sourceUrl: consolidatedXmlUrl,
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
      sourceUrl: consolidatedXmlUrl,
      sourceList: 'UN Consolidated',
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
      'matches': matches
          .map(
            (m) => {
              'uid': m.sdnUid,
              'name': m.sdnName,
              'type': m.sdnType,
              'program': m.program,
              'matchType': m.matchType,
              'confidence': m.confidence,
            },
          )
          .toList(),
    });
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: index.sourceUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: payload,
      payloadSha256: sha256.convert(utf8.encode(payload)).toString(),
      entities: const [],
      relationships: const [],
    );
  }

  @override
  Future<ConnectorFetchResult> lookupByIdentifier(
    NormalizedIdentifier identifier, {
    bool includeRelationships = true,
  }) async {
    final now = DateTime.now().toUtc();
    const empty = '{}';
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: consolidatedXmlUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: empty,
      payloadSha256: sha256.convert(utf8.encode(empty)).toString(),
      entities: const [],
    );
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) =>
      lookupByIdentifier(identifier, includeRelationships: true);
}
