import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:test/test.dart';

void main() {
  final nodes = <String, GraphNode>{
    'claire': const GraphNode(
      id: 'claire',
      name: 'Claire Bennett',
      kind: GraphEntityKind.naturalPerson,
      jurisdiction: 'NZ',
    ),
    'marcus': const GraphNode(
      id: 'marcus',
      name: 'Marcus Reid',
      kind: GraphEntityKind.naturalPerson,
      jurisdiction: 'AU',
    ),
    'arthur': const GraphNode(
      id: 'arthur',
      name: 'Arthur Vance',
      kind: GraphEntityKind.naturalPerson,
      jurisdiction: 'GB',
    ),
    'nzOp': const GraphNode(
      id: 'nzOp',
      name: 'Southern Cross Operating NZ Limited',
      kind: GraphEntityKind.corporate,
      jurisdiction: 'NZ',
    ),
    'auHold': const GraphNode(
      id: 'auHold',
      name: 'Southern Cross Fibre Holdings Pty Ltd',
      kind: GraphEntityKind.corporate,
      jurisdiction: 'AU',
    ),
    'ukParent': const GraphNode(
      id: 'ukParent',
      name: 'Southern Cross Infrastructure Holdings plc',
      kind: GraphEntityKind.corporate,
      jurisdiction: 'GB',
    ),
    'isolated': const GraphNode(
      id: 'isolated',
      name: 'Unconnected Corp',
      kind: GraphEntityKind.corporate,
      jurisdiction: 'US',
    ),
  };

  final edges = <GraphEdge>[
    GraphEdge(
      sourceId: 'claire',
      targetId: 'nzOp',
      type: GraphRelationshipType.shareholding,
      sharePctMin: 40,
      sharePctMax: 40,
      validFrom: DateTime.utc(2024, 1, 1),
    ),
    GraphEdge(
      sourceId: 'auHold',
      targetId: 'nzOp',
      type: GraphRelationshipType.shareholding,
      sharePctMin: 60,
      sharePctMax: 60,
      validFrom: DateTime.utc(2024, 1, 1),
    ),
    GraphEdge(
      sourceId: 'marcus',
      targetId: 'auHold',
      type: GraphRelationshipType.officerDirector,
      controlBasis: 'Director',
      validFrom: DateTime.utc(2024, 1, 1),
    ),
    GraphEdge(
      sourceId: 'ukParent',
      targetId: 'auHold',
      type: GraphRelationshipType.shareholding,
      sharePctMin: 100,
      sharePctMax: 100,
      validFrom: DateTime.utc(2024, 1, 1),
    ),
    GraphEdge(
      sourceId: 'arthur',
      targetId: 'ukParent',
      type: GraphRelationshipType.controlRight,
      sharePctMin: 25,
      sharePctMax: 50,
      controlBasis: '25%-50% PSC',
      validFrom: DateTime.utc(2025, 1, 1),
    ),
  ];

  group('OwnershipGraphEngine.findConnectionPaths', () {
    test('finds multi-hop undirected path between two people preserving true edge direction', () {
      final paths = OwnershipGraphEngine.findConnectionPaths(
        fromEntityId: 'claire',
        toEntityId: 'marcus',
        nodes: nodes,
        edges: edges,
        asOf: DateTime.utc(2026, 6, 1),
      );
      expect(paths, isNotEmpty);
      final p = paths.first;
      expect(p.hopCount, equals(3));
      expect(p.hops[0].fromEntityId, equals('claire'));
      expect(p.hops[0].toEntityId, equals('nzOp'));
      expect(p.hops[0].isForward, isTrue);
      expect(p.hops[0].relationshipLabel, equals('40% shareholder'));

      expect(p.hops[1].fromEntityId, equals('nzOp'));
      expect(p.hops[1].toEntityId, equals('auHold'));
      expect(p.hops[1].isForward, isFalse);

      expect(p.hops[2].fromEntityId, equals('auHold'));
      expect(p.hops[2].toEntityId, equals('marcus'));
      expect(p.hops[2].isForward, isFalse);
      expect(p.hops[2].relationshipLabel, equals('Director'));
    });

    test('respects temporal asOf filtering', () {
      final beforeAppointment = OwnershipGraphEngine.findConnectionPaths(
        fromEntityId: 'arthur',
        toEntityId: 'ukParent',
        nodes: nodes,
        edges: edges,
        asOf: DateTime.utc(2024, 6, 1),
      );
      expect(beforeAppointment, isEmpty);

      final afterAppointment = OwnershipGraphEngine.findConnectionPaths(
        fromEntityId: 'arthur',
        toEntityId: 'ukParent',
        nodes: nodes,
        edges: edges,
        asOf: DateTime.utc(2025, 6, 1),
      );
      expect(afterAppointment.length, equals(1));
      expect(afterAppointment.first.hopCount, equals(1));
    });

    test('returns empty list when no path exists', () {
      final paths = OwnershipGraphEngine.findConnectionPaths(
        fromEntityId: 'claire',
        toEntityId: 'isolated',
        nodes: nodes,
        edges: edges,
        asOf: DateTime.utc(2026, 6, 1),
      );
      expect(paths, isEmpty);
    });
  });
}
