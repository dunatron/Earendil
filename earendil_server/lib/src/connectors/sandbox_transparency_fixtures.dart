/// Clearly-labeled fictional cross-border sandbox fixtures for Earendil.
///
/// Demonstrates the full company-and-people transparency graph across NZ, AU,
/// and UK while waiting for free official API keys:
/// - Multi-hop holding chain: UK TopCo -> AU Holding -> NZ Operating
/// - Diamond multi-path UBO: Claire Bennett owns 40% direct + 60% x 50% indirect = 70%
/// - UK PSC percentage band: Marcus Reid holds 25%-50% on UK TopCo + cross-border directorships
/// - Circular cross-shareholding: Grid Services <-> Fibre Holdings (15% mutual) + 10% upstream cross-hold
/// - Privacy-suppressed natural person co-director ([Suppressed]) with audit logging
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../domain/graph/ownership_graph_engine.dart';
import '../domain/identifiers/identifier_normalizer.dart';
import 'registry_connector.dart';

class SandboxTransparencyFixtures {
  static const String sandboxLicenseId = 'SANDBOX-MOCK';
  static final DateTime observedAt = DateTime.utc(2026, 12, 28, 0, 0, 0);

  // --- Validated Checksum Identifiers ---

  static final NormalizedIdentifier ukTopCoCrn = IdentifierNormalizer.normalize(
    country: 'GB',
    scheme: DomainIdentifierScheme.ukCrn,
    value: '12048811',
  );

  static final NormalizedIdentifier auHoldingAcn = IdentifierNormalizer.normalize(
    country: 'AU',
    scheme: DomainIdentifierScheme.auAcn,
    value: '641208817',
  );

  static final NormalizedIdentifier auHoldingAbn = IdentifierNormalizer.normalize(
    country: 'AU',
    scheme: DomainIdentifierScheme.auAbn,
    value: '18641208817',
  );

