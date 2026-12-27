import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import 'registry_connector.dart';

/// Official Australian ASIC Companies Dataset (data.gov.au, CC-BY-4.0) bulk CSV adapter.
class AuAsicConnector implements RegistryConnector {
  const AuAsicConnector({
    this.datasetUrl = 'https://data.gov.au/data/dataset/asic-companies',
  });

  final String datasetUrl;

  @override
  String get registryId => 'au_asic';

  @override
  String get displayName => 'AU ASIC Companies Dataset (data.gov.au)';

  @override
  String get licenseId => 'CC-BY-4.0';

  @override
  bool get isConfigured => true;

  @override
  String get statusLabel => 'Bulk Ready';

  @override
  String get statusNotes =>
      'Zero-key CC-BY-4.0 weekly bulk CSV adapter with real ACN checksum validation.';

  @override
  Set<DomainIdentifierScheme> get supportedSchemes => const {
        DomainIdentifierScheme.auAcn,
      };

  @override
  RegistryRateLimitPolicy get rateLimitPolicy => const RegistryRateLimitPolicy(
        maxRequestsPerWindow: 10,
        window: Duration(hours: 1),
        supportsBulkSnapshot: true,
        supportsStreamingDelta: false,
      );

  /// Parses an ASIC CSV or TSV snapshot payload into normalized entities with provenance.
  ConnectorFetchResult parseCsvSnapshot(
    String csvContent, {
    String? sourceUrl,
    DateTime? observedAt,
    int? maxRows,
  }) {
    final now = (observedAt ?? DateTime.now()).toUtc();
    final lines = const LineSplitter().convert(csvContent);
    if (lines.isEmpty) {
      return ConnectorFetchResult(
        sourceRegistry: registryId,
        sourceUrl: sourceUrl ?? datasetUrl,
        licenseId: licenseId,
        observedAt: now,
        rawPayloadJson: '{"rows":0}',
        payloadSha256: sha256.convert(utf8.encode(csvContent)).toString(),
      );
    }

    final delimiter = lines.first.contains('\t') ? '\t' : ',';
    final headers = _splitRow(lines.first, delimiter)
        .map((h) => h.trim().toLowerCase())
        .toList();

    final nameIdx = _findHeader(headers, ['company name', 'name']);
    final acnIdx = _findHeader(headers, ['acn']);
    final typeIdx = _findHeader(headers, ['type']);
    final classIdx = _findHeader(headers, ['class']);
    final statusIdx = _findHeader(headers, ['status']);
    final regDateIdx = _findHeader(
      headers,
      ['date of registration', 'registration date'],
    );
    final deregDateIdx = _findHeader(
      headers,
      ['date of deregistration', 'deregistration date'],
    );

    final entities = <ConnectorEntityRecord>[];
    for (var i = 1; i < lines.length; i++) {
      if (maxRows != null && entities.length >= maxRows) break;
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final cols = _splitRow(line, delimiter);

      final name = _col(cols, nameIdx);
      final rawAcn = _col(cols, acnIdx);
      if (name.isEmpty || rawAcn.isEmpty) continue;

      final normAcn = IdentifierNormalizer.normalize(
        country: 'AU',
        scheme: DomainIdentifierScheme.auAcn,
        value: rawAcn,
      );
      if (!normAcn.isValid) continue;

      final statusRaw = _col(cols, statusIdx);
      final typeRaw = _col(cols, typeIdx);
      final classRaw = _col(cols, classIdx);
      final legalForm = [typeRaw, classRaw]
          .where((s) => s.isNotEmpty)
          .join(' / ');

      entities.add(
        ConnectorEntityRecord(
          canonicalName: name,
          entityKind: GraphEntityKind.corporate,
          primaryJurisdiction: 'AU',
          status: _normalizeAsicStatus(statusRaw),
          legalForm: legalForm.isEmpty ? null : legalForm,
          incorporatedAt: _parseAsicDate(_col(cols, regDateIdx)),
          dissolvedAt: _parseAsicDate(_col(cols, deregDateIdx)),
          identifiers: [normAcn],
        ),
      );
    }

    final summaryJson = jsonEncode({
      'dataset': 'au_asic_companies',
      'parsedRows': entities.length,
    });
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: sourceUrl ?? datasetUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: summaryJson,
      payloadSha256: sha256.convert(utf8.encode(csvContent)).toString(),
      entities: entities,
    );
  }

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
  }) async {
    final now = DateTime.now().toUtc();
    const body = '{"mode":"bulk_csv_only","entities":[]}';
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: datasetUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: body,
      payloadSha256: sha256.convert(utf8.encode(body)).toString(),
    );
  }

  @override
  Future<ConnectorFetchResult> fetchRelationships(
    NormalizedIdentifier identifier,
  ) async {
    final now = DateTime.now().toUtc();
    const body = '{"relationships":[]}';
    return ConnectorFetchResult(
      sourceRegistry: registryId,
      sourceUrl: datasetUrl,
      licenseId: licenseId,
      observedAt: now,
      rawPayloadJson: body,
      payloadSha256: sha256.convert(utf8.encode(body)).toString(),
    );
  }

  static int _findHeader(List<String> headers, List<String> candidates) {
    for (final c in candidates) {
      final idx = headers.indexOf(c);
      if (idx != -1) return idx;
    }
    return -1;
  }

  static String _col(List<String> cols, int idx) {
    if (idx < 0 || idx >= cols.length) return '';
    return cols[idx].trim();
  }

  static String _normalizeAsicStatus(String raw) {
    final upper = raw.trim().toUpperCase();
    return switch (upper) {
      'REGD' || 'REGISTERED' => 'active',
      'DRGD' || 'DEREGISTERED' => 'deregistered',
      'EXAD' => 'external_administration',
      'SOFF' => 'strike_off_in_progress',
      _ => upper.isEmpty ? 'unknown' : upper.toLowerCase(),
    };
  }

  static DateTime? _parseAsicDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso.toUtc();
    final parts = trimmed.split('/');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime.utc(year, month, day);
      }
    }
    return null;
  }

  static List<String> _splitRow(String line, String delimiter) {
    final result = <String>[];
    final buf = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == delimiter && !inQuotes) {
        result.add(buf.toString());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    result.add(buf.toString());
    return result;
  }
}
