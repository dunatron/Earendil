import 'package:test/test.dart';
import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';

void main() {
  group('OwnershipGraphEngine — Company-centric traversal', () {
    test('propagates linear chain ownership and identifies UBOs', () {
      final nodes = {
        'alice': const GraphNode(
          id: 'alice',
          name: 'Alice Reid',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'NZ',
        ),
        'holdco': const GraphNode(
          id: 'holdco',
          name: 'Aotearoa Holdings Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'NZ',
        ),
        'opco': const GraphNode(
          id: 'opco',
          name: 'Tasman Logistics Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'AU',
        ),
      };

      final edges = [
        const GraphEdge(
          sourceId: 'alice',
          targetId: 'holdco',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 60,
          sharePctMax: 60,
        ),
        const GraphEdge(
          sourceId: 'holdco',
          targetId: 'opco',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 50,
          sharePctMax: 50,
        ),
        const GraphEdge(
          sourceId: 'alice',
          targetId: 'opco',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Director',
        ),
      ];

      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: 'opco',
        nodes: nodes,
        edges: edges,
      );

      expect(analysis.detectedCycles, isEmpty);
      expect(analysis.officers, hasLength(1));
      expect(analysis.officers.first.officerName, 'Alice Reid');

      final aliceStake =
          analysis.stakes.firstWhere((s) => s.ownerId == 'alice');
      expect(aliceStake.effectiveMinPct, 30.0);
      expect(aliceStake.effectiveMaxPct, 30.0);
      expect(aliceStake.isUbo, isTrue);
      expect(aliceStake.isConfirmedUbo, isTrue);
      expect(analysis.ubos.map((u) => u.ownerId), contains('alice'));
    });

    test('aggregates diamond multi-path ownership across threshold', () {
      final nodes = {
        'person': const GraphNode(
          id: 'person',
          name: 'Jordan Patel',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'GB',
        ),
        'vehA': const GraphNode(
          id: 'vehA',
          name: 'Thames Vehicle A Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'GB',
        ),
        'vehB': const GraphNode(
          id: 'vehB',
          name: 'Thames Vehicle B Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'GB',
        ),
        'target': const GraphNode(
          id: 'target',
          name: 'Harbour Energy UK Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'GB',
        ),
      };

      // Neither path alone reaches 25% (15% + 15% = 30% combined -> UBO!).
      final edges = [
        const GraphEdge(
          sourceId: 'person',
          targetId: 'vehA',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 50,
          sharePctMax: 50,
        ),
        const GraphEdge(
          sourceId: 'person',
          targetId: 'vehB',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 50,
          sharePctMax: 50,
        ),
        const GraphEdge(
          sourceId: 'vehA',
          targetId: 'target',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 30,
          sharePctMax: 30,
        ),
        const GraphEdge(
          sourceId: 'vehB',
          targetId: 'target',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 30,
          sharePctMax: 30,
        ),
      ];

      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: 'target',
        nodes: nodes,
        edges: edges,
      );

      final stake = analysis.stakes.firstWhere((s) => s.ownerId == 'person');
      expect(stake.effectiveMinPct, 30.0);
      expect(stake.effectiveMaxPct, 30.0);
      expect(stake.paths, hasLength(2));
      expect(stake.isUbo, isTrue);
      expect(analysis.ubos.single.ownerId, 'person');
    });

    test('terminates cleanly on cross-shareholding cycles and records them', () {
      final nodes = {
        'coA': const GraphNode(
          id: 'coA',
          name: 'Alpha Corp',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'NZ',
        ),
        'coB': const GraphNode(
          id: 'coB',
          name: 'Beta Corp',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'AU',
        ),
      };

      final edges = [
        const GraphEdge(
          sourceId: 'coA',
          targetId: 'coB',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 40,
          sharePctMax: 40,
        ),
        const GraphEdge(
          sourceId: 'coB',
          targetId: 'coA',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 40,
          sharePctMax: 40,
        ),
      ];

      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: 'coA',
        nodes: nodes,
        edges: edges,
      );

      expect(analysis.detectedCycles, isNotEmpty);
      expect(analysis.detectedCycles.first, ['coA', 'coB', 'coA']);
      expect(
        analysis.stakes.firstWhere((s) => s.ownerId == 'coB').effectiveMaxPct,
        40.0,
      );
    });

    test('propagates UK PSC min/max percentage bands accurately', () {
      final nodes = {
        'psc': const GraphNode(
          id: 'psc',
          name: 'Morgan Shaw',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'GB',
        ),
        'mid': const GraphNode(
          id: 'mid',
          name: 'Albion MidCo Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'GB',
        ),
        'sub': const GraphNode(
          id: 'sub',
          name: 'Albion SubCo Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'GB',
        ),
      };

      // PSC band 25-50% of MidCo, which holds 50-75% of SubCo => 12.5% - 37.5%.
      final edges = [
        const GraphEdge(
          sourceId: 'psc',
          targetId: 'mid',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 25,
          sharePctMax: 50,
        ),
        const GraphEdge(
          sourceId: 'mid',
          targetId: 'sub',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 50,
          sharePctMax: 75,
        ),
      ];

      final analysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: 'sub',
        nodes: nodes,
        edges: edges,
      );

      final stake = analysis.stakes.firstWhere((s) => s.ownerId == 'psc');
      expect(stake.effectiveMinPct, 12.5);
      expect(stake.effectiveMaxPct, 37.5);
      expect(stake.isUbo, isTrue);
      expect(stake.isConfirmedUbo, isFalse);
    });

    test('supports bitemporal as-of date filtering', () {
      final nodes = {
        'oldOwner': const GraphNode(
          id: 'oldOwner',
          name: 'Former Owner',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'NZ',
        ),
        'newOwner': const GraphNode(
          id: 'newOwner',
          name: 'Current Owner',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'NZ',
        ),
        'co': const GraphNode(
          id: 'co',
          name: 'Southern Ports Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'NZ',
        ),
      };

      final edges = [
        GraphEdge(
          sourceId: 'oldOwner',
          targetId: 'co',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 100,
          sharePctMax: 100,
          validFrom: DateTime.utc(2020, 1, 1),
          validTo: DateTime.utc(2024, 6, 1),
        ),
        GraphEdge(
          sourceId: 'newOwner',
          targetId: 'co',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 100,
          sharePctMax: 100,
          validFrom: DateTime.utc(2024, 6, 1),
        ),
      ];

      final historical = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: 'co',
        nodes: nodes,
        edges: edges,
        asOf: DateTime.utc(2023, 1, 1),
      );
      expect(historical.ubos.single.ownerId, 'oldOwner');

      final current = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: 'co',
        nodes: nodes,
        edges: edges,
        asOf: DateTime.utc(2026, 1, 1),
      );
      expect(current.ubos.single.ownerId, 'newOwner');
    });
  });

  group('OwnershipGraphEngine — Person-centric traversal', () {
    test('discovers all directed/owned companies, co-directors, and respects privacy suppression', () {
      final nodes = {
        'p1': const GraphNode(
          id: 'p1',
          name: 'Elena Vance',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'NZ',
        ),
        'p2': const GraphNode(
          id: 'p2',
          name: 'Protected Person',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'GB',
          privacySuppressed: true,
        ),
        'holdco': const GraphNode(
          id: 'holdco',
          name: 'Kauri Capital Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'NZ',
        ),
        'subco': const GraphNode(
          id: 'subco',
          name: 'Wattle Energy Pty Ltd',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'AU',
        ),
      };

      final edges = [
        const GraphEdge(
          sourceId: 'p1',
          targetId: 'holdco',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 80,
          sharePctMax: 80,
        ),
        const GraphEdge(
          sourceId: 'p1',
          targetId: 'holdco',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Director',
        ),
        const GraphEdge(
          sourceId: 'holdco',
          targetId: 'subco',
          type: GraphRelationshipType.shareholding,
          sharePctMin: 50,
          sharePctMax: 50,
        ),
        const GraphEdge(
          sourceId: 'p2',
          targetId: 'holdco',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Director',
        ),
      ];

      final network = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: 'p1',
        nodes: nodes,
        edges: edges,
      );

      expect(network.personDisplayName, 'Elena Vance');
      expect(network.companies, hasLength(2));

      final holdcoLink =
          network.companies.firstWhere((c) => c.companyId == 'holdco');
      expect(holdcoLink.isDirectorOrOfficer, isTrue);
      expect(holdcoLink.effectiveMaxPct, 80.0);
      expect(holdcoLink.isUbo, isTrue);

      final subcoLink =
          network.companies.firstWhere((c) => c.companyId == 'subco');
      expect(subcoLink.isDirectorOrOfficer, isFalse);
      expect(subcoLink.effectiveMaxPct, 40.0);
      expect(subcoLink.isUbo, isTrue);

      // Co-director p2 is discovered and redacted via privacySuppressed.
      final p2Conn =
          network.sharedConnections.firstWhere((c) => c.otherEntityId == 'p2');
      expect(p2Conn.otherEntityName, '[Suppressed]');
      expect(p2Conn.sharedCompanyIds, ['holdco']);
    });

    test('classifies SEC Form 4 officer vs director roleLabel accurately', () {
      final nodes = <String, GraphNode>{
        'p_officer': const GraphNode(
          id: 'p_officer',
          name: 'Jennifer Newstead',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'US',
        ),
        'p_both': const GraphNode(
          id: 'p_both',
          name: 'Timothy D. Cook',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'US',
        ),
        'p_dir': const GraphNode(
          id: 'p_dir',
          name: 'Arthur D. Levinson',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'US',
        ),
        'c_apple': const GraphNode(
          id: 'c_apple',
          name: 'Apple Inc.',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'US',
        ),
      };
      final edges = <GraphEdge>[
        const GraphEdge(
          sourceId: 'p_officer',
          targetId: 'c_apple',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'SVP, GC and Government Affairs (SEC Form 4)',
        ),
        const GraphEdge(
          sourceId: 'p_both',
          targetId: 'c_apple',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Director & Chief Executive Officer (SEC Form 4)',
        ),
        const GraphEdge(
          sourceId: 'p_dir',
          targetId: 'c_apple',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Director (SEC Form 4)',
        ),
      ];

      final offRes = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: 'p_officer',
        nodes: nodes,
        edges: edges,
      );
      expect(offRes.companies.single.roleLabel, 'Officer');
      expect(offRes.companies.single.roleDetail, 'SVP, GC and Government Affairs');

      final bothRes = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: 'p_both',
        nodes: nodes,
        edges: edges,
      );
      expect(bothRes.companies.single.roleLabel, 'Director & Officer');

      final dirRes = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: 'p_dir',
        nodes: nodes,
        edges: edges,
      );
      expect(dirRes.companies.single.roleLabel, 'Director');
    });

    test('labels shared officer peers as Co-Officer and mixed peers as Co-Director / Officer', () {
      final nodes = {
        'co': const GraphNode(
          id: 'co',
          name: 'Acme Corp',
          kind: GraphEntityKind.corporate,
          jurisdiction: 'US',
        ),
        'p1': const GraphNode(
          id: 'p1',
          name: 'Alice Counsel',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'US',
        ),
        'p2': const GraphNode(
          id: 'p2',
          name: 'Bob Ops',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'US',
        ),
        'p3': const GraphNode(
          id: 'p3',
          name: 'Carol Board',
          kind: GraphEntityKind.naturalPerson,
          jurisdiction: 'US',
        ),
      };
      final edges = [
        const GraphEdge(
          sourceId: 'p1',
          targetId: 'co',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'SVP, General Counsel & Secretary (SEC Form 4)',
        ),
        const GraphEdge(
          sourceId: 'p2',
          targetId: 'co',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Chief Operating Officer (SEC Form 4)',
        ),
        const GraphEdge(
          sourceId: 'p3',
          targetId: 'co',
          type: GraphRelationshipType.officerDirector,
          controlBasis: 'Director (SEC Form 4)',
        ),
      ];

      final net = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: 'p1',
        nodes: nodes,
        edges: edges,
      );
      final byId = {for (final sc in net.sharedConnections) sc.otherEntityId: sc};
      expect(byId['p2']?.connectionLabel, equals('Co-Officer'));
      expect(byId['p3']?.connectionLabel, equals('Co-Director / Officer'));
    });
  });
}
