/// Pure Dart OpenOwnership Beneficial Ownership Data Standard (BODS) v0.4
/// statement serializer for Earendil transparency graphs.
///
/// Emits a deterministic JSON array of BODS v0.4 statements:
/// - `entity` statements for corporate / trust / unknown entities
/// - `person` statements for natural persons (redacting `privacySuppressed`
///   individuals with `unspecifiedPersonDetails.reason = "subject-exempt-from-disclosure"`)
/// - `relationship` statements for ownership, voting, control, and officer links
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../graph/ownership_graph_engine.dart';

class BodsIdentifierInput {
  const BodsIdentifierInput({
    required this.scheme,
    required this.value,
    required this.country,
  });

  final String scheme;
  final String value;
  final String country;
}

class BodsEntityInput {
  const BodsEntityInput({
    required this.id,
    required this.name,
    required this.kind,
    required this.jurisdiction,
    required this.privacySuppressed,
    this.status,
    this.incorporatedAt,
    this.dissolvedAt,
    this.identifiers = const [],
  });

  final String id;
  final String name;
  final GraphEntityKind kind;
  final String jurisdiction;
  final bool privacySuppressed;
  final String? status;
  final DateTime? incorporatedAt;
  final DateTime? dissolvedAt;
  final List<BodsIdentifierInput> identifiers;
}

class BodsEdgeInput {
  const BodsEdgeInput({
    required this.sourceId,
    required this.targetId,
    required this.type,
    this.sharePctMin,
    this.sharePctMax,
    this.votingPctMin,
    this.votingPctMax,
    this.controlBasis,
    this.validFrom,
    this.validTo,
    this.sourceRegistry,
    this.sourceUrl,
    this.sourceSha256,
    this.observedAt,
  });

  final String sourceId;
  final String targetId;
  final GraphRelationshipType type;
  final double? sharePctMin;
  final double? sharePctMax;
  final double? votingPctMin;
  final double? votingPctMax;
  final String? controlBasis;
  final DateTime? validFrom;
  final DateTime? validTo;
  final String? sourceRegistry;
  final String? sourceUrl;
  final String? sourceSha256;
  final DateTime? observedAt;
}

abstract final class BodsV04Exporter {
  static const String bodsVersion = '0.4';
  static const String publisherName = 'Earendil by Zylvani';
  static const String publisherUrl = 'https://earendil.zylvani.com';

  /// Serializes the transparency subgraph around [focusEntityId] into a
  /// formatted BODS v0.4 JSON array string.
  static String exportJson({
    required String focusEntityId,
    required List<BodsEntityInput> entities,
    required List<BodsEdgeInput> edges,
    required DateTime generatedAt,
    DateTime? asOf,
    String? primarySourceSha256,
    String? primarySourceRegistry,
  }) {
    final statements = buildStatements(
      focusEntityId: focusEntityId,
      entities: entities,
      edges: edges,
      generatedAt: generatedAt,
      asOf: asOf,
      primarySourceSha256: primarySourceSha256,
      primarySourceRegistry: primarySourceRegistry,
    );
    return const JsonEncoder.withIndent('  ').convert(statements);
  }

