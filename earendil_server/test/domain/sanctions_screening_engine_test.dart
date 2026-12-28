import 'package:test/test.dart';

import 'package:earendil_server/src/domain/screening/sanctions_screening_engine.dart';

void main() {
  const sampleSdnCsv = '''
36,"AEROCARIBBEAN AIRLINES",-0- ,"CUBA",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- 
173,"ANGLO-CARIBBEAN CO., LTD.",-0- ,"CUBA",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- 
2674,"ABBAS, Abu","individual","SDGT","Director",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,"DOB 10 Dec 1948."
17018,"PUBLIC JOINT STOCK COMPANY SBERBANK OF RUSSIA",-0- ,"UKRAINE-EO13662] [RUSSIA-EO14024",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,"SWIFT/BIC SABRRUMM; Linked To: SBERBANK."
18669,"LIMITED LIABILITY COMPANY SBERBANK CAPITAL",-0- ,"UKRAINE-EO13662] [RUSSIA-EO14024",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,"Registration ID 1087746887678 (Russia)."
26640,"PDVSA CARDON","vessel","VENEZUELA-EO13850",-0- ,-0- ,"Tug",-0- ,-0- ,"Venezuela",-0- ,"Vessel Registration Identification IMO 9432660; Linked To: PETROLEOS DE VENEZUELA, S.A."
26641,"PETROLEOS DE VENEZUELA, S.A.",-0- ,"VENEZUELA-EO13850",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,"a.k.a. 'PDVSA'."
99901,"APPLE CREEK TRADING LLC",-0- ,"SDNTK",-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- ,-0- 
''';

  late OfacSdnIndex index;

  setUp(() {
    index = SanctionsScreeningEngine.buildIndex(
      csvContent: sampleSdnCsv,
      listSha256: 'abc123def456',
      loadedAt: DateTime.utc(2026, 12, 28),
      sourceUrl: 'https://www.treasury.gov/ofac/downloads/sdn.csv',
    );
  });

  group('SanctionsScreeningEngine CSV parsing', () {
    test('parses quoted commas, -0- placeholders, and multi-program brackets', () {
      expect(index.totalEntries, 8);

      final anglo = index.entries.firstWhere((e) => e.uid == '173');
      expect(anglo.sdnName, 'ANGLO-CARIBBEAN CO., LTD.');
      expect(anglo.sdnType, 'entity');
      expect(anglo.program, 'CUBA');
      expect(anglo.remarks, isNull);

      final sber = index.entries.firstWhere((e) => e.uid == '17018');
      expect(sber.program, 'UKRAINE-EO13662; RUSSIA-EO14024');

      final abbas = index.entries.firstWhere((e) => e.uid == '2674');
      expect(abbas.sdnType, 'individual');
      expect(abbas.program, 'SDGT');
    });
  });

  group('SanctionsScreeningEngine high-precision matching', () {
    test('produces zero false positives for benign corporate & person names', () {
      for (final benign in const [
        'Apple Inc.',
        'Apple Sales New Zealand',
        'Southern Cross Holdings Limited',
        'Air New Zealand Limited',
        'Pacific Bank Group Ltd',
      ]) {
        final hits = SanctionsScreeningEngine.screenName(
          index: index,
          queryName: benign,
          isNaturalPerson: false,
          allowDistinctiveSingleToken: false,
        );
        expect(hits, isEmpty, reason: 'Expected 0 hits for $benign');
      }

      for (final person in const ['Claire Bennett', 'Arthur Vance']) {
        final hits = SanctionsScreeningEngine.screenName(
          index: index,
          queryName: person,
          isNaturalPerson: true,
          allowDistinctiveSingleToken: false,
        );
        expect(hits, isEmpty, reason: 'Expected 0 hits for $person');
      }
    });

    test('matches exact corporate & reversed individual names', () {
      final exactCorp = SanctionsScreeningEngine.screenName(
        index: index,
        queryName: 'Petroleos de Venezuela S.A.',
        allowDistinctiveSingleToken: false,
      );
      expect(exactCorp, isNotEmpty);
      expect(exactCorp.first.sdnUid, '26641');
      expect(exactCorp.first.confidence, greaterThanOrEqualTo(0.98));

      final person = SanctionsScreeningEngine.screenName(
        index: index,
        queryName: 'Abu Abbas',
        isNaturalPerson: true,
        allowDistinctiveSingleToken: false,
      );
      expect(person, hasLength(1));
      expect(person.first.sdnUid, '2674');
      expect(person.first.sdnType, 'individual');
    });

    test('matches distinctive single-token ad-hoc queries like SBERBANK and PDVSA', () {
      final sber = SanctionsScreeningEngine.screenName(
        index: index,
        queryName: 'SBERBANK',
        allowDistinctiveSingleToken: true,
      );
      expect(sber.length, greaterThanOrEqualTo(2));
      expect(sber.map((m) => m.sdnUid), containsAll(['17018', '18669']));

      final pdvsa = SanctionsScreeningEngine.screenName(
        index: index,
        queryName: 'PDVSA',
        allowDistinctiveSingleToken: true,
      );
      expect(pdvsa, isNotEmpty);
      expect(pdvsa.first.sdnUid, '26640');

      // Generic single token like APPLE must still return 0 hits even in ad-hoc mode
      final apple = SanctionsScreeningEngine.screenName(
        index: index,
        queryName: 'APPLE',
        allowDistinctiveSingleToken: true,
      );
      expect(apple, isEmpty);
    });

    test('parses UN Security Council Consolidated XML individuals, entities & aliases', () {
      const sampleUnXml = '''
      <?xml version="1.0" encoding="UTF-8"?>
      <CONSOLIDATED_LIST dateGenerated="2026-12-27T00:00:07Z">
        <INDIVIDUALS>
          <INDIVIDUAL>
            <DATAID>6907993</DATAID>
            <FIRST_NAME>ERIC</FIRST_NAME>
            <SECOND_NAME>BADEGE</SECOND_NAME>
            <UN_LIST_TYPE>DRC</UN_LIST_TYPE>
            <REFERENCE_NUMBER>CDi.001</REFERENCE_NUMBER>
            <COMMENTS1>Sanctioned individual under DRC regime.</COMMENTS1>
            <INDIVIDUAL_ALIAS>
              <QUALITY>Good</QUALITY>
              <ALIAS_NAME>ERIC BADEGE M23</ALIAS_NAME>
            </INDIVIDUAL_ALIAS>
          </INDIVIDUAL>
        </INDIVIDUALS>
        <ENTITIES>
          <ENTITY>
            <DATAID>6908024</DATAID>
            <FIRST_NAME>BUTEMBO AIRLINES (BAL)</FIRST_NAME>
            <UN_LIST_TYPE>DRC</UN_LIST_TYPE>
            <REFERENCE_NUMBER>CDe.002</REFERENCE_NUMBER>
            <COMMENTS1>Privately-owned airline operating out of Butembo.</COMMENTS1>
            <ENTITY_ALIAS>
              <QUALITY>Good</QUALITY>
              <ALIAS_NAME>BAL AVIATION</ALIAS_NAME>
            </ENTITY_ALIAS>
          </ENTITY>
        </ENTITIES>
      </CONSOLIDATED_LIST>
      ''';

      final unIndex = SanctionsScreeningEngine.buildUnConsolidatedIndex(
        xmlText: sampleUnXml,
        listSha256: 'un-sha-fixture',
        sourceUrl: 'https://scsanctions.un.org/resources/xml/en/consolidated.xml',
      );
      expect(unIndex.entries, hasLength(4)); // 2 primary + 2 aliases
      expect(unIndex.sourceList, 'UN Consolidated');

      final entityHits = SanctionsScreeningEngine.screenName(
        index: unIndex,
        queryName: 'Butembo Airlines',
        allowDistinctiveSingleToken: true,
      );
      expect(entityHits, hasLength(1));
      expect(entityHits.first.sdnUid, 'UN-CDe.002');
      expect(entityHits.first.program, 'UN-DRC');
      expect(entityHits.first.sourceList, 'UN Consolidated');

      final personHits = SanctionsScreeningEngine.screenName(
        index: unIndex,
        queryName: 'Eric Badege',
        isNaturalPerson: true,
      );
      expect(personHits, hasLength(1));
      expect(personHits.first.sdnUid, 'UN-CDi.001');
      expect(personHits.first.sourceList, 'UN Consolidated');

      // Unified multi-list screening across OFAC + UN
      const sampleOfacCsv =
          '15001,"SBERBANK OF RUSSIA","entity","RUSSIA-EO14024","-0-","-0-","-0-","-0-","-0-","-0-","-0-","Major bank.\n';
      final ofacIndex = OfacSdnIndex(
        entries: SanctionsScreeningEngine.parseSdnCsv(sampleOfacCsv),
        listSha256: 'ofac-sha-fixture',
        loadedAt: DateTime.utc(2026, 12, 28),
        sourceUrl: 'https://ofac.example/sdn.csv',
      );

      final sberHits = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: [ofacIndex, unIndex],
        queryName: 'SBERBANK',
        allowDistinctiveSingleToken: true,
      );
      expect(sberHits, hasLength(1));
      expect(sberHits.first.sourceList, 'US OFAC SDN');

      final balHits = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: [ofacIndex, unIndex],
        queryName: 'Butembo Airlines',
        allowDistinctiveSingleToken: true,
      );
      expect(balHits, hasLength(1));
      expect(balHits.first.sourceList, 'UN Consolidated');

      final appleClear = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: [ofacIndex, unIndex],
        queryName: 'Apple Inc.',
        allowDistinctiveSingleToken: false,
      );
      expect(appleClear, isEmpty);
    });

    test('parses UK OFSI / FCDO Sanctions List XML and screens unified 3-list pass', () {
      const sampleUkXml = '''
      <?xml version="1.0" encoding="utf-8"?>
      <Designations>
        <DateGenerated>23/12/2026</DateGenerated>
        <Designation>
          <UniqueID>RUS0123</UniqueID>
          <OFSIGroupID>15001</OFSIGroupID>
          <Names>
            <Name>
              <Name6>SBERBANK OF RUSSIA</Name6>
              <NameType>Primary Name</NameType>
            </Name>
            <Name>
              <Name6>PJSC SBERBANK</Name6>
              <NameType>Alias</NameType>
            </Name>
          </Names>
          <RegimeName>The Russia (Sanctions) (EU Exit) Regulations 2019</RegimeName>
          <IndividualEntityShip>Entity</IndividualEntityShip>
          <SanctionsImposed>Asset freeze</SanctionsImposed>
        </Designation>
        <Designation>
          <UniqueID>AFG0001</UniqueID>
          <OFSIGroupID>12703</OFSIGroupID>
          <Names>
            <Name>
              <Name1>ERIC</Name1>
              <Name6>BADEGE</Name6>
              <NameType>Primary Name</NameType>
            </Name>
          </Names>
          <RegimeName>The Democratic Republic of the Congo (Sanctions) (EU Exit) Regulations 2019</RegimeName>
          <IndividualEntityShip>Individual</IndividualEntityShip>
          <SanctionsImposed>Asset freeze | Travel ban</SanctionsImposed>
        </Designation>
      </Designations>
      ''';

      final ukIndex = SanctionsScreeningEngine.buildUkOfsiIndex(
        xmlText: sampleUkXml,
        listSha256: 'uk-sha-fixture',
        sourceUrl: 'https://sanctionslist.fcdo.gov.uk/docs/UK-Sanctions-List.xml',
      );
      expect(ukIndex.entries, hasLength(3)); // 2 primary + 1 alias
      expect(ukIndex.sourceList, 'UK OFSI');

      final ukBankHits = SanctionsScreeningEngine.screenName(
        index: ukIndex,
        queryName: 'SBERBANK',
        allowDistinctiveSingleToken: true,
      );
      expect(ukBankHits, isNotEmpty);
      expect(ukBankHits.first.sdnUid, startsWith('UK-RUS0123'));
      expect(ukBankHits.first.program, 'UK-RUSSIA');
      expect(ukBankHits.first.sourceList, 'UK OFSI');
      expect(ukBankHits.first.remarks, contains('OFSI Group ID: 15001'));

      final ukPersonHits = SanctionsScreeningEngine.screenName(
        index: ukIndex,
        queryName: 'Eric Badege',
        isNaturalPerson: true,
      );
      expect(ukPersonHits, hasLength(1));
      expect(ukPersonHits.first.sdnType, 'individual');
      expect(ukPersonHits.first.sourceList, 'UK OFSI');

      // Unified 3-list screening across OFAC + UN + UK OFSI
      const sampleUnXml = '''
      <CONSOLIDATED_LIST>
        <INDIVIDUALS>
          <INDIVIDUAL>
            <DATAID>6907993</DATAID>
            <FIRST_NAME>ERIC</FIRST_NAME>
            <SECOND_NAME>BADEGE</SECOND_NAME>
            <UN_LIST_TYPE>DRC</UN_LIST_TYPE>
            <REFERENCE_NUMBER>CDi.001</REFERENCE_NUMBER>
          </INDIVIDUAL>
        </INDIVIDUALS>
      </CONSOLIDATED_LIST>
      ''';
      final unIndex = SanctionsScreeningEngine.buildUnConsolidatedIndex(
        xmlText: sampleUnXml,
        listSha256: 'un-sha-fixture',
        sourceUrl: 'https://scsanctions.un.org/resources/xml/en/consolidated.xml',
      );

      final triListSber = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: [index, unIndex, ukIndex],
        queryName: 'SBERBANK',
        allowDistinctiveSingleToken: true,
        maxMatches: 18,
      );
      final sources = triListSber.map((h) => h.sourceList).toSet();
      expect(sources, containsAll(['US OFAC SDN', 'UK OFSI']));

      final triListPerson = SanctionsScreeningEngine.screenNameAcrossIndexes(
        indexes: [index, unIndex, ukIndex],
        queryName: 'Eric Badege',
        isNaturalPerson: true,
        maxMatches: 18,
      );
      expect(
        triListPerson.map((h) => h.sourceList).toSet(),
        containsAll(['UN Consolidated', 'UK OFSI']),
      );
    });
  });
}
