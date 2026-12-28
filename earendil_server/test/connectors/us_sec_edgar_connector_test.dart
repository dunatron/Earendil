import 'dart:convert';

import 'package:earendil_server/src/connectors/us_sec_edgar_connector.dart';
import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:earendil_server/src/domain/identifiers/identifier_normalizer.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('IdentifierNormalizer US CIK & EIN', () {
    test('normalizes US CIK to 10-digit zero-padded string', () {
      final res = IdentifierNormalizer.normalize(
        country: '',
        scheme: DomainIdentifierScheme.usCik,
        value: 'CIK 320193',
      );
      expect(res.isValid, isTrue);
      expect(res.country, equals('US'));
      expect(res.normalizedValue, equals('0000320193'));
    });

    test('rejects invalid US CIK values', () {
      final zero = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usCik,
        value: '0000000000',
      );
      expect(zero.isValid, isFalse);

      final tooLong = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usCik,
        value: '12345678901',
      );
      expect(tooLong.isValid, isFalse);
    });

    test('normalizes US EIN to XX-XXXXXXX format', () {
      final res = IdentifierNormalizer.normalize(
        country: '',
        scheme: DomainIdentifierScheme.usEin,
        value: '942404110',
      );
      expect(res.isValid, isTrue);
      expect(res.country, equals('US'));
      expect(res.normalizedValue, equals('94-2404110'));

      final dashed = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usEin,
        value: '91-1144442',
      );
      expect(dashed.isValid, isTrue);
      expect(dashed.normalizedValue, equals('91-1144442'));
    });

    test('rejects invalid US EIN values', () {
      final short = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usEin,
        value: '12345',
      );
      expect(short.isValid, isFalse);
    });
  });

  group('UsSecEdgarConnector', () {
    const tickersPayload = '{"0":{"cik_str":320193,"ticker":"AAPL","title":"Apple Inc."},"1":{"cik_str":789019,"ticker":"MSFT","title":"MICROSOFT CORP"}}';
    const aaplSubmission = '''
{
  "cik": "0000320193",
  "entityType": "operating",
  "sic": "3571",
  "sicDescription": "Electronic Computers",
  "name": "Apple Inc.",
  "tickers": ["AAPL"],
  "ein": "942404110",
  "stateOfIncorporation": "CA",
  "filings": {
    "recent": {
      "form": ["8-K", "10-K"],
      "accessionNumber": ["0000320193-26-000099", "0000320193-26-000026"],
      "filingDate": ["2026-11-10", "2026-11-03"]
    }
  }
}
''';
    const indexJson = '''
{
  "directory": {
    "item": [
      {"name": "a10-kexhibit32109262026.htm"},
      {"name": "a10-kexhibit21109262026.htm"}
    ]
  }
}
''';
    const ex21Html = '''
<html><body><table>
  <tr><td>Subsidiary</td><td>Jurisdiction of Incorporation</td></tr>
  <tr><td>Apple Operations International Limited*</td><td>Ireland</td></tr>
  <tr><td>Apple Sales International Limited</td><td>Ireland</td></tr>
  <tr><td>Braeburn Capital, Inc.</td><td>Nevada, U.S.</td></tr>
</table></body></html>
''';

    test('parses submission JSON and Exhibit 21 HTML cleanly', () {
      final parsed = UsSecEdgarConnector.parseSubmissionJson(aaplSubmission);
      expect(parsed, isNotNull);
      expect(parsed!.entity.canonicalName, equals('Apple Inc.'));
      expect(parsed.entity.identifiers.length, equals(2));
      expect(parsed.entity.identifiers[0].scheme, DomainIdentifierScheme.usCik);
      expect(parsed.entity.identifiers[0].normalizedValue, equals('0000320193'));
      expect(parsed.entity.identifiers[1].scheme, DomainIdentifierScheme.usEin);
      expect(parsed.entity.identifiers[1].normalizedValue, equals('94-2404110'));
      expect(parsed.latest10KAccession, equals('0000320193-26-000026'));

      final subs = UsSecEdgarConnector.parseExhibit21Html(ex21Html);
      expect(subs.length, equals(3));
      expect(subs[0].name, equals('Apple Operations International Limited'));
      expect(subs[0].jurisdiction, equals('IE'));
      expect(subs[2].name, equals('Braeburn Capital, Inc.'));
      expect(subs[2].jurisdiction, equals('US'));
    });

    test('searchByName and lookupByIdentifier hydrate CIK, EIN, and Exhibit 21 subsidiaries', () async {
      final mockClient = MockClient((request) async {
        expect(request.headers['User-Agent'], equals(UsSecEdgarConnector.userAgent));
        final url = request.url.toString();
        if (url.endsWith('company_tickers.json')) {
          return http.Response(tickersPayload, 200);
        }
        if (url.endsWith('CIK0000320193.json')) {
          return http.Response(aaplSubmission, 200);
        }
        if (url.endsWith('/index.json')) {
          return http.Response(indexJson, 200);
        }
        if (url.endsWith('a10-kexhibit21109262026.htm')) {
          return http.Response(ex21Html, 200);
        }
        return http.Response('Not Found', 404);
      });

      final connector = UsSecEdgarConnector(httpClient: mockClient);
      final searchRes = await connector.searchByName(query: 'AAPL');
      expect(searchRes.sourceRegistry, equals('us_sec_edgar'));
      expect(searchRes.licenseId, equals('US-PUBLIC-DOMAIN'));
      expect(searchRes.payloadSha256.length, equals(64));
      expect(searchRes.entities.length, equals(1));
      expect(searchRes.entities.first.canonicalName, equals('Apple Inc.'));

      final cik = IdentifierNormalizer.normalize(
        country: 'US',
        scheme: DomainIdentifierScheme.usCik,
        value: '320193',
      );
      final lookupRes = await connector.lookupByIdentifier(cik);
      expect(lookupRes.entities.length, equals(4));
      expect(lookupRes.relationships.length, equals(3));
      expect(
        lookupRes.relationships.first.relationshipType,
        equals(GraphRelationshipType.parentConsolidating),
      );
      expect(jsonDecode(lookupRes.rawPayloadJson)['subsidiariesFound'], equals(3));
    });

    test('parseSubmissionJson extracts recent Form 4 XML filings alongside 10-K', () {
      const jsonBody = '''
      {
        "cik": "0000320193",
        "name": "Apple Inc.",
        "tickers": ["AAPL"],
        "stateOfIncorporation": "CA",
        "filings": {
          "recent": {
            "form": ["4", "10-K", "4/A", "8-K"],
            "accessionNumber": [
              "0001140361-26-049485",
              "0000320193-26-000079",
              "0001140361-26-048649",
              "0001140361-26-040000"
            ],
            "filingDate": ["2026-12-23", "2026-11-01", "2026-12-17", "2026-10-15"],
            "primaryDocument": [
              "xslF345X06/form4.xml",
              "aapl-20260926.htm",
              "xslF345X06/form4a.xml",
              "form8k.htm"
            ]
          }
        }
      }
      ''';
      final parsed = UsSecEdgarConnector.parseSubmissionJson(jsonBody);
      expect(parsed, isNotNull);
      expect(parsed!.latest10KAccession, '0000320193-26-000079');
      expect(parsed.recentForm4Filings, hasLength(2));
      expect(parsed.recentForm4Filings.first.accessionNumber, '0001140361-26-049485');
      expect(parsed.recentForm4Filings.first.primaryDocument, 'xslF345X06/form4.xml');
    });

    test('parseForm4Xml parses officer, director & 10% corporate owner accurately', () {
      const form4Xml = '''
      <?xml version="1.0"?>
      <ownershipDocument>
        <periodOfReport>2026-12-22</periodOfReport>
        <reportingOwner>
          <reportingOwnerId>
            <rptOwnerCik>0001780525</rptOwnerCik>
            <rptOwnerName>Newstead Jennifer</rptOwnerName>
          </reportingOwnerId>
          <reportingOwnerRelationship>
            <isDirector>false</isDirector>
            <isOfficer>true</isOfficer>
            <isTenPercentOwner>false</isTenPercentOwner>
            <officerTitle>SVP, GC and Government Affairs</officerTitle>
          </reportingOwnerRelationship>
        </reportingOwner>
        <reportingOwner>
          <reportingOwnerId>
            <rptOwnerCik>1214156</rptOwnerCik>
            <rptOwnerName>COOK TIMOTHY D</rptOwnerName>
          </reportingOwnerId>
          <reportingOwnerRelationship>
            <isDirector>1</isDirector>
            <isOfficer>1</isOfficer>
            <isTenPercentOwner>0</isTenPercentOwner>
            <officerTitle>Chief Executive Officer</officerTitle>
          </reportingOwnerRelationship>
        </reportingOwner>
        <reportingOwner>
          <reportingOwnerId>
            <rptOwnerCik>0001067983</rptOwnerCik>
            <rptOwnerName>BERKSHIRE HATHAWAY INC</rptOwnerName>
          </reportingOwnerId>
          <reportingOwnerRelationship>
            <isDirector>0</isDirector>
            <isOfficer>0</isOfficer>
            <isTenPercentOwner>1</isTenPercentOwner>
          </reportingOwnerRelationship>
        </reportingOwner>
      </ownershipDocument>
      ''';

      final owners = UsSecEdgarConnector.parseForm4Xml(form4Xml);
      expect(owners, hasLength(3));

      expect(owners[0].rptOwnerCik, '0001780525');
      expect(owners[0].rawName, 'Newstead Jennifer');
      expect(owners[0].normalizedName, 'Jennifer Newstead');
      expect(owners[0].isCorporate, isFalse);
      expect(owners[0].isOfficer, isTrue);
      expect(owners[0].isDirector, isFalse);
      expect(owners[0].officerTitle, 'SVP, GC and Government Affairs');

      expect(owners[1].rptOwnerCik, '0001214156');
      expect(owners[1].normalizedName, 'Timothy D. Cook');
      expect(owners[1].isDirector, isTrue);
      expect(owners[1].isOfficer, isTrue);

      expect(owners[2].rptOwnerCik, '0001067983');
      expect(owners[2].normalizedName, 'BERKSHIRE HATHAWAY INC');
      expect(owners[2].isCorporate, isTrue);
      expect(owners[2].isTenPercentOwner, isTrue);
    });

    test('normalizeSecPersonName handles suffixes, Mc- names & apostrophes', () {
      expect(
        UsSecEdgarConnector.normalizeSecPersonName('COOK TIMOTHY D'),
        'Timothy D. Cook',
      );
      expect(
        UsSecEdgarConnector.normalizeSecPersonName('MCDONALD MARY K JR.'),
        'Mary K. McDonald Jr.',
      );
      expect(
        UsSecEdgarConnector.normalizeSecPersonName("O'BRIEN PATRICK"),
        "Patrick O'Brien",
      );
    });
  });
}