  /// Builds the ordered list of BODS v0.4 statement maps.
  static List<Map<String, Object?>> buildStatements({
    required String focusEntityId,
    required List<BodsEntityInput> entities,
    required List<BodsEdgeInput> edges,
    required DateTime generatedAt,
    DateTime? asOf,
    String? primarySourceSha256,
    String? primarySourceRegistry,
  }) {
    final pubDate = _fmtDate(generatedAt.toUtc());
    final retrievedAt = generatedAt.toUtc().toIso8601String();
    final statements = <Map<String, Object?>>[];

    final sortedEntities = [...entities]..sort((a, b) => a.id.compareTo(b.id));
    final recordIdByEntityId = <String, String>{};

    for (final entity in sortedEntities) {
      final isPerson = entity.kind == GraphEntityKind.naturalPerson;
      final statementType = isPerson ? 'person' : 'entity';
      final recordId = entity.id;
      recordIdByEntityId[entity.id] = recordId;

      final asOfKey = asOf?.toUtc().toIso8601String() ?? 'current';
      final statementId = _deterministicStatementId(
        '$statementType|$focusEntityId|$recordId|$asOfKey',
      );

      final Map<String, Object?> recordDetails;
      if (isPerson) {
        if (entity.privacySuppressed) {
          recordDetails = {
            'isComponent': false,
            'personType': 'anonymousPerson',
            'unspecifiedPersonDetails': {
              'reason': 'subject-exempt-from-disclosure',
              'description':
                  'Natural person identity redacted pursuant to statutory privacy suppression.',
            },
          };
        } else {
          recordDetails = {
            'isComponent': false,
            'personType': 'knownPerson',
            'names': [
              {
                'type': 'individual',
                'fullName': entity.name,
              },
            ],
            if (entity.jurisdiction.length == 2)
              'nationalities': [
                {'code': entity.jurisdiction},
              ],
          };
        }
      } else {
        recordDetails = {
          'isComponent': false,
          'entityType': {
            'type': switch (entity.kind) {
              GraphEntityKind.corporate => 'registeredEntity',
              GraphEntityKind.trust => 'legalEntity',
              _ => 'unknownEntity',
            },
          },
          'name': entity.name,
          if (entity.jurisdiction.length == 2)
            'jurisdiction': {'code': entity.jurisdiction},
          if (entity.incorporatedAt != null)
            'foundingDate': _fmtDate(entity.incorporatedAt!.toUtc()),
          if (entity.dissolvedAt != null)
            'dissolutionDate': _fmtDate(entity.dissolvedAt!.toUtc()),
          if (entity.identifiers.isNotEmpty)
            'identifiers': entity.identifiers
                .map(
                  (id) => {
                    'id': id.value,
                    'scheme': _bodsSchemeCode(id.scheme, id.country),
                    'schemeName': _bodsSchemeName(id.scheme),
                  },
                )
                .toList(),
        };
      }

      final regLabel = primarySourceRegistry ?? 'multi-registry';
      final shaLabel = primarySourceSha256 ?? 'composite';
      statements.add({
        'statementID': statementId,
        'declarationSubject': focusEntityId,
        'statementDate': _fmtDate((asOf ?? generatedAt).toUtc()),
        'recordId': recordId,
        'recordType': statementType,
        'statementType': statementType,
        'recordStatus': 'new',
        'isComponent': false,
        'recordDetails': recordDetails,
        'publicationDetails': {
          'publicationDate': pubDate,
          'bodsVersion': bodsVersion,
          'publisher': {
            'name': publisherName,
            'url': publisherUrl,
          },
        },
        'source': {
          'type': ['officialRegister'],
          'retrievedAt': retrievedAt,
          'description':
              'Earendil verified provenance ($regLabel) · SHA-256: $shaLabel',
        },
      });
    }

    final sortedEdges = [...edges]..sort((a, b) {
        final c1 = a.sourceId.compareTo(b.sourceId);
        if (c1 != 0) return c1;
        final c2 = a.targetId.compareTo(b.targetId);
        if (c2 != 0) return c2;
        return a.type.name.compareTo(b.type.name);
      });

    for (final edge in sortedEdges) {
      final subjectRecordId = recordIdByEntityId[edge.targetId] ?? edge.targetId;
      final partyRecordId = recordIdByEntityId[edge.sourceId] ?? edge.sourceId;
      final relRecordId = _deterministicStatementId(
        'rel-record|${edge.sourceId}|${edge.targetId}|${edge.type.name}',
      );
      final vfKey = edge.validFrom?.toIso8601String() ?? '';
      final statementId = _deterministicStatementId(
        'relationship|$focusEntityId|${edge.sourceId}|${edge.targetId}|${edge.type.name}|$vfKey',
      );

      final minPct = edge.sharePctMin ?? edge.votingPctMin;
      final maxPct =
          edge.sharePctMax ?? edge.sharePctMin ?? edge.votingPctMax ?? edge.votingPctMin;

      final Map<String, Object?> interest = {
        'type': _bodsInterestType(edge.type),
        'directOrIndirect': 'direct',
        if (edge.controlBasis != null && edge.controlBasis!.trim().isNotEmpty)
          'details': edge.controlBasis,
        if (minPct != null || maxPct != null)
          'share': {
            if (minPct != null && maxPct != null && (minPct - maxPct).abs() < 0.01)
              'exact': maxPct
            else ...{
              'minimum': ?minPct,
              'maximum': ?maxPct,
              'exclusiveMinimum': false,
              'exclusiveMaximum': false,
            },
          },
        if (edge.validFrom != null)
          'startDate': _fmtDate(edge.validFrom!.toUtc()),
        if (edge.validTo != null)
          'endDate': _fmtDate(edge.validTo!.toUtc()),
      };

      final edgeReg = edge.sourceRegistry ?? primarySourceRegistry ?? 'official';
      final edgeSha = edge.sourceSha256 ?? primarySourceSha256 ?? 'verified';
      statements.add({
        'statementID': statementId,
        'declarationSubject': focusEntityId,
        'statementDate': _fmtDate((asOf ?? generatedAt).toUtc()),
        'recordId': relRecordId,
        'recordType': 'relationship',
        'statementType': 'relationship',
        'recordStatus': 'new',
        'isComponent': false,
        'recordDetails': {
          'isComponent': false,
          'subject': subjectRecordId,
          'interestedParty': partyRecordId,
          'interests': [interest],
        },
        'publicationDetails': {
          'publicationDate': pubDate,
          'bodsVersion': bodsVersion,
          'publisher': {
            'name': publisherName,
            'url': publisherUrl,
          },
        },
        'source': {
          'type': ['officialRegister'],
          'retrievedAt':
              (edge.observedAt ?? generatedAt).toUtc().toIso8601String(),
          if (edge.sourceUrl != null && edge.sourceUrl!.isNotEmpty)
            'url': edge.sourceUrl,
          'description': 'Registry: $edgeReg · SHA-256: $edgeSha',
        },
      });
    }

    return statements;
  }

