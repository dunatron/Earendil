/// Sample cross-border ANZ + UK + Global GLEIF preview dataset for Milestone 0.
///
/// Replaced by live zero-cost official open registry connectors in Milestone 1
/// (GLEIF LEI, NZ MBIE, AU ABR/ASIC, UK Companies House).
library;

enum PreviewEntityKind { corporate, naturalPerson }

class PreviewIdentifier {
  const PreviewIdentifier({
    required this.country,
    required this.scheme,
    required this.value,
    required this.registry,
    required this.licenseId,
    required this.assertionSha256Prefix,
  });

  final String country;
  final String scheme;
  final String value;
  final String registry;
  final String licenseId;
  final String assertionSha256Prefix;
}

class PreviewEdge {
  const PreviewEdge({
    required this.sourceId,
    required this.targetId,
    required this.relationshipLabel,
    required this.isDirectorRole,
    required this.sourceRegistry,
    this.sharePctMin,
    this.sharePctMax,
    this.isUbo = false,
  });

  final String sourceId;
  final String targetId;
  final String relationshipLabel;
  final bool isDirectorRole;
  final String sourceRegistry;
  final double? sharePctMin;
  final double? sharePctMax;
  final bool isUbo;

  String get stakeLabel {
    if (isDirectorRole) return relationshipLabel;
    if (sharePctMin == null && sharePctMax == null) return relationshipLabel;
    if (sharePctMin == sharePctMax) {
      return '${sharePctMax!.toStringAsFixed(0)}% $relationshipLabel';
    }
    return '${sharePctMin!.toStringAsFixed(0)}–${sharePctMax!.toStringAsFixed(0)}% $relationshipLabel';
  }
}

class PreviewEntity {
  const PreviewEntity({
    required this.id,
    required this.canonicalName,
    required this.kind,
    required this.jurisdiction,
    required this.status,
    required this.identifiers,
    this.legalForm,
    this.privacySuppressed = false,
  });

  final String id;
  final String canonicalName;
  final PreviewEntityKind kind;
  final String jurisdiction;
  final String status;
  final String? legalForm;
  final bool privacySuppressed;
  final List<PreviewIdentifier> identifiers;

  String get displayName => privacySuppressed ? '[Suppressed]' : canonicalName;
}

