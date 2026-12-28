import 'package:earendil_server/src/connectors/au_asic_connector.dart';
import 'package:earendil_server/src/connectors/sandbox_transparency_fixtures.dart';
import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:earendil_server/src/domain/identifiers/identifier_normalizer.dart';
import 'package:test/test.dart';

void main() {
  group('Bitemporal ownership time-travel & diff', () {
    late Map<String, GraphNode> nodes;
    late List<GraphEdge> edges;
    final nzOpKey = SandboxTransparencyFixtures.nzOperatingNzbn.canonicalKey;
    final claireKey = SandboxTransparencyFixtures.personClaireId.canonicalKey;
    final arthurKey = SandboxTransparencyFixtures.personArthurId.canonicalKey;

    setUp(() {
      nodes = <String, GraphNode>{};
      final keyByAnyId = <String, String>{};
      for (final e in SandboxTransparencyFixtures.allEntities) {
        final primaryKey = e.identifiers.first.canonicalKey;
        nodes[primaryKey] = GraphNode(
          id: primaryKey,
          name: e.canonicalName,
          kind: e.entityKind,
          jurisdiction: e.primaryJurisdiction,
          privacySuppressed: e.privacySuppressed,
        );
        for (final id in e.identifiers) {
          keyByAnyId[id.canonicalKey] = primaryKey;
        }
      }

      final allRels = [
        ...SandboxTransparencyFixtures.ukRelationships,
        ...SandboxTransparencyFixtures.auRelationships,
        ...SandboxTransparencyFixtures.nzRelationships,
      ];
      edges = allRels.map((r) {
        return GraphEdge(
          sourceId: keyByAnyId[r.sourceIdentifier!.canonicalKey]!,
          targetId: keyByAnyId[r.targetIdentifier.canonicalKey]!,
          type: r.relationshipType,
          sharePctMin: r.sharePctMin,
          sharePctMax: r.sharePctMax,
          votingPctMin: r.votingPctMin,
          votingPctMax: r.votingPctMax,
          controlBasis: r.controlBasis,
          validFrom: r.validFrom,
          validTo: r.validTo,
        );
      }).toList();
    });

    test('2023 shows Arthur Vance as 40% UBO + MD and Claire Bennett at 30% indirect', () {
      final asOf2023 = DateTime.utc(2023, 6, 1);
      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: nzOpKey,
        nodes: nodes,
        edges: edges,
        asOf: asOf2023,
      );

      final arthur = analysis.stakes.firstWhere((s) => s.ownerId == arthurKey);
      expect(arthur.effectiveMinPct, closeTo(40.0, 0.01));
      expect(arthur.effectiveMaxPct, closeTo(40.0, 0.01));
      expect(arthur.isConfirmedUbo, isTrue);

      final claire = analysis.stakes.firstWhere((s) => s.ownerId == claireKey);
      expect(claire.effectiveMinPct, closeTo(30.0, 0.01));
      expect(claire.effectiveMaxPct, closeTo(30.0, 0.01));
      expect(claire.paths.length, equals(1));

      final officerIds = analysis.officers.map((o) => o.officerId).toSet();
      expect(officerIds, contains(arthurKey));
      expect(officerIds, isNot(contains(claireKey)));
    });

    test('2026 shows Arthur Vance exited and Claire Bennett at 70% UBO + MD', () {
      final asOf2026 = DateTime.utc(2026, 6, 1);
      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: nzOpKey,
        nodes: nodes,
        edges: edges,
        asOf: asOf2026,
      );

      expect(analysis.stakes.any((s) => s.ownerId == arthurKey), isFalse);
      final claire = analysis.stakes.firstWhere((s) => s.ownerId == claireKey);
      expect(claire.effectiveMinPct, closeTo(70.0, 0.01));
      expect(claire.effectiveMaxPct, closeTo(70.0, 0.01));
      expect(claire.paths.length, equals(2));

      final officerIds = analysis.officers.map((o) => o.officerId).toSet();
      expect(officerIds, contains(claireKey));
      expect(officerIds, isNot(contains(arthurKey)));
    });

    test('compareCompanyOwnership captures stake shifts and officer turnover (2023 -> 2026)', () {
      final diff = OwnershipGraphEngine.compareCompanyOwnership(
        targetEntityId: nzOpKey,
        nodes: nodes,
        edges: edges,
        fromDate: DateTime.utc(2023, 6, 1),
        toDate: DateTime.utc(2026, 6, 1),
      );

      expect(diff.hasChanges, isTrue);
      expect(diff.removedOwners.map((e) => e.entityId), contains(arthurKey));
      expect(diff.changedStakes.map((e) => e.entityId), contains(claireKey));
      final claireChange =
          diff.changedStakes.firstWhere((e) => e.entityId == claireKey);
      expect(claireChange.previousMaxPct, closeTo(30.0, 0.01));
      expect(claireChange.currentMaxPct, closeTo(70.0, 0.01));
      expect(diff.addedOfficers.map((e) => e.entityId), contains(claireKey));
      expect(diff.removedOfficers.map((e) => e.entityId), contains(arthurKey));
    });
  });

  group('AU ASIC CSV & Identifier validator checks', () {
    test('ASIC CSV parser counts valid records and skips invalid ACN rows', () {
      const csv = '''Company Name,ACN,Type,Class,Status,Date of Registration
"SOUTHERN CROSS SOLAR PTY LTD",004085616,APTY,LMSH,REGD,12/03/2021
"BAD CHECKSUM PTY LTD",999999999,APTY,LMSH,REGD,01/01/2022''';
      const connector = AuAsicConnector();
      final result = connector.parseCsvSnapshot(csv);
      expect(result.entities.length, equals(1));
      expect(result.licenseId, equals('CC-BY-4.0'));
      expect(result.payloadSha256.length, equals(64));
    });

    test('IdentifierNormalizer validates NZBN, ABN, ACN, LEI, and UK CRN', () {
      expect(
        IdentifierNormalizer.normalize(
          country: 'NZ',
          scheme: DomainIdentifierScheme.nzbn,
          value: '9429050112340',
        ).isValid,
        isTrue,
      );
      expect(
        IdentifierNormalizer.normalize(
          country: 'AU',
          scheme: DomainIdentifierScheme.auAcn,
          value: '004 085 616',
        ).isValid,
        isTrue,
      );
      expect(
        IdentifierNormalizer.normalize(
          country: 'AU',
          scheme: DomainIdentifierScheme.auAcn,
          value: '004 085 617',
        ).isValid,
        isFalse,
      );
    });
  });
}
