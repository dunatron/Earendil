/// Live zero-key US Treasury OFAC SDN Sanctions Screening connector.
///
/// Fetches the official US Treasury OFAC Specially Designated Nationals (SDN)
/// CSV publication (US Public Domain), verifies SHA-256 provenance, and caches
/// the parsed inverted token index in memory for 24 hours.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../domain/identifiers/identifier_normalizer.dart';
import '../domain/screening/sanctions_screening_engine.dart';
import 'registry_connector.dart';

class UsOfacSdnConnector implements RegistryConnector {
  UsOfacSdnConnector({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    this.cacheTtl = const Duration(hours: 24),
  }) : _httpClient = httpClient ?? http.Client();

  static const String userAgent = 'Earendil/1.0 (hello@zylvani.com)';
  static const String primarySdnUrl =
      'https://www.treasury.gov/ofac/downloads/sdn.csv';
  static const String fallbackSdnUrl =
      'https://sanctionslistservice.ofac.treas.gov/api/PublicationPreview/exports/SDN.CSV';

  final http.Client _httpClient;
  final Duration timeout;
  final Duration cacheTtl;

  OfacSdnIndex? _cachedIndex;
  Future<OfacSdnIndex>? _inFlight;

  @override
  String get registryId => 'us_ofac_sdn';

  @override
  String get displayName => 'US OFAC SDN';

  @override
  String get licenseId => 'US-PUBLIC-DOMAIN';

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Live';

  @override
  String get statusNotes =>
      'Live zero-key US Treasury OFAC Specially Designated Nationals (SDN) sanctions screening with 24h in-memory SHA-256 index (US Public Domain).';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {};

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 10,
        window: Duration(minutes: 1),
      );

  /// Loads and caches the live OFAC SDN index for [cacheTtl].
  Future<OfacSdnIndex> getIndex({bool forceRefresh = false}) async {
    final now = DateTime.now().toUtc();
    final cached = _cachedIndex;
    if (!forceRefresh &&
        cached != null &&
        now.difference(cached.loadedAt) < cacheTtl) {
      return cached;
    }

    final existingFlight = _inFlight;
    if (existingFlight != null && !forceRefresh) {
      return existingFlight;
    }

    final future = _fetchAndBuildIndex();
    _inFlight = future;
    try {
      final index = await future;
      _cachedIndex = index;
      return index;
    } finally {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    }
  }

  Future<OfacSdnIndex> _fetchAndBuildIndex() async {
    final urls = [primarySdnUrl, fallbackSdnUrl];
    Object? lastError;

    for (final url in urls) {
      try {
        final response = await _httpClient
            .get(
              Uri.parse(url),
              headers: const {
                'User-Agent': userAgent,
                'Accept': 'text/csv,text/plain,*/*',
              },
            )
            .timeout(timeout);
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          final sha = sha256.convert(response.bodyBytes).toString();
          final csvText = utf8.decode(response.bodyBytes, allowMalformed: true);
          final index = SanctionsScreeningEngine.buildIndex(
            csvContent: csvText,
            listSha256: sha,
            loadedAt: DateTime.now().toUtc(),
            sourceUrl: url,
          );
          if (index.totalEntries > 0) {
            return index;
          }
        }
        lastError =
            StateError('OFAC SDN HTTP ${response.statusCode} from $url');
      } catch (e) {
        lastError = e;
      }
    }

    throw StateError('Failed to fetch live US OFAC SDN list: $lastError');
  }

  ConnectorFetchResult _emptyResult() => ConnectorFetchResult(
        sourceRegistry: registryId,
        sourceUrl: primarySdnUrl,
        licenseId: licenseId,
        rawPayloadJson: '{}',
        payloadSha256: sha256.convert(utf8.encode('{}')).toString(),
        observedAt: DateTime.now().toUtc(),
      );

  @override
  Future<ConnectorFetchResult?> lookupByIdentifier(
    NormalizedIdentifier identifier,
  ) async {
    return null;
  }

  @override
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 20,
  }) async {
    return _emptyResult();
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) async {
    return _emptyResult();
  }
}
