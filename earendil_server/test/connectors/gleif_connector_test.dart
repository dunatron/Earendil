import 'dart:convert';

import 'package:earendil_server/src/connectors/gleif_connector.dart';
import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:earendil_server/src/domain/identifiers/identifier_normalizer.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('GleifConnector', () {
    test('parses Level 1 entity and cross-links NZ Company Number', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/lei-records/2549005EEIR2FNT5R792');
        return http.Response(
          jsonEncode({
            'data': {
              'type': 'lei-records',
              'id': '2549005EEIR2FNT5R792',
              'attributes': {
                'lei': '2549005EEIR2FNT5R792',
                'entity': {
                  'legalName': {'name': 'Air New Zealand Limited'},
                  'jurisdiction': 'NZ',
                  'status': 'ACTIVE',
                  'registeredAt': {'id': 'RA000466'},
                  'registeredAs': '104799',
                  'legalForm': {'id': '9999'},
                  'creationDate': '1940-04-26T00:00:00Z',
                },
              },
            },
          }),
          200,
        );
      });

      final connector = GleifConnector(httpClient: client);
      final lei = IdentifierNormalizer.normalize(
        country: 'GLOBAL',
        scheme: DomainIdentifierScheme.gleifLei,
        value: '2549005EEIR2FNT5R792',
      );
      final result = await connector.lookupByIdentifier(lei);

      expect(result, isNotNull);
      expect(result!.sourceRegistry, 'gleif');
      expect(result.licenseId, 'CC0-1.0');
      expect(result.payloadSha256, hasLength(64));
      expect(result.entities, hasLength(1));

      final entity = result.entities.first;
      expect(entity.canonicalName, 'Air New Zealand Limited');
      expect(entity.primaryJurisdiction, 'NZ');
      expect(entity.identifiers.map((i) => i.scheme), containsAll([
        DomainIdentifierScheme.gleifLei,
        DomainIdentifierScheme.nzCompanyNumber,
      ]));
    });

    test('fetches Level 2 direct-parent, ultimate-parent, and direct-children', () async {
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/direct-parent')) {
          return http.Response(
            jsonEncode({
              'data': {
                'type': 'lei-records',
                'id': '549300NCQQ9E4O5JX172',
                'attributes': {
                  'entity': {
                    'legalName': {'name': 'FONTERRA CO-OPERATIVE GROUP LIMITED'},
                    'jurisdiction': 'NZ',
                    'status': 'ACTIVE',
                  },
                },
              },
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/ultimate-parent')) {
          return http.Response(
            jsonEncode({
              'data': {
                'type': 'lei-records',
                'id': '549300NCQQ9E4O5JX172',
                'attributes': {
                  'entity': {
                    'legalName': {'name': 'FONTERRA CO-OPERATIVE GROUP LIMITED'},
                    'jurisdiction': 'NZ',
                    'status': 'ACTIVE',
                  },
                },
              },
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/direct-children')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'type': 'lei-records',
                  'id': '984500N93C5C7A56AP94',
                  'attributes': {
                    'entity': {
                      'legalName': {'name': 'FONTERRA BRANDS (NEW YOUNG) PTE. LTD.'},
                      'jurisdiction': 'TW',
                      'status': 'ACTIVE',
                    },
                  },
                },
              ],
            }),
            200,
          );
        }
        return http.Response('not found', 404);
      });

      final connector = GleifConnector(httpClient: client);
      final midLei = IdentifierNormalizer.normalize(
        country: 'GLOBAL',
        scheme: DomainIdentifierScheme.gleifLei,
        value: '213800SJL6EVZ22AOE82',
      );
      final result = await connector.fetchRelationships(midLei);

      expect(result.entities, hasLength(2));
      expect(result.relationships, hasLength(2));
      expect(
        result.relationships.every(
          (r) => r.relationshipType == GraphRelationshipType.parentConsolidating,
        ),
        isTrue,
      );
    });
  });
}
