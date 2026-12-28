import 'dart:convert';

import 'package:earendil_server/src/domain/export/bods_v04_exporter.dart';
import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:test/test.dart';

void main() {
  group('BodsV04Exporter', () {
    test('exports valid BODS v0.4 statements and redacts privacy-suppressed persons', () {
      final jsonStr = BodsV04Exporter.exportJson(
        focusEntityId: 'ent-company-1',
        generatedAt: DateTime.utc(2026, 12, 28, 12, 0),
        primarySourceRegistry: 'uk_companies_house_mock',
        primarySourceSha256: 'abc123def456',
        entities: [
          const BodsEntityInput(
            id: 'ent-company-1',
            name: 'Southern Cross Holdings plc',
            kind: GraphEntityKind.corporate,
            jurisdiction: 'GB',
            privacySuppressed: false,
            identifiers: [
              BodsIdentifierInput(scheme: 'ukCrn', value: '12345678', country: 'GB'),
            ],
          ),
          const BodsEntityInput(
            id: 'ent-person-open',
            name: 'Claire Bennett',
            kind: GraphEntityKind.naturalPerson,
            jurisdiction: 'NZ',
            privacySuppressed: false,
          ),
          const BodsEntityInput(
            id: 'ent-person-suppressed',
            name: 'Secret Protected Person',
            kind: GraphEntityKind.naturalPerson,
            jurisdiction: 'GB',
            privacySuppressed: true,
          ),
        ],
        edges: [
          BodsEdgeInput(
            sourceId: 'ent-person-open',
            targetId: 'ent-company-1',
            type: GraphRelationshipType.shareholding,
            sharePctMin: 40,
            sharePctMax: 40,
            validFrom: DateTime.utc(2024, 1, 1),
            sourceRegistry: 'nz_mbie_mock',
            sourceSha256: 'sha-edge-1',
          ),
          const BodsEdgeInput(
            sourceId: 'ent-person-suppressed',
            targetId: 'ent-company-1',
            type: GraphRelationshipType.controlRight,
            sharePctMin: 25,
            sharePctMax: 50,
          ),
        ],
      );

      // Must never leak suppressed person's real name anywhere in exported JSON.
      expect(jsonStr.contains('Secret Protected Person'), isFalse);

      final statements = (jsonDecode(jsonStr) as List).cast<Map<String, dynamic>>();
      expect(statements.length, equals(5)); // 1 entity + 2 persons + 2 relationships

      for (final s in statements) {
        expect(s['statementID'], startsWith('earendil-bods-'));
        expect(s['declarationSubject'], equals('ent-company-1'));
        expect(s['recordStatus'], equals('new'));
        expect(s['isComponent'], isFalse);
        expect(s['publicationDetails']['bodsVersion'], equals('0.4'));
        expect(s['publicationDetails']['publisher']['name'], equals('Earendil by Zylvani'));
        expect(s['source']['description'], contains('SHA-256:'));
      }

      final suppressedStmt = statements.firstWhere((s) => s['recordId'] == 'ent-person-suppressed');
      expect(suppressedStmt['statementType'], equals('person'));
      expect(suppressedStmt['recordDetails']['personType'], equals('anonymousPerson'));
      expect(
        suppressedStmt['recordDetails']['unspecifiedPersonDetails']['reason'],
        equals('subject-exempt-from-disclosure'),
      );

      final relStmt = statements.firstWhere(
        (s) => s['statementType'] == 'relationship' && s['recordDetails']['interestedParty'] == 'ent-person-open',
      );
      expect(relStmt['recordDetails']['interests'][0]['type'], equals('shareholding'));
      expect(relStmt['recordDetails']['interests'][0]['share']['exact'], equals(40));
    });
  });
}
