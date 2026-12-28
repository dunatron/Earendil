import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import 'registry_connector.dart';

/// Live GLEIF LEI Level 1 & Level 2 (direct/ultimate parent & direct children) connector.
///
/// Free, zero-key, CC0-1.0 open global corporate registry API:
/// https://api.gleif.org/api/v1/
class GleifConnector implements RegistryConnector {
  GleifConnector({
    http.Client? httpClient,
    this.baseUrl = 'https://api.gleif.org/api/v1',
    this.timeout = const Duration(seconds: 12),
  }) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final String baseUrl;
  final Duration timeout;

  static const _headers = <String, String>{
    'Accept': 'application/vnd.api+json',
    'User-Agent': 'Earendil-Transparency/0.1 (+https://earendil.zylvani.com)',
  };

  @override
  String get registryId => 'gleif';

  @override
  String get displayName => 'GLEIF Global LEI Index (L1 + L2)';

  @override
  String get licenseId => 'CC0-1.0';

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Live';

  @override
  String get statusNotes =>
      'Zero-key CC0-1.0 global legal entity & Level 2 parent-child consolidating graph.';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {
        DomainIdentifierScheme.gleifLei,
        DomainIdentifierScheme.nzbn,
        DomainIdentifierScheme.nzCompanyNumber,
        DomainIdentifierScheme.auAcn,
        DomainIdentifierScheme.auAbn,
        DomainIdentifierScheme.ukCrn,
        DomainIdentifierScheme.other,
      };

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 60,
        window: Duration(minutes: 1),
        supportsBulkSnapshot: true,
        supportsStreamingDelta: false,
      );

  @override
  Future<ConnectorFetchResult?> lookupByIdentifier(
    NormalizedIdentifier identifier,
  ) async {
    final now = DateTime.now().toUtc();
    if (identifier.scheme == DomainIdentifierScheme.gleifLei &&
        identifier.isValid) {
      final url = '$baseUrl/lei-records/${identifier.normalizedValue}';
      final response = await _get(Uri.parse(url));
      if (response == null || response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'];
      if (data is! Map<String, dynamic>) return null;
      final entity = parseLeiRecord(data);
      return ConnectorFetchResult(
        sourceRegistry: registryId,
        sourceUrl: url,
        licenseId: licenseId,
        observedAt: now,
        rawPayloadJson: response.body,
        payloadSha256: _sha256(response.body),
        entities: entity == null ? const [] : [entity],
      );
    }

    // Lookup by local registration number via GLEIF registeredAs filter.
    final uri = Uri.parse('$baseUrl/lei-records').replace(
      queryParameters: <String, String>{
        'filter[entity.registeredAs]': identifier.normalizedValue,
        'page[size]': '10',
      },
    );
    final response = await _get(uri);
    if (response == null || response.statusCode != 200) return null;
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final entities = _parseRecordList(decoded['data']);
    if (entities.isEmpty) return null;
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: uri.toString(),
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: response.body,
      payloadSha256: _sha256(response.body),
      entities: entities,
    );
  }

  @override
  Future<ConnectorFetchResult> searchByName({
    required String query,
    String? country,
    bool includeNaturalPersons = true,
    int limit = 20,
  }) async {
    final trimmed = query.trim();
    final now = DateTime.now().toUtc();
    if (trimmed.isEmpty) {
      return _emptyResult('$baseUrl/lei-records', now);
    }

    // If the query itself is a valid 20-char LEI, do a direct LEI lookup first.
    final asLei = IdentifierNormalizer.normalize(
      country: 'GLOBAL',
      scheme: DomainIdentifierScheme.gleifLei,
      value: trimmed,
    );
    if (asLei.isValid) {
      final direct = await lookupByIdentifier(asLei);
      if (direct != null && direct.entities.isNotEmpty) {
        return direct;
      }
    }

    final cappedLimit = limit.clamp(1, 25);
    final params = <String, String>{
      'filter[fulltext]': trimmed,
      'page[size]': '$cappedLimit',
    };
    if (country != null && country.trim().length == 2) {
      params['filter[entity.legalAddress.country]'] =
          country.trim().toUpperCase();
    }

    final uri = Uri.parse('$baseUrl/lei-records').replace(
      queryParameters: params,
    );
    final response = await _get(uri);
    if (response == null || response.statusCode != 200) {
      return _emptyResult(uri.toString(), now);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final entities = _parseRecordList(decoded['data']);
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: uri.toString(),
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: response.body,
      payloadSha256: _sha256(response.body),
      entities: entities,
    );
  }

  /// Queries GLEIF specifically by `filter[entity.legalName]` for high-precision
  /// cross-registry entity reconciliation (avoids `filter[fulltext]` suffix noise).
  Future<ConnectorFetchResult> searchByLegalName({
    required String legalName,
    String? country,
    int limit = 8,
  }) async {
    final trimmed = legalName.trim();
    final now = DateTime.now().toUtc();
    if (trimmed.isEmpty) {
      return _emptyResult('$baseUrl/lei-records', now);
    }

    final cappedLimit = limit.clamp(1, 25);
    final params = <String, String>{
      'filter[entity.legalName]': trimmed,
      'page[size]': '$cappedLimit',
    };
    if (country != null && country.trim().length == 2) {
      params['filter[entity.legalAddress.country]'] =
          country.trim().toUpperCase();
    }

    final uri = Uri.parse('$baseUrl/lei-records').replace(
      queryParameters: params,
    );
    final response = await _get(uri);
    if (response == null || response.statusCode != 200) {
      return _emptyResult(uri.toString(), now);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final entities = _parseRecordList(decoded['data']);
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: uri.toString(),
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: response.body,
      payloadSha256: _sha256(response.body),
      entities: entities,
    );
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) async {
    final now = DateTime.now().toUtc();
    if (identifier.scheme != DomainIdentifierScheme.gleifLei ||
        !identifier.isValid) {
      return _emptyResult('$baseUrl/lei-records', now);
    }

    final lei = identifier.normalizedValue;
    final dpUri = Uri.parse('$baseUrl/lei-records/$lei/direct-parent');
    final upUri = Uri.parse('$baseUrl/lei-records/$lei/ultimate-parent');
    final dcUri = Uri.parse(
      '$baseUrl/lei-records/$lei/direct-children',
    ).replace(queryParameters: const {'page[size]': '25'});

    final responses = await Future.wait([
      _get(dpUri),
      _get(upUri),
      _get(dcUri),
    ]);

    final dpResp = responses[0];
    final upResp = responses[1];
    final dcResp = responses[2];

    final discoveredEntities = <String, ConnectorEntityRecord>{};
    final relationships = <ConnectorRelationshipRecord>[];
    final rawBundle = <String, dynamic>{'lei': lei};

    // Direct parent -> target (this LEI)
    if (dpResp != null && dpResp.statusCode == 200) {
      final decoded = jsonDecode(dpResp.body) as Map<String, dynamic>;
      rawBundle['directParent'] = decoded;
      final data = decoded['data'];
      if (data is Map<String, dynamic>) {
        final parent = parseLeiRecord(data);
        if (parent != null) {
          final parentLei = _primaryLei(parent);
          if (parentLei != null) {
            discoveredEntities[parentLei.normalizedValue] = parent;
            if (parentLei.normalizedValue != lei) {
              relationships.add(
                ConnectorRelationshipRecord(
                  sourceEntityName: parent.canonicalName,
                  sourceEntityKind: GraphEntityKind.corporate,
                  sourceIdentifier: parentLei,
                  targetIdentifier: identifier,
                  relationshipType: GraphRelationshipType.parentConsolidating,
                  sharePctMin: 50.01,
                  sharePctMax: 100.0,
                  controlBasis:
                      'GLEIF Level 2 Direct Accounting Consolidating Parent',
                ),
              );
            }
          }
        }
      }
    }

    // Ultimate parent -> target (this LEI)
    if (upResp != null && upResp.statusCode == 200) {
      final decoded = jsonDecode(upResp.body) as Map<String, dynamic>;
      rawBundle['ultimateParent'] = decoded;
      final data = decoded['data'];
      if (data is Map<String, dynamic>) {
        final ultimate = parseLeiRecord(data);
        if (ultimate != null) {
          final ultimateLei = _primaryLei(ultimate);
          if (ultimateLei != null) {
            discoveredEntities[ultimateLei.normalizedValue] = ultimate;
            if (ultimateLei.normalizedValue != lei) {
              final alreadyDirect = relationships.any(
                (r) =>
                    r.sourceIdentifier?.normalizedValue ==
                        ultimateLei.normalizedValue &&
                    r.targetIdentifier.normalizedValue == lei,
              );
              if (!alreadyDirect) {
                relationships.add(
                  ConnectorRelationshipRecord(
                    sourceEntityName: ultimate.canonicalName,
                    sourceEntityKind: GraphEntityKind.corporate,
                    sourceIdentifier: ultimateLei,
                    targetIdentifier: identifier,
                    relationshipType: GraphRelationshipType.ultimateParent,
                    sharePctMin: 50.01,
                    sharePctMax: 100.0,
                    controlBasis:
                        'GLEIF Level 2 Ultimate Accounting Consolidating Parent',
                  ),
                );
              }
            }
          }
        }
      }
    }

    // Direct children: this LEI -> each child LEI
    if (dcResp != null && dcResp.statusCode == 200) {
      final decoded = jsonDecode(dcResp.body) as Map<String, dynamic>;
      rawBundle['directChildren'] = decoded;
      final children = _parseRecordList(decoded['data']);
      for (final child in children) {
        final childLei = _primaryLei(child);
        if (childLei == null || childLei.normalizedValue == lei) continue;
        discoveredEntities[childLei.normalizedValue] = child;
        relationships.add(
          ConnectorRelationshipRecord(
            sourceEntityName: lei,
            sourceEntityKind: GraphEntityKind.corporate,
            sourceIdentifier: identifier,
            targetIdentifier: childLei,
            relationshipType: GraphRelationshipType.parentConsolidating,
            sharePctMin: 50.01,
            sharePctMax: 100.0,
            controlBasis:
                'GLEIF Level 2 Direct Accounting Consolidating Parent',
          ),
        );
      }
    }

    final bundleJson = jsonEncode(rawBundle);
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: '$baseUrl/lei-records/$lei?relationships=l2',
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: bundleJson,
      payloadSha256: _sha256(bundleJson),
      entities: discoveredEntities.values.toList(),
      relationships: relationships,
    );
  }

  /// Parses a single JSON:API lei-records data object into a [ConnectorEntityRecord].
  static ConnectorEntityRecord? parseLeiRecord(Map<String, dynamic> record) {
    final leiRaw = (record['id'] ?? '').toString().trim();
    final attributes = record['attributes'];
    if (attributes is! Map<String, dynamic>) return null;
    final entity = attributes['entity'];
    if (entity is! Map<String, dynamic>) return null;

    final legalNameObj = entity['legalName'];
    final legalName = legalNameObj is Map<String, dynamic>
        ? (legalNameObj['name'] ?? '').toString().trim()
        : '';
    if (legalName.isEmpty) return null;

    final jurisdiction = _extractCountry(entity);
    final status = (entity['status'] ?? 'ACTIVE').toString().trim();
    final legalFormObj = entity['legalForm'];
    final legalForm = legalFormObj is Map<String, dynamic>
        ? (legalFormObj['other'] ?? legalFormObj['id'])?.toString()
        : null;
    final creationDate = _parseDate(entity['creationDate']);

    final identifiers = <NormalizedIdentifier>[];
    if (leiRaw.isNotEmpty) {
      final normLei = IdentifierNormalizer.normalize(
        country: 'GLOBAL',
        scheme: DomainIdentifierScheme.gleifLei,
        value: leiRaw,
      );
      if (normLei.isValid) {
        identifiers.add(normLei);
      }
    }

    final regAs = (entity['registeredAs'] ?? '').toString().trim();
    final regAtObj = entity['registeredAt'];
    final regAuthorityId = regAtObj is Map<String, dynamic>
        ? (regAtObj['id'] ?? '').toString().trim()
        : '';
    if (regAs.isNotEmpty) {
      final localId = _normalizeLocalRegistration(
        jurisdiction: jurisdiction,
        registrationAuthorityId: regAuthorityId,
        registeredAs: regAs,
      );
      if (localId != null) {
        identifiers.add(localId);
      }
    }

    if (identifiers.isEmpty) return null;

    return ConnectorEntityRecord(
      canonicalName: legalName,
      entityKind: GraphEntityKind.corporate,
      primaryJurisdiction: jurisdiction,
      status: status.toLowerCase(),
      legalForm: legalForm,
      incorporatedAt: creationDate,
      identifiers: identifiers,
    );
  }

  static NormalizedIdentifier? _normalizeLocalRegistration({
    required String jurisdiction,
    required String registrationAuthorityId,
    required String registeredAs,
  }) {
    final digitsOnly = registeredAs.replaceAll(RegExp(r'[^0-9]'), '');

    if (jurisdiction == 'NZ') {
      if (digitsOnly.length == 13 && digitsOnly.startsWith('9429')) {
        final n = IdentifierNormalizer.normalize(
          country: 'NZ',
          scheme: DomainIdentifierScheme.nzbn,
          value: registeredAs,
        );
        if (n.isValid) return n;
      }
      if (digitsOnly.isNotEmpty && digitsOnly.length <= 8) {
        final n = IdentifierNormalizer.normalize(
          country: 'NZ',
          scheme: DomainIdentifierScheme.nzCompanyNumber,
          value: registeredAs,
        );
        if (n.isValid) return n;
      }
    } else if (jurisdiction == 'AU') {
      if (digitsOnly.length == 9) {
        final n = IdentifierNormalizer.normalize(
          country: 'AU',
          scheme: DomainIdentifierScheme.auAcn,
          value: registeredAs,
        );
        if (n.isValid) return n;
      } else if (digitsOnly.length == 11) {
        final n = IdentifierNormalizer.normalize(
          country: 'AU',
          scheme: DomainIdentifierScheme.auAbn,
          value: registeredAs,
        );
        if (n.isValid) return n;
      }
    } else if (jurisdiction == 'GB' || jurisdiction == 'UK') {
      final n = IdentifierNormalizer.normalize(
        country: 'GB',
        scheme: DomainIdentifierScheme.ukCrn,
        value: registeredAs,
      );
      if (n.isValid) return n;
    }

    final fallbackVal = registrationAuthorityId.isNotEmpty
        ? '$registrationAuthorityId:$registeredAs'
        : registeredAs;
    final other = IdentifierNormalizer.normalize(
      country: jurisdiction,
      scheme: DomainIdentifierScheme.other,
      value: fallbackVal,
    );
    return other.isValid ? other : null;
  }

  static String _extractCountry(Map<String, dynamic> entity) {
    final jur = (entity['jurisdiction'] ?? '').toString().trim().toUpperCase();
    if (jur.length >= 2) {
      return jur.substring(0, 2);
    }
    final legalAddr = entity['legalAddress'];
    if (legalAddr is Map<String, dynamic>) {
      final c = (legalAddr['country'] ?? '').toString().trim().toUpperCase();
      if (c.length == 2) return c;
    }
    return 'GLOBAL';
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    final str = value.toString().trim();
    if (str.isEmpty) return null;
    return DateTime.tryParse(str)?.toUtc();
  }

  static List<ConnectorEntityRecord> _parseRecordList(Object? data) {
    if (data is! List) return const [];
    final out = <ConnectorEntityRecord>[];
    for (final item in data) {
      if (item is Map<String, dynamic>) {
        final parsed = parseLeiRecord(item);
        if (parsed != null) out.add(parsed);
      }
    }
    return out;
  }

  static NormalizedIdentifier? _primaryLei(ConnectorEntityRecord record) {
    for (final id in record.identifiers) {
      if (id.scheme == DomainIdentifierScheme.gleifLei) return id;
    }
    return null;
  }

  Future<http.Response?> _get(Uri uri) async {
    try {
      return await _httpClient.get(uri, headers: _headers).timeout(timeout);
    } catch (_) {
      return null;
    }
  }

  ConnectorFetchResult _emptyResult(String url, DateTime observedAt) {
    const emptyJson = '{"data":[]}';
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: url,
      licenseId: licenseId,
      observedAt: observedAt,
      rawPayloadJson: emptyJson,
      payloadSha256: _sha256(emptyJson),
    );
  }

  static String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();
}