  static String _bodsInterestType(GraphRelationshipType type) => switch (type) {
        GraphRelationshipType.shareholding => 'shareholding',
        GraphRelationshipType.votingRights => 'votingRights',
        GraphRelationshipType.officerDirector => 'appointmentOfBoard',
        GraphRelationshipType.controlRight ||
        GraphRelationshipType.parentConsolidating ||
        GraphRelationshipType.ultimateParent =>
          'otherInfluenceOrControl',
      };

  static String _bodsSchemeCode(String scheme, String country) => switch (scheme) {
        'gleifLei' => 'XI-LEI',
        'nzbn' => 'NZ-NZBN',
        'nzCompanyNumber' => 'NZ-CO',
        'auAbn' => 'AU-ABN',
        'auAcn' => 'AU-ACN',
        'ukCrn' => 'GB-COH',
        'usCik' => 'US-SEC-CIK',
        'usEin' => 'US-IRS-EIN',
        _ => '${country.toUpperCase()}-OTHER',
      };

  static String _bodsSchemeName(String scheme) => switch (scheme) {
        'gleifLei' => 'Global Legal Entity Identifier Foundation (LEI)',
        'nzbn' => 'New Zealand Business Number (NZBN)',
        'nzCompanyNumber' => 'New Zealand Companies Office Register',
        'auAbn' => 'Australian Business Number (ABN)',
        'auAcn' => 'Australian Company Number (ACN)',
        'ukCrn' => 'UK Companies House Register',
        'usCik' => 'US SEC EDGAR Central Index Key (CIK)',
        'usEin' => 'US IRS Employer Identification Number (EIN)',
        _ => 'Official Registry Identifier',
      };

  static String _deterministicStatementId(String seed) {
    final hex = sha256.convert(utf8.encode(seed)).toString();
    return 'earendil-bods-${hex.substring(0, 24)}';
  }

  static String _fmtDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
