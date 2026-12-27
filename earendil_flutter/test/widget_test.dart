import 'package:earendil/main.dart';
import 'package:earendil/widgets/interactive_ownership_graph.dart';
import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

void main() {
  testWidgets('Earendil explorer renders search, chips, and graph mode toggle', (
    tester,
  ) async {
    await tester.pumpWidget(const EarendilApp(disableAutoLoad: true));
    await tester.pumpAndSettle();

    expect(find.text('Earendil'), findsOneWidget);
    expect(find.text('Visual Graph'), findsOneWidget);
    expect(find.text('Structured List'), findsOneWidget);
    expect(find.text('Southern Cross'), findsOneWidget);
    expect(find.text('Claire Bennett'), findsOneWidget);
    expect(find.text('Fonterra'), findsOneWidget);
  });

  testWidgets('InteractiveOwnershipGraph renders nodes, UBO tag, and cycle legend', (
    tester,
  ) async {
    final focusId = UuidValue.fromString('01950000-0000-7000-8000-000000000001');
    final personId = UuidValue.fromString('01950000-0000-7000-8000-000000000002');
    final assertionId = UuidValue.fromString('01950000-0000-7000-8000-000000000099');

    final company = CanonicalEntity(
      id: focusId,
      canonicalName: 'Southern Cross Operating NZ Limited',
      primaryJurisdiction: 'NZ',
      status: 'Active',
      entityKind: EntityKind.corporate,
      privacySuppressed: false,
      createdAt: DateTime.utc(2026, 12, 28),
      updatedAt: DateTime.utc(2026, 12, 28),
    );
    final person = CanonicalEntity(
      id: personId,
      canonicalName: 'Claire Bennett',
      primaryJurisdiction: 'NZ',
      status: 'Active',
      entityKind: EntityKind.naturalPerson,
      privacySuppressed: false,
      createdAt: DateTime.utc(2026, 12, 28),
      updatedAt: DateTime.utc(2026, 12, 28),
    );

    final graph = OwnershipGraphDto(
      focusEntity: company,
      nodes: [company, person],
      identifiers: [
        EntityIdentifier(
          entityId: focusId,
          country: 'NZ',
          scheme: IdentifierScheme.nzbn,
          value: '9429050112340',
          status: 'Active',
          isPrimary: true,
          sourceAssertionId: assertionId,
        ),
      ],
      edges: [
        OwnershipEdge(
          sourceEntityId: personId,
          targetEntityId: focusId,
          relationshipType: RelationshipType.shareholding,
          sharePctMin: 70,
          sharePctMax: 70,
          assertionState: AssertionState.verified,
          sourceAssertionId: assertionId,
        ),
      ],
      stakes: [
        OwnershipStakeDto(
          ownerId: personId,
          ownerName: 'Claire Bennett',
          ownerKind: EntityKind.naturalPerson,
          effectiveMinPct: 70,
          effectiveMaxPct: 70,
          isUbo: true,
          isConfirmedUbo: true,
          isTerminalOwner: true,
          pathCount: 2,
        ),
      ],
      ubos: [
        OwnershipStakeDto(
          ownerId: personId,
          ownerName: 'Claire Bennett',
          ownerKind: EntityKind.naturalPerson,
          effectiveMinPct: 70,
          effectiveMaxPct: 70,
          isUbo: true,
          isConfirmedUbo: true,
          isTerminalOwner: true,
          pathCount: 2,
        ),
      ],
      officers: const [],
      personCompanies: const [],
      sharedConnections: const [],
      detectedCyclesCount: 1,
      isSandboxData: true,
      provenanceRegistries: const ['nz_mbie_mock'],
      asOf: DateTime.utc(2026, 12, 28),
    );

    UuidValue? tapped;
    final zTheme = ZylvaniThemeData.monoDark();
    await tester.pumpWidget(
      ZylvaniTheme(
        data: zTheme,
        child: MaterialApp(
          theme: zTheme.toMaterialTheme(),
          home: Scaffold(
            body: InteractiveOwnershipGraph(
              graph: graph,
              onSelectNode: (id) => tapped = id,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Southern Cross Operating NZ Limited'), findsOneWidget);
    expect(find.text('Claire Bennett'), findsOneWidget);
    expect(find.text('UBO 70%'), findsOneWidget);
    expect(find.text('Cycle (1)'), findsOneWidget);

    await tester.tap(find.text('Claire Bennett'));
    await tester.pump();
    expect(tapped, equals(personId));
  });
}
