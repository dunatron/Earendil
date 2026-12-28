/// Live zero-key US SEC EDGAR public company connector.
///
/// Uses official SEC EDGAR public JSON endpoints (US Public Domain) with a
/// compliant User-Agent header:
/// - https://www.sec.gov/files/company_tickers.json (in-memory TTL cache)
/// - https://data.sec.gov/submissions/CIK{cik10}.json
/// - Best-effort Form 10-K Exhibit 21 subsidiary discovery via index.json
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import 'registry_connector.dart';

class _SecTickerEntry {
  const _SecTickerEntry({
    required this.cik10,
    required this.ticker,
    required this.title,
  });

  final String cik10;
  final String ticker;
  final String title;
}

class UsSecEdgarConnector implements RegistryConnector {
  UsSecEdgarConnector({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 7),
    this.tickerCacheTtl = const Duration(hours: 6),
  }) : _httpClient = httpClient ?? http.Client();

  static const String userAgent = 'Earendil/1.0 (hello@zylvani.com)';
  static const String tickersUrl = 'https://www.sec.gov/files/company_tickers.json';
  static const String submissionsBase = 'https://data.sec.gov/submissions';
  static const String archivesBase = 'https://www.sec.gov/Archives/edgar/data';

  final http.Client _httpClient;
  final Duration timeout;
  final Duration tickerCacheTtl;

  List<_SecTickerEntry>? _tickerCache;
  DateTime? _tickerCacheAt;

  static const Map<String, String> _headers = {
    'User-Agent': userAgent,
    'Accept': 'application/json',
  };

  @override
  String get registryId => 'us_sec_edgar';

  @override
  String get displayName => 'US SEC EDGAR';

  @override
  String get licenseId => 'US-PUBLIC-DOMAIN';

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Live';

  @override
  String get statusNotes =>
      'Live zero-key US SEC EDGAR public company filings, CIK/EIN, and Exhibit 21 subsidiary discovery (US Public Domain).';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => {
        DomainIdentifierScheme.usCik,
        DomainIdentifierScheme.usEin,
      };

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 8,
        window: Duration(seconds: 1),
        supportsBulkSnapshot: true,
      );

  @override
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 15,
  }) async {
    final trimmed = query.trim();
    final now = DateTime.now().toUtc();
    if (trimmed.isEmpty) return _emptyResult(tickersUrl, now);
    if (country != null &&
        country.trim().isNotEmpty &&
        country.trim().toUpperCase() != 'US') {
      return _emptyResult(tickersUrl, now);
    }

    final entries = await _loadTickerEntries();
    if (entries.isEmpty) return _emptyResult(tickersUrl, now);

    final qUpper = trimmed.toUpperCase();
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    final paddedCik =
        digitsOnly.isNotEmpty && digitsOnly.length <= 10
            ? digitsOnly.padLeft(10, '0')
            : null;

    final exactTicker = <_SecTickerEntry>[];
    final exactCik = <_SecTickerEntry>[];
    final titleMatches = <_SecTickerEntry>[];

    for (final e in entries) {
      if (paddedCik != null && e.cik10 == paddedCik) {
        exactCik.add(e);
      } else if (e.ticker == qUpper) {
        exactTicker.add(e);
      } else if (e.title.toUpperCase().contains(qUpper) ||
          (qUpper.length >= 2 && e.ticker.startsWith(qUpper))) {
        titleMatches.add(e);
      }
    }

    final candidates = <_SecTickerEntry>[
      ...exactCik,
      ...exactTicker,
      ...titleMatches,
    ];
    if (candidates.isEmpty) return _emptyResult(tickersUrl, now);

    // Hydrate up to 3 top matches to stay polite with SEC EDGAR rate limits.
    final hydrateLimit = limit.clamp(1, 3);
    final selected = candidates.take(hydrateLimit).toList();
    final entities = <ConnectorEntityRecord>[];
    final rawPayloads = <Map<String, Object?>>[];
    String? firstUrl;

    for (final cand in selected) {
      final url = '$submissionsBase/CIK${cand.cik10}.json';
      firstUrl ??= url;
      final res = await _get(Uri.parse(url));
      if (res == null || res.statusCode != 200) {
        // Fall back to ticker entry if submission endpoint times out.
        final cikNorm = IdentifierNormalizer.normalize(
          country: 'US',
          scheme: DomainIdentifierScheme.usCik,
          value: cand.cik10,
        );
        if (cikNorm.isValid) {
          entities.add(
            ConnectorEntityRecord(
              canonicalName: cand.title,
              entityKind: GraphEntityKind.corporate,
              primaryJurisdiction: 'US',
              status: 'ACTIVE',
              legalForm: 'US Public Company (${cand.ticker})',
              identifiers: [cikNorm],
            ),
          );
        }
        continue;
      }
      final parsed = parseSubmissionJson(res.body);
      if (parsed != null) {
        entities.add(parsed.entity);
        rawPayloads.add({
          'cik': cand.cik10,
          'ticker': cand.ticker,
          'name': parsed.entity.canonicalName,
          'latest10KAccession': parsed.latest10KAccession,
          'latest10KDate': parsed.latest10KFilingDate?.toIso8601String(),
        });
      }
    }

    final rawJson = jsonEncode({'source': 'us_sec_edgar', 'results': rawPayloads});
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: firstUrl ?? tickersUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: rawJson,
      payloadSha256: _sha256(rawJson),
      entities: entities,
    );
  }

  @override
  Future<ConnectorFetchResult> lookupByIdentifier(
    NormalizedIdentifier identifier, {
    bool includeRelationships = true,
  }) async {
    final now = DateTime.now().toUtc();
    if (identifier.scheme != DomainIdentifierScheme.usCik || !identifier.isValid) {
      return _emptyResult(submissionsBase, now);
    }
    final cik10 = identifier.normalizedValue;
    final url = '$submissionsBase/CIK$cik10.json';
    final res = await _get(Uri.parse(url));
    if (res == null || res.statusCode != 200) {
      return _emptyResult(url, now);
    }

    final parsed = parseSubmissionJson(res.body);
    if (parsed == null) return _emptyResult(url, now);

    final entities = <ConnectorEntityRecord>[parsed.entity];
    final relationships = <ConnectorRelationshipRecord>[];
    String? ex21DocUrl;

    if (includeRelationships && parsed.latest10KAccession != null) {
      final ex21 = await _discoverExhibit21Subsidiaries(
        cik10: cik10,
        parentRecord: parsed.entity,
        accessionNumber: parsed.latest10KAccession!,
        filingDate: parsed.latest10KFilingDate,
      );
      if (ex21 != null) {
        ex21DocUrl = ex21.documentUrl;
        entities.addAll(ex21.subsidiaries);
        relationships.addAll(ex21.relationships);
      }
    }

    final summaryPayload = jsonEncode({
      'cik': cik10,
      'name': parsed.entity.canonicalName,
      'latest10KAccession': parsed.latest10KAccession,
      'latest10KFilingDate': parsed.latest10KFilingDate?.toIso8601String(),
      'exhibit21Url': ex21DocUrl,
      'subsidiariesFound': relationships.length,
    });

    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: ex21DocUrl ?? url,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: summaryPayload,
      payloadSha256: _sha256(res.body),
      entities: entities,
      relationships: relationships,
    );
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) =>
      lookupByIdentifier(identifier, includeRelationships: true);

  /// Parses a SEC EDGAR `submissions/CIK{cik10}.json` payload into a canonical
  /// [ConnectorEntityRecord] plus latest Form 10-K metadata.
  static ({
    ConnectorEntityRecord entity,
    String? latest10KAccession,
    DateTime? latest10KFilingDate,
  })? parseSubmissionJson(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;

    final rawCik = (decoded['cik'] ?? '').toString().trim();
    final name = (decoded['name'] ?? '').toString().trim();
    if (rawCik.isEmpty || name.isEmpty) return null;

    final cikId = IdentifierNormalizer.normalize(
      country: 'US',
      scheme: DomainIdentifierScheme.usCik,
      value: rawCik,
    );
    if (!cikId.isValid) return null;

    final identifiers = <NormalizedIdentifier>[cikId];
    final rawEin = (decoded['ein'] ?? '').toString().trim();
    if (rawEin.isNotEmpty) {
      final einId = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usEin,
        value: rawEin,
      );
      if (einId.isValid) identifiers.add(einId);
    }

    final rawLei = (decoded['lei'] ?? '').toString().trim();
    if (rawLei.isNotEmpty) {
      final leiId = IdentifierNormalizer.normalize(
        country: 'GLOBAL',
        scheme: DomainIdentifierScheme.gleifLei,
        value: rawLei,
      );
      if (leiId.isValid) identifiers.add(leiId);
    }

    final tickers = (decoded['tickers'] is List)
        ? (decoded['tickers'] as List).map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList()
        : const <String>[];
    final stateInc = (decoded['stateOfIncorporation'] ?? '').toString().trim();
    final sicDesc = (decoded['sicDescription'] ?? '').toString().trim();
    final parts = <String>[
      if (tickers.isNotEmpty) tickers.first,
      if (stateInc.isNotEmpty) stateInc,
      if (sicDesc.isNotEmpty) sicDesc,
    ];
    final legalForm = parts.isEmpty
        ? 'US SEC Public Company'
        : 'US Public Company (${parts.join(' · ')})';

    String? latest10KAccession;
    DateTime? latest10KFilingDate;
    final filings = decoded['filings'];
    if (filings is Map<String, dynamic>) {
      final recent = filings['recent'];
      if (recent is Map<String, dynamic>) {
        final forms = recent['form'];
        final accessions = recent['accessionNumber'];
        final dates = recent['filingDate'];
        if (forms is List && accessions is List) {
          for (var i = 0; i < forms.length && i < accessions.length; i++) {
            final form = forms[i].toString().trim().toUpperCase();
            if (form == '10-K' || form == '10-K/A') {
              latest10KAccession = accessions[i].toString().trim();
              if (dates is List && i < dates.length) {
                latest10KFilingDate = DateTime.tryParse(dates[i].toString())?.toUtc();
              }
              break;
            }
          }
        }
      }
    }

    return (
      entity: ConnectorEntityRecord(
        canonicalName: name,
        entityKind: GraphEntityKind.corporate,
        primaryJurisdiction: 'US',
        status: 'ACTIVE',
        legalForm: legalForm,
        identifiers: identifiers,
      ),
      latest10KAccession: latest10KAccession,
      latest10KFilingDate: latest10KFilingDate,
    );
  }

  /// Parses subsidiary rows out of a Form 10-K Exhibit 21 HTML document.
  static List<({String name, String jurisdiction})> parseExhibit21Html(String html) {
    final rows = <({String name, String jurisdiction})>[];
    final seen = <String>{};
    final trRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', caseSensitive: false, dotAll: true);
    final tdRegex = RegExp(r'<t[dh][^>]*>(.*?)</t[dh]>', caseSensitive: false, dotAll: true);
    final tagRegex = RegExp(r'<[^>]+>');

    for (final trMatch in trRegex.allMatches(html)) {
      final cells = <String>[];
      for (final tdMatch in tdRegex.allMatches(trMatch.group(1) ?? '')) {
        final text = _decodeHtmlEntities((tdMatch.group(1) ?? '').replaceAll(tagRegex, ' '))
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (text.isNotEmpty) cells.add(text);
      }
      if (cells.length < 2) continue;
      final rawName = cells[0].replaceAll(RegExp(r'[\*\u2020]+$'), '').trim();
      final rawJur = cells[1].trim();
      final lowerName = rawName.toLowerCase();
      if (rawName.length < 3 || rawName.length > 140) continue;
      if (lowerName.contains('subsidiar') ||
          lowerName == 'name' ||
          lowerName.startsWith('name of') ||
          lowerName.startsWith('entity') ||
          lowerName.startsWith('exhibit')) {
        continue;
      }
      final key = rawName.toUpperCase();
      if (!seen.add(key)) continue;
      rows.add((name: rawName, jurisdiction: _mapJurisdictionCode(rawJur)));
      if (rows.length >= 12) break;
    }
    return rows;
  }

  Future<({
    String documentUrl,
    List<ConnectorEntityRecord> subsidiaries,
    List<ConnectorRelationshipRecord> relationships,
  })?> _discoverExhibit21Subsidiaries({
    required String cik10,
    required ConnectorEntityRecord parentRecord,
    required String accessionNumber,
    DateTime? filingDate,
  }) async {
    final cikInt = int.tryParse(cik10);
    if (cikInt == null) return null;
    final accNoDash = accessionNumber.replaceAll('-', '');
    final indexUrl = '$archivesBase/$cikInt/$accNoDash/index.json';
    final idxRes = await _get(Uri.parse(indexUrl));
    if (idxRes == null || idxRes.statusCode != 200) return null;

    final Object? decoded;
    try {
      decoded = jsonDecode(idxRes.body);
    } catch (_) {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;
    final dir = decoded['directory'];
    if (dir is! Map<String, dynamic>) return null;
    final items = dir['item'];
    if (items is! List) return null;

    final ex21Pattern = RegExp(r'(?:ex|exhibit)[-_.]?21', caseSensitive: false);
    String? docName;
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      final name = (item['name'] ?? '').toString().trim();
      final lower = name.toLowerCase();
      if (ex21Pattern.hasMatch(name) &&
          (lower.endsWith('.htm') || lower.endsWith('.html') || lower.endsWith('.txt'))) {
        docName = name;
        break;
      }
    }
    if (docName == null) return null;

    final docUrl = '$archivesBase/$cikInt/$accNoDash/$docName';
    final docRes = await _get(Uri.parse(docUrl));
    if (docRes == null || docRes.statusCode != 200) return null;

    final parsedSubs = parseExhibit21Html(docRes.body);
    if (parsedSubs.isEmpty) return null;

    final parentCik = parentRecord.identifiers.first;
    final subsidiaries = <ConnectorEntityRecord>[];
    final relationships = <ConnectorRelationshipRecord>[];

    for (final sub in parsedSubs) {
      final slug = sub.name
          .toUpperCase()
          .replaceAll(RegExp(r'[^A-Z0-9]'), '');
      final shortHash = _sha256('$cik10:$slug').substring(0, 12).toUpperCase();
      final subId = IdentifierNormalizer.normalize(
        country: sub.jurisdiction,
        scheme: DomainIdentifierScheme.other,
        value: 'SECEX21$shortHash',
      );
      subsidiaries.add(
        ConnectorEntityRecord(
          canonicalName: sub.name,
          entityKind: GraphEntityKind.corporate,
          primaryJurisdiction: sub.jurisdiction,
          status: 'ACTIVE',
          legalForm: 'SEC Form 10-K Exhibit 21 Subsidiary',
          identifiers: [subId],
        ),
      );
      relationships.add(
        ConnectorRelationshipRecord(
          sourceEntityName: parentRecord.canonicalName,
          sourceEntityKind: GraphEntityKind.corporate,
          sourceIdentifier: parentCik,
          targetIdentifier: subId,
          relationshipType: GraphRelationshipType.parentConsolidating,
          sharePctMin: 50.01,
          sharePctMax: 100.0,
          controlBasis: 'SEC Form 10-K Exhibit 21 Subsidiary',
          validFrom: filingDate,
        ),
      );
    }

    return (
      documentUrl: docUrl,
      subsidiaries: subsidiaries,
      relationships: relationships,
    );
  }

  Future<List<_SecTickerEntry>> _loadTickerEntries() async {
    final now = DateTime.now().toUtc();
    if (_tickerCache != null &&
        _tickerCacheAt != null &&
        now.difference(_tickerCacheAt!) < tickerCacheTtl) {
      return _tickerCache!;
    }
    final res = await _get(Uri.parse(tickersUrl));
    if (res == null || res.statusCode != 200) {
      return _tickerCache ?? const [];
    }
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) return _tickerCache ?? const [];
      final entries = <_SecTickerEntry>[];
      for (final value in decoded.values) {
        if (value is! Map<String, dynamic>) continue;
        final cikRaw = (value['cik_str'] ?? '').toString().trim();
        final ticker = (value['ticker'] ?? '').toString().trim().toUpperCase();
        final title = (value['title'] ?? '').toString().trim();
        if (cikRaw.isEmpty || title.isEmpty) continue;
        entries.add(
          _SecTickerEntry(
            cik10: cikRaw.padLeft(10, '0'),
            ticker: ticker,
            title: title,
          ),
        );
      }
      _tickerCache = entries;
      _tickerCacheAt = now;
      return entries;
    } catch (_) {
      return _tickerCache ?? const [];
    }
  }

  Future<http.Response?> _get(Uri uri) async {
    try {
      return await _httpClient.get(uri, headers: _headers).timeout(timeout);
    } catch (_) {
      return null;
    }
  }

  ConnectorFetchResult _emptyResult(String url, DateTime observedAt) {
    const emptyJson = '{"results":[]}';
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: url,
      licenseId: licenseId,
      observedAt: observedAt,
      rawPayloadJson: emptyJson,
      payloadSha256: _sha256(emptyJson),
    );
  }

  static String _decodeHtmlEntities(String input) => input
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&#160;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'");

  static String _mapJurisdictionCode(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('ireland')) return 'IE';
    if (lower.contains('united kingdom') || lower.contains('england') || lower.contains('scotland')) return 'GB';
    if (lower.contains('australia')) return 'AU';
    if (lower.contains('new zealand')) return 'NZ';
    if (lower.contains('singapore')) return 'SG';
    if (lower.contains('japan')) return 'JP';
    if (lower.contains('germany')) return 'DE';
    if (lower.contains('netherlands')) return 'NL';
    if (lower.contains('luxembourg')) return 'LU';
    if (lower.contains('canada')) return 'CA';
    if (lower.contains('china') || lower.contains('hong kong')) return 'CN';
    if (lower.contains('cayman')) return 'KY';
    if (lower.contains('delaware') ||
        lower.contains('california') ||
        lower.contains('nevada') ||
        lower.contains('washington') ||
        lower.contains('texas') ||
        lower.contains('new york') ||
        lower.contains('united states') ||
        lower.contains('u.s.')) {
      return 'US';
    }
    return 'US';
  }

  static String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();
}
