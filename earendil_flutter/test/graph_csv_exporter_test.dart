import 'package:earendil/services/graph_csv_exporter.dart';
import 'package:earendil_client/earendil_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GraphCsvExporter', () {
    final now = DateTime.utc(2026, 12, 28);
    final assertionId = UuidValue.fromString('01950000-0000-7000-8000-000000000001');
    final parentId = UuidValue.fromString('01950000-0000-7000-8000-000000000010');
    final subId = UuidValue.fromString('01950000-0000-7000-8000-000000000020');
    final officerId = UuidValue.fromString('01950000-0000-7000-8000-000000000030');

    final parent = CanonicalEntity(
      id: parentId,
      canonicalName: 'Apple Inc.',
      entityKind: EntityKind.corporate,
      primaryJurisdiction: 'US',
      status: 'ACTIVE',
      privacySuppressed: false,
      createdAt: now,
      updatedAt: now,
    );
    final sub = CanonicalEntity(
      id: subId,
      canonicalName: 'Apple Sales, New Zealand',
      entityKind: EntityKind.corporate,
      primaryJurisdiction: 'NZ',
      status: 'ACTIVE',
      privacySuppressed: false,
      createdAt: now,
      updatedAt: now,
    );
    final officer = CanonicalEntity(
      id: officerId,
      canonicalName: 'Jennifer Newstead',
      entityKind: EntityKind.naturalPerson,
      primaryJurisdiction: 'US',
      status: 'ACTIVE',
      privacySuppressed: false,
      createdAt: now,
      updatedAt: now,
    );

    final edge1 = OwnershipEdge(
      sourceEntityId: parentId,
      targetEntityId: subId,
      relationshipType: RelationshipType.parentConsolidating,
      sharePctMin: 50.01,
      sharePctMax: 100.0,
      controlBasis: 'SEC Form 10-K Exhibit 21',
      validFrom: DateTime.utc(2025, 10, 31),
      assertionState: AssertionState.verified,
      sourceAssertionId: assertionId,
    );
    final edge2 = OwnershipEdge(
      sourceEntityId: officerId,
      targetEntityId: parentId,
      relationshipType: RelationshipType.officerDirector,
      controlBasis: 'SVP, GC and "Government" Affairs (SEC Form 4)',
      validFrom: DateTime.utc(2026, 3, 1),
      assertionState: AssertionState.verified,
      sourceAssertionId: assertionId,
    );

    final graph = OwnershipGraphDto(
      focusEntity: parent,
      nodes: [parent, sub, officer],
      identifiers: [
        EntityIdentifier(
          entityId: parentId,
          country: 'US',
          scheme: IdentifierScheme.gleifLei,
          value: 'HWUPKR0MPOU8FGXBT394',
          status: 'ACTIVE',
          isPrimary: true,
          sourceAssertionId: assertionId,
        ),
        EntityIdentifier(
          entityId: subId,
          country: 'NZ',
          scheme: IdentifierScheme.nzbn,
          value: '9429032849281',
          status: 'ACTIVE',
          isPrimary: true,
          sourceAssertionId: assertionId,
        ),
      ],
      edges: [edge1, edge2],
      stakes: const [],
      ubos: const [],
      officers: const [],
      personCompanies: const [],
      sharedConnections: const [],
      detectedCyclesCount: 0,
      isSandboxData: false,
      provenanceRegistries: const ['gleif', 'us_sec_edgar'],
      asOf: now,
    );

    test('exports RFC-4180 CSV with required columns and proper escaping', () {
      final csv = GraphCsvExporter.exportCsv(
        graph: graph,
        visibleEdges: [edge1, edge2],
      );
      final lines = csv.trim().split('\n');
      expect(lines, hasLength(3));
      expect(
        lines.first,
        'edge_type,source_name,source_country,source_identifier,target_name,target_country,target_identifier,ownership_pct,role,effective_from,effective_to,source_license',
      );
      expect(lines[1], contains('"Apple Sales, New Zealand"'));
      expect(lines[1], contains('GLEIFLEI:HWUPKR0MPOU8FGXBT394'));
      expect(lines[1], contains('NZBN:9429032849281'));
      expect(lines[1], contains('50.0%-100%'));
      expect(lines[1], contains('2025-10-31'));
      expect(lines[1], contains('gleif | us_sec_edgar'));

      expect(lines[2], contains('"SVP, GC and ""Government"" Affairs (SEC Form 4)"'));
      expect(lines[2], contains('officerDirector'));
    });

    test('handles filtered-out empty edge list gracefully', () {
      final csv = GraphCsvExporter.exportCsv(
        graph: graph,
        visibleEdges: const [],
      );
      final lines = csv.trim().split('\n');
      expect(lines, hasLength(2));
      expect(lines[1], startsWith('focus_node,Apple Inc.,US,GLEIFLEI:HWUPKR0MPOU8FGXBT394'));
    });

    test('generates clean suggested filename', () {
      expect(
        GraphCsvExporter.suggestedFilename('Apple Inc.'),
        'apple-inc-ownership-graph.csv',
      );
    });
  });
}
