import 'package:earendil/services/graph_svg_exporter.dart';
import 'package:earendil/widgets/interactive_ownership_graph.dart';
import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

void main() {
  final focusId = UuidValue.fromString('01950000-0000-7000-8000-000000000101');
  final ownerId = UuidValue.fromString('01950000-0000-7000-8000-000000000102');
  final suppressedId = UuidValue.fromString('01950000-0000-7000-8000-000000000103');
  final assertionId1 = UuidValue.fromString('01950000-0000-7000-8000-000000000191');
  final assertionId2 = UuidValue.fromString('01950000-0000-7000-8000-000000000192');

  OwnershipGraphDto buildSampleGraph() {
    final company = CanonicalEntity(
      id: focusId,
      canonicalName: 'Alpha & Omega <Holdings> Ltd',
      primaryJurisdiction: 'US',
      status: 'Active',
      entityKind: EntityKind.corporate,
      privacySuppressed: false,
      createdAt: DateTime.utc(2026, 12, 28),
      updatedAt: DateTime.utc(2026, 12, 28),
    );
    final owner = CanonicalEntity(
      id: ownerId,
      canonicalName: 'Claire Bennett',
      primaryJurisdiction: 'NZ',
      status: 'Active',
      entityKind: EntityKind.naturalPerson,
      privacySuppressed: false,
      createdAt: DateTime.utc(2026, 12, 28),
      updatedAt: DateTime.utc(2026, 12, 28),
    );
    final suppressed = CanonicalEntity(
      id: suppressedId,
      canonicalName: '[Suppressed]',
      primaryJurisdiction: 'GB',
      status: 'Active',
      entityKind: EntityKind.naturalPerson,
      privacySuppressed: true,
      createdAt: DateTime.utc(2026, 12, 28),
      updatedAt: DateTime.utc(2026, 12, 28),
    );

    return OwnershipGraphDto(
      focusEntity: company,
      nodes: [company, owner, suppressed],
      identifiers: [
        EntityIdentifier(
          entityId: focusId,
          country: 'US',
          scheme: IdentifierScheme.usCik,
          value: '0000320193',
          status: 'Active',
          isPrimary: true,
          sourceAssertionId: assertionId1,
        ),
      ],
      edges: [
        OwnershipEdge(
          sourceEntityId: ownerId,
          targetEntityId: focusId,
          relationshipType: RelationshipType.shareholding,
          sharePctMin: 70,
          sharePctMax: 70,
          assertionState: AssertionState.verified,
          sourceAssertionId: assertionId1,
        ),
        OwnershipEdge(
          sourceEntityId: ownerId,
          targetEntityId: focusId,
          relationshipType: RelationshipType.officerDirector,
          assertionState: AssertionState.verified,
          sourceAssertionId: assertionId1,
        ),
        OwnershipEdge(
          sourceEntityId: focusId,
          targetEntityId: ownerId,
          relationshipType: RelationshipType.shareholding,
          sharePctMin: 10,
          sharePctMax: 10,
          assertionState: AssertionState.verified,
          sourceAssertionId: assertionId2,
        ),
      ],
      stakes: [
        OwnershipStakeDto(
          ownerId: ownerId,
          ownerName: 'Claire Bennett',
          ownerKind: EntityKind.naturalPerson,
          effectiveMinPct: 70,
          effectiveMaxPct: 70,
          isUbo: true,
          isConfirmedUbo: true,
          isTerminalOwner: true,
          pathCount: 1,
        ),
      ],
      ubos: [
        OwnershipStakeDto(
          ownerId: ownerId,
          ownerName: 'Claire Bennett',
          ownerKind: EntityKind.naturalPerson,
          effectiveMinPct: 70,
          effectiveMaxPct: 70,
          isUbo: true,
          isConfirmedUbo: true,
          isTerminalOwner: true,
          pathCount: 1,
        ),
      ],
      officers: [
        OfficerAppointmentDto(
          officerId: ownerId,
          officerName: 'Claire Bennett',
          officerKind: EntityKind.naturalPerson,
          companyId: focusId,
          companyName: 'Alpha & Omega <Holdings> Ltd',
          roleBasis: 'Director',
        ),
      ],
      personCompanies: const [],
      sharedConnections: const [],
      detectedCyclesCount: 1,
      isSandboxData: false,
      provenanceRegistries: const ['us_sec_edgar', 'gleif'],
      asOf: DateTime.utc(2026, 12, 28),
    );
  }

  test('GraphSvgExporter generates valid SVG with escaped XML, UBO badge, redaction & cycles', () {
    final graph = buildSampleGraph();
    final svg = GraphSvgExporter.exportSvg(graph: graph, isDark: true);

    expect(svg.startsWith('<svg xmlns="http://www.w3.org/2000/svg"'), isTrue);
    expect(svg.trim().endsWith('</svg>'), isTrue);
    expect(svg, contains('Alpha &amp; Omega &lt;Holdings&gt;'));
    expect(svg, contains('UBO 70%'));
    expect(svg, contains('[Suppressed]'));
    expect(svg, contains('70% · Director'));
    expect(svg, contains('stroke-dasharray="5 3"'));
    expect(svg, contains('Earendil by Zylvani · As of 2026-12-28'));
  });

  test('GraphSvgExporter.buildDossierMarkdown outputs Multi-Registry Verified & SHA-256 table', () {
    final graph = buildSampleGraph();
    final dossier = EntityDossierDto(
      entity: graph.focusEntity,
      identifiers: graph.identifiers,
      assertions: [
        SourceAssertion(
          id: assertionId1,
          sourceRegistry: 'us_sec_edgar',
          sourceUrl: 'https://data.sec.gov/submissions/CIK0000320193.json',
          payloadSha256: 'abcdef1234567890abcdef1234567890',
          rawPayloadJson: '{}',
          licenseId: 'US-PUBLIC-DOMAIN',
          observedAt: DateTime.utc(2026, 12, 28),
          ingestedAt: DateTime.utc(2026, 12, 28),
        ),
        SourceAssertion(
          id: assertionId2,
          sourceRegistry: 'gleif',
          sourceUrl: 'https://api.gleif.org/api/v1/lei-records/HWUPKR0MPOU8FGXBT394',
          payloadSha256: '9876543210fedcba9876543210fedcba',
          rawPayloadJson: '{}',
          licenseId: 'CC0-1.0',
          observedAt: DateTime.utc(2026, 12, 28),
          ingestedAt: DateTime.utc(2026, 12, 28),
        ),
      ],
      incomingEdges: const [],
      outgoingEdges: const [],
      relatedEntities: const [],
    );

    final md = GraphSvgExporter.buildDossierMarkdown(
      dossier: dossier,
      graph: graph,
    );
    expect(md, contains('# Alpha & Omega <Holdings> Ltd'));
    expect(md, contains('Multi-Registry Verified (2 registries)'));
    expect(md, contains('`0000320193`'));
    expect(md, contains('abcdef1234567890…'));
    expect(md, contains('Claire Bennett'));
  });

  testWidgets('InteractiveOwnershipGraph renders edge filter chips and Export SVG button', (
    tester,
  ) async {
    final graph = buildSampleGraph();
    final zTheme = ZylvaniThemeData.monoDark();
    await tester.pumpWidget(
      ZylvaniTheme(
        data: zTheme,
        child: MaterialApp(
          theme: zTheme.toMaterialTheme(),
          home: Scaffold(
            body: InteractiveOwnershipGraph(
              graph: graph,
              onSelectNode: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Ownership (2)'), findsOneWidget);
    expect(find.text('Officers (1)'), findsOneWidget);
    expect(find.text('Cycles (2)'), findsOneWidget);
    expect(find.text('Export SVG'), findsOneWidget);

    await tester.tap(find.text('Officers (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Claire Bennett'), findsOneWidget);
  });

  group('Multi-row wrapped wide corporate tree layout', () {
    test('wrapLayerRows chunks wide tiers into 4-column sub-rows', () {
      final entities = List.generate(
        10,
        (i) => CanonicalEntity(
          id: UuidValue.fromString(
            '00000000-0000-4000-8000-0000000001${i.toString().padLeft(2, '0')}',
          ),
          canonicalName: 'Subsidiary ${i + 1} Pty Ltd',
          primaryJurisdiction: 'US',
          status: 'active',
          entityKind: EntityKind.corporate,
        ),
      );
      final rows = GraphSvgExporter.wrapLayerRows(entities);
      expect(rows.length, 3);
      expect(rows[0].length, 4);
      expect(rows[1].length, 4);
      expect(rows[2].length, 2);
    });

    test('exportSvg wraps a 10-subsidiary corporate tree into bounded width and multiple Y rows', () {
      final parentId = UuidValue.fromString('00000000-0000-4000-8000-000000000001');
      final parent = CanonicalEntity(
        id: parentId,
        canonicalName: 'Global Parent Corp.',
        primaryJurisdiction: 'US',
        status: 'active',
        entityKind: EntityKind.corporate,
      );
      final subs = List.generate(
        10,
        (i) => CanonicalEntity(
          id: UuidValue.fromString(
            '00000000-0000-4000-8000-0000000002${i.toString().padLeft(2, '0')}',
          ),
          canonicalName: 'Sub Unit ${i + 1} Ltd',
          primaryJurisdiction: 'US',
          status: 'active',
          entityKind: EntityKind.corporate,
        ),
      );
      final edges = [
        for (final s in subs)
          OwnershipEdge(
            sourceEntityId: parentId,
            targetEntityId: s.id!,
            relationshipType: RelationshipType.parentConsolidating,
            assertionState: AssertionState.verified,
            sourceAssertionId: UuidValue.fromString('00000000-0000-4000-8000-000000000999'),
          ),
      ];
      final graph = OwnershipGraphDto(
        focusEntity: parent,
        asOf: DateTime.utc(2026, 12, 28),
        personCompanies: const [],
        sharedConnections: const [],
        nodes: [parent, ...subs],
        edges: edges,
        identifiers: const [],
        stakes: const [],
        ubos: const [],
        officers: const [],
        detectedCyclesCount: 0,
        isSandboxData: false,
        provenanceRegistries: const ['gleif', 'us_sec_edgar'],
      );
      final svg = GraphSvgExporter.exportSvg(graph: graph, isDark: true);
      final widthMatch = RegExp(r'width="(\d+)"').firstMatch(svg);
      expect(widthMatch, isNotNull);
      final svgWidth = int.parse(widthMatch!.group(1)!);
      expect(svgWidth, lessThanOrEqualTo(1200));
      expect(svg, contains('Global Parent Corp.'));
      expect(svg, contains('Sub Unit 10 Ltd'));
    });

    test('detectCycleEdgeKeys ignores transitive DAG diamond edges (0 cycles) and flags true circular ownership', () {
      final appleId = UuidValue.fromString('00000000-0000-4000-8000-000000000301');
      final childId = UuidValue.fromString('00000000-0000-4000-8000-000000000302');
      final grandChildId = UuidValue.fromString('00000000-0000-4000-8000-000000000303');
      final srcId = UuidValue.fromString('00000000-0000-4000-8000-000000000999');

      // Transitive GLEIF DAG: Apple -> Child -> Grandchild AND Apple -> Grandchild (ultimate parent)
      final dagEdges = [
        OwnershipEdge(
          sourceEntityId: appleId,
          targetEntityId: childId,
          relationshipType: RelationshipType.parentConsolidating,
          assertionState: AssertionState.verified,
          sourceAssertionId: srcId,
        ),
        OwnershipEdge(
          sourceEntityId: childId,
          targetEntityId: grandChildId,
          relationshipType: RelationshipType.parentConsolidating,
          assertionState: AssertionState.verified,
          sourceAssertionId: srcId,
        ),
        OwnershipEdge(
          sourceEntityId: appleId,
          targetEntityId: grandChildId,
          relationshipType: RelationshipType.ultimateParent,
          assertionState: AssertionState.verified,
          sourceAssertionId: srcId,
        ),
      ];
      expect(GraphSvgExporter.detectCycleEdgeKeys(dagEdges), isEmpty);

      // Genuine circular ownership: Child <-> Grandchild
      final cyclicEdges = [
        ...dagEdges,
        OwnershipEdge(
          sourceEntityId: grandChildId,
          targetEntityId: childId,
          relationshipType: RelationshipType.shareholding,
          assertionState: AssertionState.verified,
          sourceAssertionId: srcId,
        ),
      ];
      final detected = GraphSvgExporter.detectCycleEdgeKeys(cyclicEdges);
      expect(detected, hasLength(2));
      expect(detected, contains(GraphSvgExporter.edgeKey(dagEdges[1])));
      expect(detected, contains(GraphSvgExporter.edgeKey(cyclicEdges.last)));
    });

    testWidgets('InteractiveOwnershipGraph renders clickable Jurisdiction Breakdown Strip', (tester) async {
      final appleId = UuidValue.fromString('00000000-0000-4000-8000-000000000401');
      final ieSubId = UuidValue.fromString('00000000-0000-4000-8000-000000000402');
      final srcId = UuidValue.fromString('00000000-0000-4000-8000-000000000999');
      final apple = CanonicalEntity(
        id: appleId,
        canonicalName: 'Apple Inc.',
        primaryJurisdiction: 'US',
        status: 'ACTIVE',
        entityKind: EntityKind.corporate,
      );
      final ieSub = CanonicalEntity(
        id: ieSubId,
        canonicalName: 'Apple Operations International',
        primaryJurisdiction: 'IE',
        status: 'ACTIVE',
        entityKind: EntityKind.corporate,
      );
      final graph = OwnershipGraphDto(
        focusEntity: apple,
        asOf: DateTime.utc(2026, 12, 28),
        personCompanies: const [],
        sharedConnections: const [],
        nodes: [apple, ieSub],
        edges: [
          OwnershipEdge(
            sourceEntityId: appleId,
            targetEntityId: ieSubId,
            relationshipType: RelationshipType.parentConsolidating,
            assertionState: AssertionState.verified,
            sourceAssertionId: srcId,
          ),
        ],
        identifiers: const [],
        stakes: const [],
        ubos: const [],
        officers: const [],
        detectedCyclesCount: 0,
        isSandboxData: false,
        provenanceRegistries: const ['gleif', 'us_sec_edgar'],
      );

      final zTheme = ZylvaniThemeData.monoDark();
      await tester.pumpWidget(
        ZylvaniTheme(
          data: zTheme,
          child: MaterialApp(
            theme: zTheme.toMaterialTheme(),
          home: Scaffold(
            body: InteractiveOwnershipGraph(
              graph: graph,
              onSelectNode: (_) {},
            ),
          ),
        ),
      ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jurisdictions:'), findsOneWidget);
      expect(find.text('IE (1)'), findsOneWidget);
      expect(find.text('US (1)'), findsOneWidget);
      expect(find.text('Cycles (0)'), findsOneWidget);

      await tester.tap(find.text('IE (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Clear'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Clear'), findsNothing);
    });
  });
}