const samplePreviewEntities = <PreviewEntity>[
  PreviewEntity(
    id: 'co-aotearoa',
    canonicalName: 'Aotearoa Holdings Limited',
    kind: PreviewEntityKind.corporate,
    jurisdiction: 'NZ',
    status: 'Registered',
    legalForm: 'NZ Limited Company',
    identifiers: [
      PreviewIdentifier(
        country: 'NZ',
        scheme: 'NZBN',
        value: '9429000000000',
        registry: 'NZ MBIE NZBN Register',
        licenseId: 'CC-BY-4.0',
        assertionSha256Prefix: '8f4e2a1c',
      ),
      PreviewIdentifier(
        country: 'NZ',
        scheme: 'NZCN',
        value: '1234567',
        registry: 'NZ Companies Office',
        licenseId: 'CC-BY-4.0',
        assertionSha256Prefix: '3a9c7d02',
      ),
      PreviewIdentifier(
        country: 'GLOBAL',
        scheme: 'LEI',
        value: '506700GE1G29325QX363',
        registry: 'GLEIF Global LEI Index',
        licenseId: 'CC0-1.0',
        assertionSha256Prefix: 'd10b4e99',
      ),
    ],
  ),
  PreviewEntity(
    id: 'co-tasman',
    canonicalName: 'Tasman Logistics Pty Ltd',
    kind: PreviewEntityKind.corporate,
    jurisdiction: 'AU',
    status: 'Active',
    legalForm: 'Australian Proprietary Company',
    identifiers: [
      PreviewIdentifier(
        country: 'AU',
        scheme: 'ABN',
        value: '51824753556',
        registry: 'AU Australian Business Register',
        licenseId: 'CC-BY-4.0',
        assertionSha256Prefix: 'c71a55e0',
      ),
      PreviewIdentifier(
        country: 'AU',
        scheme: 'ACN',
        value: '004085616',
        registry: 'ASIC Company Dataset (data.gov.au)',
        licenseId: 'CC-BY-4.0',
        assertionSha256Prefix: '9b22f418',
      ),
    ],
  ),
  PreviewEntity(
    id: 'co-albion',
    canonicalName: 'Albion Maritime UK Ltd',
    kind: PreviewEntityKind.corporate,
    jurisdiction: 'GB',
    status: 'Active',
    legalForm: 'Private Company Limited by Shares',
    identifiers: [
      PreviewIdentifier(
        country: 'GB',
        scheme: 'UK CRN',
        value: '00445790',
        registry: 'UK Companies House',
        licenseId: 'OGL-UK-3.0',
        assertionSha256Prefix: '5e88b01a',
      ),
    ],
  ),
  PreviewEntity(
    id: 'person-elena',
    canonicalName: 'Elena Vance',
    kind: PreviewEntityKind.naturalPerson,
    jurisdiction: 'NZ',
    status: 'Active Officer & UBO',
    legalForm: 'Natural Person',
    identifiers: [
      PreviewIdentifier(
        country: 'NZ',
        scheme: 'NZCN',
        value: 'DIR-NZ-4481',
        registry: 'NZ Companies Office (Public Director Role)',
        licenseId: 'CC-BY-4.0',
        assertionSha256Prefix: '71fa33b2',
      ),
      PreviewIdentifier(
        country: 'GB',
        scheme: 'UK CRN',
        value: 'PSC-GB-9021',
        registry: 'UK Companies House (PSC Register)',
        licenseId: 'OGL-UK-3.0',
        assertionSha256Prefix: '44cd89e1',
      ),
    ],
  ),
  PreviewEntity(
    id: 'person-protected',
    canonicalName: 'Protected Officer',
    kind: PreviewEntityKind.naturalPerson,
    jurisdiction: 'GB',
    status: 'Legally Suppressed',
    legalForm: 'Natural Person',
    privacySuppressed: true,
    identifiers: [
      PreviewIdentifier(
        country: 'GB',
        scheme: 'UK CRN',
        value: 'PSC-REDACTED',
        registry: 'UK Companies House (Section 790ZG Suppression)',
        licenseId: 'OGL-UK-3.0',
        assertionSha256Prefix: '00ff19a4',
      ),
    ],
  ),
];

const samplePreviewEdges = <PreviewEdge>[
  PreviewEdge(
    sourceId: 'person-elena',
    targetId: 'co-aotearoa',
    relationshipLabel: 'Shareholding (UBO)',
    isDirectorRole: false,
    sourceRegistry: 'NZ Companies Office',
    sharePctMin: 60,
    sharePctMax: 60,
    isUbo: true,
  ),
  PreviewEdge(
    sourceId: 'person-elena',
    targetId: 'co-aotearoa',
    relationshipLabel: 'Director',
    isDirectorRole: true,
    sourceRegistry: 'NZ Companies Office',
  ),
  PreviewEdge(
    sourceId: 'co-aotearoa',
    targetId: 'co-tasman',
    relationshipLabel: 'Parent Subsidiary (GLEIF L2)',
    isDirectorRole: false,
    sourceRegistry: 'GLEIF Level 2',
    sharePctMin: 50,
    sharePctMax: 50,
    isUbo: true,
  ),
  PreviewEdge(
    sourceId: 'co-albion',
    targetId: 'co-tasman',
    relationshipLabel: 'Shareholding',
    isDirectorRole: false,
    sourceRegistry: 'GLEIF Level 2',
    sharePctMin: 50,
    sharePctMax: 50,
    isUbo: true,
  ),
  PreviewEdge(
    sourceId: 'person-elena',
    targetId: 'co-albion',
    relationshipLabel: 'PSC Ownership Band (UBO)',
    isDirectorRole: false,
    sourceRegistry: 'UK Companies House PSC',
    sharePctMin: 25,
    sharePctMax: 50,
    isUbo: true,
  ),
  PreviewEdge(
    sourceId: 'person-protected',
    targetId: 'co-albion',
    relationshipLabel: 'Director',
    isDirectorRole: true,
    sourceRegistry: 'UK Companies House',
  ),
];
