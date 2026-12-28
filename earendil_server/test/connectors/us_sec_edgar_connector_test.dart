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

    test('parseSubmissionJson captures recent Schedule 13G/13D XML filings', () {
      const sampleJson = '''
{
  "cik": "320193",
  "name": "Apple Inc.",
  "tickers": ["AAPL"],
  "stateOfIncorporation": "CA",
  "sicDescription": "ELECTRONIC COMPUTERS",
  "filings": {
    "recent": {
      "form": ["10-K", "SCHEDULE 13G", "SCHEDULE 13G/A", "SC 13G/A"],
      "accessionNumber": [
        "0000320193-25-000079",
        "0002100119-26-000139",
        "0000102909-26-000630",
        "0001193125-24-036431"
      ],
      "filingDate": ["2025-10-31", "2026-04-29", "2026-03-26", "2024-02-14"],
      "primaryDocument": [
        "aapl-20250927.htm",
        "xslSCHEDULE_13G_X02/primary_doc.xml",
        "xslSCHEDULE_13G_X02/primary_doc.xml",
        "d751537dsc13ga.htm"
      ]
    }
  }
}
''';
      final parsed = UsSecEdgarConnector.parseSubmissionJson(sampleJson);
      expect(parsed, isNotNull);
      expect(parsed!.recentSchedule13Filings, hasLength(2));
      expect(parsed.recentSchedule13Filings.first.form, equals('SCHEDULE 13G'));
      expect(
        parsed.recentSchedule13Filings.first.accessionNumber,
        equals('0002100119-26-000139'),
      );
    });

    test('parseSchedule13Xml extracts 5%+ institutional owner and handles 0% exit', () {
      const active13gXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<edgarSubmission xmlns="http://www.sec.gov/edgar/schedule13g">
  <headerData>
    <submissionType>SCHEDULE 13G</submissionType>
    <filerInfo><filer><filerCredentials><cik>0002100119</cik></filerCredentials></filer></filerInfo>
  </headerData>
  <formData>
    <coverPageHeader>
      <eventDateRequiresFilingThisStatement>03/31/2026</eventDateRequiresFilingThisStatement>
    </coverPageHeader>
    <coverPageHeaderReportingPersonDetails>
      <reportingPersonName>Vanguard Capital Management</reportingPersonName>
      <citizenshipOrOrganization>PA</citizenshipOrOrganization>
      <reportingPersonBeneficiallyOwnedAggregateNumberOfShares>1099168953</reportingPersonBeneficiallyOwnedAggregateNumberOfShares>
      <classPercent>7.48</classPercent>
      <typeOfReportingPerson>IA</typeOfReportingPerson>
    </coverPageHeaderReportingPersonDetails>
  </formData>
</edgarSubmission>
''';
      final active = UsSecEdgarConnector.parseSchedule13Xml(active13gXml);
      expect(active, hasLength(1));
      expect(active.first.reportingPersonName, equals('Vanguard Capital Management'));
      expect(active.first.filerCik, equals('0002100119'));
      expect(active.first.jurisdiction, equals('US'));
      expect(active.first.isNaturalPerson, isFalse);
      expect(active.first.classPercent, closeTo(7.48, 0.001));
      expect(active.first.aggregateShares, equals(1099168953));
      expect(active.first.eventDate, equals(DateTime.utc(2026, 3, 31)));

      const exit13gaXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<edgarSubmission xmlns="http://www.sec.gov/edgar/schedule13g">
  <headerData>
    <submissionType>SCHEDULE 13G/A</submissionType>
    <filerInfo><filer><filerCredentials><cik>0000102909</cik></filerCredentials></filer></filerInfo>
  </headerData>
  <formData>
    <coverPageHeaderReportingPersonDetails>
      <reportingPersonName>The Vanguard Group</reportingPersonName>
      <citizenshipOrOrganization>PA</citizenshipOrOrganization>
      <reportingPersonBeneficiallyOwnedAggregateNumberOfShares>0</reportingPersonBeneficiallyOwnedAggregateNumberOfShares>
      <classPercent>0</classPercent>
      <typeOfReportingPerson>IA</typeOfReportingPerson>
    </coverPageHeaderReportingPersonDetails>
  </formData>
</edgarSubmission>
''';
      final exited = UsSecEdgarConnector.parseSchedule13Xml(exit13gaXml);
      expect(exited, hasLength(1));
      expect(exited.first.classPercent, equals(0.0));
    });

    test('parseSchedule13Xml extracts Schedule 13D individual beneficial owner', () {
      const s13dXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<edgarSubmission xmlns="http://www.sec.gov/edgar/schedule13D">
  <headerData>
    <submissionType>SCHEDULE 13D</submissionType>
    <filerInfo><filer><filerCredentials><cik>0001234567</cik></filerCredentials></filer></filerInfo>
  </headerData>
  <formData>
    <coverPageHeader><dateOfEvent>2026-02-15</dateOfEvent></coverPageHeader>
    <reportingPersons>
      <reportingPersonInfo>
        <reportingPersonName>Jane Example</reportingPersonName>
        <citizenshipOrPlaceOfOrganization>GB</citizenshipOrPlaceOfOrganization>
        <aggregateAmountOwned>5000000</aggregateAmountOwned>
        <percentOfClass>9.25</percentOfClass>
        <typeOfReportingPerson>IN</typeOfReportingPerson>
      </reportingPersonInfo>
    </reportingPersons>
  </formData>
</edgarSubmission>
''';
      final parsed = UsSecEdgarConnector.parseSchedule13Xml(s13dXml);
      expect(parsed, hasLength(1));
      expect(parsed.first.isNaturalPerson, isTrue);
      expect(parsed.first.jurisdiction, equals('GB'));
      expect(parsed.first.classPercent, closeTo(9.25, 0.001));
    });
  });
}