  static final NormalizedIdentifier nzOperatingNzbn =
      IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.nzbn,
    value: '9429050112340',
  );

  static final NormalizedIdentifier nzOperatingNzcn =
      IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.nzCompanyNumber,
    value: '8241109',
  );

  static final NormalizedIdentifier nzGridNzbn = IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.nzbn,
    value: '9429050112883',
  );

  static final NormalizedIdentifier nzGridNzcn = IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.nzCompanyNumber,
    value: '8241188',
  );

  static final NormalizedIdentifier auFibreAcn = IdentifierNormalizer.normalize(
    country: 'AU',
    scheme: DomainIdentifierScheme.auAcn,
    value: '641209921',
  );

  static final NormalizedIdentifier auFibreAbn = IdentifierNormalizer.normalize(
    country: 'AU',
    scheme: DomainIdentifierScheme.auAbn,
    value: '87641209921',
  );

  static final NormalizedIdentifier personClaireId =
      IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.other,
    value: 'SANDBOX-PERSON-CLAIRE-BENNETT',
  );

  static final NormalizedIdentifier personMarcusId =
      IdentifierNormalizer.normalize(
    country: 'GB',
    scheme: DomainIdentifierScheme.other,
    value: 'SANDBOX-PERSON-MARCUS-REID',
  );


  static final NormalizedIdentifier personArthurId =
      IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.other,
    value: 'SANDBOX-PERSON-ARTHUR-VANCE',
  );

  static final NormalizedIdentifier personSuppressedId =
      IdentifierNormalizer.normalize(
    country: 'NZ',
    scheme: DomainIdentifierScheme.other,
    value: 'SANDBOX-PERSON-SUPPRESSED-001',
  );

  // --- Entities ---

  static final ConnectorEntityRecord ukTopCo = ConnectorEntityRecord(
    canonicalName: 'Southern Cross Infrastructure Holdings plc',
    entityKind: GraphEntityKind.corporate,
    primaryJurisdiction: 'GB',
    status: 'Active',
    legalForm: 'Public Limited Company (Sandbox)',
    incorporatedAt: DateTime.utc(2016, 4, 12),
    identifiers: [ukTopCoCrn],
  );

  static final ConnectorEntityRecord auHolding = ConnectorEntityRecord(
    canonicalName: 'Southern Cross ANZ Holdings Pty Ltd',
    entityKind: GraphEntityKind.corporate,
    primaryJurisdiction: 'AU',
    status: 'Active',
    legalForm: 'Australian Proprietary Company (Sandbox)',
    incorporatedAt: DateTime.utc(2018, 7, 1),
    identifiers: [auHoldingAcn, auHoldingAbn],
  );

  static final ConnectorEntityRecord nzOperating = ConnectorEntityRecord(
    canonicalName: 'Southern Cross Operating NZ Limited',
    entityKind: GraphEntityKind.corporate,
    primaryJurisdiction: 'NZ',
    status: 'Active',
    legalForm: 'NZ Limited Company (Sandbox)',
    incorporatedAt: DateTime.utc(2019, 10, 15),
    identifiers: [nzOperatingNzbn, nzOperatingNzcn],
  );

  static final ConnectorEntityRecord nzGridServices = ConnectorEntityRecord(
    canonicalName: 'Southern Cross Grid Services Limited',
    entityKind: GraphEntityKind.corporate,
    primaryJurisdiction: 'NZ',
    status: 'Active',
    legalForm: 'NZ Limited Company (Sandbox)',
    incorporatedAt: DateTime.utc(2020, 3, 22),
    identifiers: [nzGridNzbn, nzGridNzcn],
  );

  static final ConnectorEntityRecord auFibreHoldings = ConnectorEntityRecord(
    canonicalName: 'Southern Cross Fibre Holdings Pty Ltd',
    entityKind: GraphEntityKind.corporate,
    primaryJurisdiction: 'AU',
    status: 'Active',
    legalForm: 'Australian Proprietary Company (Sandbox)',
    incorporatedAt: DateTime.utc(2020, 6, 9),
    identifiers: [auFibreAcn, auFibreAbn],
  );

  static final ConnectorEntityRecord personClaire = ConnectorEntityRecord(
    canonicalName: 'Claire Bennett',
    entityKind: GraphEntityKind.naturalPerson,
    primaryJurisdiction: 'NZ',
    status: 'Active',
    legalForm: 'Natural Person (Director & UBO)',
    identifiers: [personClaireId],
  );

  static final ConnectorEntityRecord personMarcus = ConnectorEntityRecord(
    canonicalName: 'Marcus Reid',
    entityKind: GraphEntityKind.naturalPerson,
    primaryJurisdiction: 'GB',
    status: 'Active',
    legalForm: 'Natural Person (UK PSC & Director)',
    identifiers: [personMarcusId],
  );


  static final ConnectorEntityRecord personArthur = ConnectorEntityRecord(
    canonicalName: 'Arthur Vance',
    entityKind: GraphEntityKind.naturalPerson,
    primaryJurisdiction: 'NZ',
    status: 'Active',
    legalForm: 'Natural Person (Former Director & UBO)',
    identifiers: [personArthurId],
  );

  static final ConnectorEntityRecord personSuppressed = ConnectorEntityRecord(
    canonicalName: 'Jordan Ellis',
    entityKind: GraphEntityKind.naturalPerson,
    primaryJurisdiction: 'NZ',
    status: 'Active',
    legalForm: 'Natural Person (Privacy-Suppressed Director)',
    identifiers: [personSuppressedId],
    privacySuppressed: true,
  );

  // --- Relationships partitioned by source registry ---

  static final List<ConnectorRelationshipRecord> ukRelationships = [
    // Marcus Reid holds 25%-50% UK PSC voting & share band on UK TopCo.
    ConnectorRelationshipRecord(
      sourceEntityName: personMarcus.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personMarcusId,
      targetIdentifier: ukTopCoCrn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 25.0,
      sharePctMax: 50.0,
      votingPctMin: 25.0,
      votingPctMax: 50.0,
      controlBasis: 'UK PSC: ownership-of-shares-25-to-50-percent',
      validFrom: DateTime.utc(2016, 4, 12),
    ),
    // Marcus Reid is Director of UK TopCo.
    ConnectorRelationshipRecord(
      sourceEntityName: personMarcus.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personMarcusId,
      targetIdentifier: ukTopCoCrn,
      relationshipType: GraphRelationshipType.officerDirector,
      controlBasis: 'Director (UK Companies House)',
      validFrom: DateTime.utc(2016, 4, 12),
    ),
  ];

  static final List<ConnectorRelationshipRecord> auRelationships = [
    // UK TopCo owns 40% of AU Holding.
    ConnectorRelationshipRecord(
      sourceEntityName: ukTopCo.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: ukTopCoCrn,
      targetIdentifier: auHoldingAcn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 40.0,
      sharePctMax: 40.0,
      controlBasis: 'Ordinary shares (AU ASIC/ABR Sandbox)',
      validFrom: DateTime.utc(2018, 7, 1),
    ),
    // Claire Bennett owns 60% of AU Holding (diamond upper arm).
    ConnectorRelationshipRecord(
      sourceEntityName: personClaire.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personClaireId,
      targetIdentifier: auHoldingAcn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 60.0,
      sharePctMax: 60.0,
      controlBasis: 'Ordinary shares (AU Sandbox)',
      validFrom: DateTime.utc(2018, 7, 1),
    ),
    // Claire Bennett is Director of AU Holding.
    ConnectorRelationshipRecord(
      sourceEntityName: personClaire.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personClaireId,
      targetIdentifier: auHoldingAcn,
      relationshipType: GraphRelationshipType.officerDirector,
      controlBasis: 'Director (AU Sandbox)',
      validFrom: DateTime.utc(2018, 7, 1),
    ),
    // Marcus Reid is cross-border Director of AU Holding (co-director with Claire).
    ConnectorRelationshipRecord(
      sourceEntityName: personMarcus.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personMarcusId,
      targetIdentifier: auHoldingAcn,
      relationshipType: GraphRelationshipType.officerDirector,
      controlBasis: 'Non-Executive Director (Cross-Border AU/UK)',
      validFrom: DateTime.utc(2019, 2, 1),
    ),
    // NZ Operating owns 85% of AU Fibre Holdings.
    ConnectorRelationshipRecord(
      sourceEntityName: nzOperating.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: nzOperatingNzbn,
      targetIdentifier: auFibreAcn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 85.0,
      sharePctMax: 85.0,
      controlBasis: 'Subsidiary shareholding (AU Sandbox)',
      validFrom: DateTime.utc(2020, 6, 9),
    ),
    // Sibling circular cross-holding arm 1: NZ Grid Services owns 15% of AU Fibre Holdings.
    ConnectorRelationshipRecord(
      sourceEntityName: nzGridServices.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: nzGridNzbn,
      targetIdentifier: auFibreAcn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 15.0,
      sharePctMax: 15.0,
      controlBasis: 'Cross-shareholding (Circular Group Structure)',
      validFrom: DateTime.utc(2021, 1, 15),
    ),
  ];

  static final List<ConnectorRelationshipRecord> nzRelationships = [
    // AU Holding owns 50% of NZ Operating (diamond indirect path: 60% x 50% = 30%).
    ConnectorRelationshipRecord(
      sourceEntityName: auHolding.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: auHoldingAcn,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 50.0,
      sharePctMax: 50.0,
      controlBasis: 'Shareholding (NZ Companies Register Sandbox)',
      validFrom: DateTime.utc(2019, 10, 15),
    ),
    // Historical (2021-01-01 to 2024-06-30): Arthur Vance held 40% direct stake & MD role
    // on NZ Operating prior to July 2024 transition to Claire Bennett.
    ConnectorRelationshipRecord(
      sourceEntityName: personArthur.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personArthurId,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 40.0,
      sharePctMax: 40.0,
      controlBasis: 'Historical direct shareholding (exited 2024-06-30)',
      validFrom: DateTime.utc(2021, 1, 1),
      validTo: DateTime.utc(2024, 6, 30),
    ),
    ConnectorRelationshipRecord(
      sourceEntityName: personArthur.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personArthurId,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.officerDirector,
      controlBasis: 'Managing Director (2021–2024, NZ Sandbox)',
      validFrom: DateTime.utc(2021, 1, 1),
      validTo: DateTime.utc(2024, 6, 30),
    ),
    // Claire Bennett acquired 40% directly of NZ Operating on 2024-07-01 (total = 40% + 30% = 70% UBO!).
    ConnectorRelationshipRecord(
      sourceEntityName: personClaire.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personClaireId,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 40.0,
      sharePctMax: 40.0,
      controlBasis: 'Direct shareholding (acquired 2024-07-01, NZ Sandbox)',
      validFrom: DateTime.utc(2024, 7, 1),
    ),
    // NZ Grid Services holds 10% cross-stake in NZ Operating (surfaces cycle right on NZ Operating!).
    ConnectorRelationshipRecord(
      sourceEntityName: nzGridServices.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: nzGridNzbn,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 10.0,
      sharePctMax: 10.0,
      controlBasis: 'Treasury cross-shareholding (Circular Group Structure)',
      validFrom: DateTime.utc(2023, 1, 15),
    ),
    // Claire Bennett became Managing Director of NZ Operating on 2024-07-01.
    ConnectorRelationshipRecord(
      sourceEntityName: personClaire.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personClaireId,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.officerDirector,
      controlBasis: 'Managing Director (appointed 2024-07-01, NZ Sandbox)',
      validFrom: DateTime.utc(2024, 7, 1),
    ),
    // Privacy-suppressed natural person co-director of NZ Operating.
    ConnectorRelationshipRecord(
      sourceEntityName: personSuppressed.canonicalName,
      sourceEntityKind: GraphEntityKind.naturalPerson,
      sourceIdentifier: personSuppressedId,
      targetIdentifier: nzOperatingNzbn,
      relationshipType: GraphRelationshipType.officerDirector,
      controlBasis: 'Director — Statutory Privacy Suppression Applied',
      validFrom: DateTime.utc(2021, 5, 1),
    ),
    // NZ Operating owns 85% of NZ Grid Services.
    ConnectorRelationshipRecord(
      sourceEntityName: nzOperating.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: nzOperatingNzbn,
      targetIdentifier: nzGridNzbn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 85.0,
      sharePctMax: 85.0,
      controlBasis: 'Subsidiary shareholding (NZ Sandbox)',
      validFrom: DateTime.utc(2020, 3, 22),
    ),
    // Sibling circular cross-holding arm 2: AU Fibre Holdings owns 15% of NZ Grid Services.
    ConnectorRelationshipRecord(
      sourceEntityName: auFibreHoldings.canonicalName,
      sourceEntityKind: GraphEntityKind.corporate,
      sourceIdentifier: auFibreAcn,
      targetIdentifier: nzGridNzbn,
      relationshipType: GraphRelationshipType.shareholding,
      sharePctMin: 15.0,
      sharePctMax: 15.0,
      controlBasis: 'Cross-shareholding (Circular Group Structure)',
      validFrom: DateTime.utc(2021, 1, 15),
    ),
  ];

  static List<ConnectorEntityRecord> get ukEntities => [ukTopCo, personMarcus];

  static List<ConnectorEntityRecord> get auEntities => [
        auHolding,
        auFibreHoldings,
      ];

  static List<ConnectorEntityRecord> get nzEntities => [
        nzOperating,
        nzGridServices,
        personClaire,
        personArthur,
        personSuppressed,
      ];

  static List<ConnectorEntityRecord> get allEntities => [
        ...ukEntities,
        ...auEntities,
        ...nzEntities,
      ];

  static List<NormalizedIdentifier> get allIdentifiers => [
        ukTopCoCrn,
        auHoldingAcn,
        auHoldingAbn,
        nzOperatingNzbn,
        nzOperatingNzcn,
        nzGridNzbn,
        nzGridNzcn,
        auFibreAcn,
        auFibreAbn,
        personClaireId,
        personMarcusId,
        personArthurId,
        personSuppressedId,
      ];

  /// Returns deterministic fetch results ordered so all entities exist before cross-border edges.
  static List<ConnectorFetchResult> buildSeedFetchResults() {
    return [
      buildFetchResult(
        sourceRegistry: 'uk_ch_mock',
        sourceUrl: 'sandbox://uk_companies_house/southern-cross-group',
        entities: ukEntities,
        relationships: ukRelationships,
      ),
      buildFetchResult(
        sourceRegistry: 'au_abr_mock',
        sourceUrl: 'sandbox://au_abr/southern-cross-group',
        entities: auEntities,
        relationships: const [],
      ),
      buildFetchResult(
        sourceRegistry: 'nz_mbie_mock',
        sourceUrl: 'sandbox://nz_mbie/southern-cross-group',
        entities: nzEntities,
        relationships: nzRelationships,
      ),
      // Second pass for AU relationships once NZ Operating & NZ Grid Services exist.
      buildFetchResult(
        sourceRegistry: 'au_abr_mock',
        sourceUrl: 'sandbox://au_abr/southern-cross-group/relationships',
        entities: const [],
        relationships: auRelationships,
      ),
    ];
  }

  static ConnectorFetchResult buildFetchResult({
    required String sourceRegistry,
    required String sourceUrl,
    List<ConnectorEntityRecord> entities = const [],
    List<ConnectorRelationshipRecord> relationships = const [],
  }) {
    final payload = jsonEncode({
      'mode': 'SANDBOX_MOCK',
      'sourceRegistry': sourceRegistry,
      'sourceUrl': sourceUrl,
      'entityCount': entities.length,
      'relationshipCount': relationships.length,
      'entities': entities
          .map(
            (e) => {
              'name': e.privacySuppressed ? '[Suppressed]' : e.canonicalName,
              'jurisdiction': e.primaryJurisdiction,
              'kind': e.entityKind.name,
              'identifiers': e.identifiers.map((i) => i.canonicalKey).toList(),
            },
          )
          .toList(),
    });
    return ConnectorFetchResult(
      sourceRegistry: sourceRegistry,
      sourceUrl: sourceUrl,
      licenseId: sandboxLicenseId,
      observedAt: observedAt,
      rawPayloadJson: payload,
      payloadSha256: sha256.convert(utf8.encode(payload)).toString(),
      entities: entities,
      relationships: relationships,
    );
  }
}
