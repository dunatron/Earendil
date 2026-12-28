import 'package:earendil/services/transparency_risk_analyzer.dart';
import 'package:earendil_client/earendil_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 4, 30);

  CanonicalEntity makeEntity(
    String id,
    String name,
    String jurisdiction, {
    EntityKind kind = EntityKind.corporate,
  }) =>
      CanonicalEntity(
        id: UuidValue.fromString(id),
        canonicalName: name,
        entityKind: kind,
        primaryJurisdiction: jurisdiction,
        status: 'ACTIVE',
        privacySuppressed: false,
        createdAt: now,
        updatedAt: now,
      );

  SourceAssertion makeAssertion(String registry) => SourceAssertion(
        sourceRegistry: registry,
        sourceUrl: 'https://example.org',
        payloadSha256: 'abc123',
        rawPayloadJson: '{}',
        licenseId: 'US-PUBLIC-DOMAIN',
        observedAt: now,
      );

  group('TransparencyRiskAnalyzer', () {
    test('rates multi-registry company with upstream owner & officers as High and flags conduit jurisdictions', () {
      const focusId = '01950000-0000-7000-8000-000000000001';
      const ownerId = '01950000-0000-7000-8000-000000000002';
      const subId = '01950000-0000-7000-8000-000000000003';
      const officerId = '01950000-0000-7000-8000-000000000004';

      final focus = makeEntity(focusId, 'Apple Inc.', 'US');
      final owner = makeEntity(ownerId, 'Vanguard Capital Management', 'US');
      final sub = makeEntity(subId, 'Apple Operations International', 'IE');
      final officer = makeEntity(
        officerId,
        'Jennifer Newstead',
        'US',
        kind: EntityKind.naturalPerson,
      );

      final dossier = EntityDossierDto(
        entity: focus,
        identifiers: const [],
        assertions: [
          makeAssertion('us_sec_edgar'),
          makeAssertion('gleif'),
        ],
        incomingEdges: const [],
        outgoingEdges: const [],
        relatedEntities: [owner, sub, officer],
      );

      final graph = OwnershipGraphDto(
        focusEntity: focus,
        asOf: now,
        nodes: [focus, owner, sub, officer],
        identifiers: const [],
        edges: [
          OwnershipEdge(
            sourceEntityId: UuidValue.fromString(ownerId),
            targetEntityId: UuidValue.fromString(focusId),
            relationshipType: RelationshipType.shareholding,
            sharePctMin: 7.48,
            sharePctMax: 7.48,
            sourceAssertionId: UuidValue.fromString(focusId),
            assertionState: AssertionState.verified,
          ),
        ],
        stakes: [
          OwnershipStakeDto(
            ownerId: UuidValue.fromString(ownerId),
            ownerName: 'Vanguard Capital Management',
            ownerKind: EntityKind.corporate,
            effectiveMinPct: 7.48,
            effectiveMaxPct: 7.48,
            isUbo: false,
            isConfirmedUbo: false,
            isTerminalOwner: true,
            pathCount: 1,
          ),
        ],
        ubos: const [],
        officers: [
          OfficerAppointmentDto(
            officerId: UuidValue.fromString(officerId),
            officerName: 'Jennifer Newstead',
            officerKind: EntityKind.naturalPerson,
            companyId: UuidValue.fromString(focusId),
            companyName: 'Apple Inc.',
            roleBasis: 'SVP, General Counsel & Secretary (SEC Form 4)',
          ),
        ],
        personCompanies: const [],
        sharedConnections: const [],
        detectedCyclesCount: 0,
        isSandboxData: false,
        provenanceRegistries: const ['us_sec_edgar', 'gleif'],
      );

      final report = TransparencyRiskAnalyzer.analyze(
        dossier: dossier,
        graph: graph,
      );

      expect(report.rating, equals(TransparencyRating.high));
      expect(report.distinctJurisdictions, equals(['IE', 'US']));
      expect(report.offshoreConduitJurisdictions, equals(['IE']));
      expect(report.offshoreNodeCount, equals(1));
      expect(report.upstreamOwnerCount, equals(1));
      expect(report.officerCount, equals(1));
      expect(report.sourceRegistryCount, equals(2));
      expect(
        report.signals.any((s) => s.label.contains('Conduit / Offshore: IE')),
        isTrue,
      );
    });

    test('downgrades rating and emits caution signal when circular ownership loops exist', () {
      const focusId = '01950000-0000-7000-8000-000000000010';
      final focus = makeEntity(focusId, 'Loop Holdings Ltd', 'KY');

      final dossier = EntityDossierDto(
        entity: focus,
        identifiers: const [],
        assertions: [makeAssertion('gleif')],
        incomingEdges: const [],
        outgoingEdges: const [],
        relatedEntities: const [],
      );

      final graph = OwnershipGraphDto(
        focusEntity: focus,
        asOf: now,
        nodes: [focus],
        identifiers: const [],
        edges: const [],
        stakes: const [],
        ubos: const [],
        officers: const [],
        personCompanies: const [],
        sharedConnections: const [],
        detectedCyclesCount: 2,
        isSandboxData: false,
        provenanceRegistries: const ['gleif'],
      );

      final report = TransparencyRiskAnalyzer.analyze(
        dossier: dossier,
        graph: graph,
      );

      expect(report.rating, equals(TransparencyRating.limited));
      expect(report.offshoreConduitJurisdictions, equals(['KY']));
      expect(
        report.signals.any(
          (s) =>
              s.tone == TransparencySignalTone.caution &&
              s.label.contains('2 Circular Loops'),
        ),
        isTrue,
      );
    });
  });
}
