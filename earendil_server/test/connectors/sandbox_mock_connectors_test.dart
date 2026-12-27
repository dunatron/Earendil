import 'package:earendil_server/src/connectors/env_gated_connectors.dart';
import 'package:earendil_server/src/connectors/sandbox_transparency_fixtures.dart';
import 'package:earendil_server/src/domain/graph/ownership_graph_engine.dart';
import 'package:test/test.dart';

void main() {
  group('EarendilConnectorRegistry swappable factory', () {
    test('uses Sandbox Mock adapters when env vars are unset', () {
      final registry = EarendilConnectorRegistry.fromEnvironment(
        environment: const {},
      );

      expect(registry.nzMbie, isA<MockNzMbieConnector>());
      expect(registry.auAbr, isA<MockAuAbrConnector>());
      expect(registry.ukCh, isA<MockUkCompaniesHouseConnector>());
      expect(registry.hasAnySandboxMock, isTrue);

      for (final c in registry.swappableConnectors) {
        expect(c.isConfigured, isTrue);
        expect(c.statusLabel, equals('Sandbox Mock'));
        expect(c.licenseId, equals('SANDBOX-MOCK'));
      }
    });

    test('swaps automatically to Live adapters when env vars are set', () {
      final registry = EarendilConnectorRegistry.fromEnvironment(
        environment: const {
          'NZ_MBIE_API_KEY': 'test-nz-key',
          'AU_ABR_GUID': 'test-au-guid',
          'UK_CH_API_KEY': 'test-uk-key',
        },
      );

      expect(registry.nzMbie, isA<NzMbieConnector>());
      expect(registry.auAbr, isA<AuAbrConnector>());
      expect(registry.ukCh, isA<UkCompaniesHouseConnector>());
      expect(registry.hasAnySandboxMock, isFalse);

      for (final c in registry.swappableConnectors) {
        expect(c.isConfigured, isTrue);
        expect(c.statusLabel, equals('Live'));
        expect(c.licenseId, isNot(equals('SANDBOX-MOCK')));
      }
    });

    test('supports mixed live + sandbox configuration per jurisdiction', () {
      final registry = EarendilConnectorRegistry.fromEnvironment(
        environment: const {'UK_CH_API_KEY': 'live-uk-key'},
      );

      expect(registry.ukCh, isA<UkCompaniesHouseConnector>());
      expect(registry.ukCh.statusLabel, equals('Live'));
      expect(registry.nzMbie, isA<MockNzMbieConnector>());
      expect(registry.auAbr, isA<MockAuAbrConnector>());
      expect(registry.hasAnySandboxMock, isTrue);
    });
  });

  group('SandboxTransparencyFixtures checksums & graph analysis', () {
    test('every fixture identifier passes official checksum validation', () {
      for (final id in SandboxTransparencyFixtures.allIdentifiers) {
        expect(
          id.isValid,
          isTrue,
          reason:
              'Expected valid checksum for ${id.canonicalKey}: ${id.validationMessage}',
        );
      }
    });

    test('mock connectors resolve entities by name and identifier', () async {
      const nzMock = MockNzMbieConnector();
      const auMock = MockAuAbrConnector();
      const ukMock = MockUkCompaniesHouseConnector();

      final nzSearch = await nzMock.searchByName(query: 'Claire Bennett');
      expect(nzSearch.licenseId, equals('SANDBOX-MOCK'));
      expect(nzSearch.sourceRegistry, equals('nz_mbie_mock'));
      expect(nzSearch.entities.map((e) => e.canonicalName), contains('Claire Bennett'));

      // Suppressed natural person must not be discoverable by raw name.
      final suppressedSearch = await nzMock.searchByName(query: 'Jordan Ellis');
      expect(suppressedSearch.entities, isEmpty);

      final auLookup = await auMock.lookupByIdentifier(
        SandboxTransparencyFixtures.auHoldingAbn,
      );
      expect(auLookup, isNotNull);
      expect(
        auLookup!.entities.first.canonicalName,
        equals('Southern Cross ANZ Holdings Pty Ltd'),
      );

      final ukLookup = await ukMock.lookupByIdentifier(
        SandboxTransparencyFixtures.ukTopCoCrn,
      );
      expect(ukLookup, isNotNull);
      expect(
        ukLookup!.entities.first.canonicalName,
        equals('Southern Cross Infrastructure Holdings plc'),
      );
    });

    test('computes 70% diamond UBO, UK PSC band, cycles & person network', () {
      final nodes = <String, GraphNode>{};
      for (final e in SandboxTransparencyFixtures.allEntities) {
        final key = e.identifiers.first.canonicalKey;
        nodes[key] = GraphNode(
          id: key,
          name: e.canonicalName,
          kind: e.entityKind,
          jurisdiction: e.primaryJurisdiction,
          privacySuppressed: e.privacySuppressed,
        );
      }

      // Map any secondary identifier back to the entity's primary canonicalKey.
      final keyByAnyId = <String, String>{};
      for (final e in SandboxTransparencyFixtures.allEntities) {
        final primaryKey = e.identifiers.first.canonicalKey;
        for (final id in e.identifiers) {
          keyByAnyId[id.canonicalKey] = primaryKey;
        }
      }

      final allRels = [
        ...SandboxTransparencyFixtures.ukRelationships,
        ...SandboxTransparencyFixtures.auRelationships,
        ...SandboxTransparencyFixtures.nzRelationships,
      ];

      final edges = allRels.map((r) {
        final src = keyByAnyId[r.sourceIdentifier!.canonicalKey]!;
        final dst = keyByAnyId[r.targetIdentifier.canonicalKey]!;
        return GraphEdge(
          sourceId: src,
          targetId: dst,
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

      final nzOpKey = SandboxTransparencyFixtures.nzOperatingNzbn.canonicalKey;
      final ukTopKey = SandboxTransparencyFixtures.ukTopCoCrn.canonicalKey;
      final claireKey = SandboxTransparencyFixtures.personClaireId.canonicalKey;
      final marcusKey = SandboxTransparencyFixtures.personMarcusId.canonicalKey;
      final suppressedKey =
          SandboxTransparencyFixtures.personSuppressedId.canonicalKey;

      // 1. Company-centric analysis on NZ Operating:
      final nzAnalysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: nzOpKey,
        nodes: nodes,
        edges: edges,
      );

      final claireStake =
          nzAnalysis.stakes.firstWhere((s) => s.ownerId == claireKey);
      expect(claireStake.effectiveMinPct, closeTo(70.0, 0.01));
      expect(claireStake.effectiveMaxPct, closeTo(70.0, 0.01));
      expect(claireStake.paths.length, equals(2));
      expect(claireStake.isUbo, isTrue);
      expect(claireStake.isConfirmedUbo, isTrue);

      final marcusStake =
          nzAnalysis.stakes.firstWhere((s) => s.ownerId == marcusKey);
      expect(marcusStake.effectiveMinPct, closeTo(5.0, 0.01));
      expect(marcusStake.effectiveMaxPct, closeTo(10.0, 0.01));

      // Circular cross-shareholding detected!
      expect(nzAnalysis.detectedCycles, isNotEmpty);

      // Privacy-suppressed officer redacted to [Suppressed].
      final suppressedOfficer =
          nzAnalysis.officers.firstWhere((o) => o.officerId == suppressedKey);
      expect(suppressedOfficer.officerName, equals('[Suppressed]'));

      // 2. UK TopCo PSC band:
      final ukAnalysis = OwnershipGraphEngine.analyzeCompanyOwnership(
        targetEntityId: ukTopKey,
        nodes: nodes,
        edges: edges,
      );
      final marcusUk =
          ukAnalysis.stakes.firstWhere((s) => s.ownerId == marcusKey);
      expect(marcusUk.effectiveMinPct, closeTo(25.0, 0.01));
      expect(marcusUk.effectiveMaxPct, closeTo(50.0, 0.01));
      expect(marcusUk.isConfirmedUbo, isTrue);

      // 3. Person-centric analysis on Claire Bennett:
      final claireNetwork = OwnershipGraphEngine.analyzePersonNetwork(
        personEntityId: claireKey,
        nodes: nodes,
        edges: edges,
      );
      expect(claireNetwork.companies.length, greaterThanOrEqualTo(2));
      final nzLink = claireNetwork.companies
          .firstWhere((c) => c.companyId == nzOpKey);
      expect(nzLink.effectiveMaxPct, closeTo(70.0, 0.01));
      expect(nzLink.isUbo, isTrue);
      expect(nzLink.isDirectorOrOfficer, isTrue);

      // Co-directors include Marcus Reid and [Suppressed].
      final coNames =
          claireNetwork.sharedConnections.map((c) => c.otherEntityName).toSet();
      expect(coNames, contains('Marcus Reid'));
      expect(coNames, contains('[Suppressed]'));
      expect(coNames, isNot(contains('Jordan Ellis')));
    });
  });
}
