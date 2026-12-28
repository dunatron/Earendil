import 'package:earendil_client/earendil_client.dart';

/// Qualitative factual transparency coverage rating for a loaded graph.
///
/// Reflects observable registry corroboration and structural disclosures rather
/// than a speculative or fabricated numeric risk score.
enum TransparencyRating {
  high,
  moderate,
  limited,
}

enum TransparencySignalTone {
  positive,
  neutral,
  caution,
}

class TransparencySignal {
  const TransparencySignal({
    required this.label,
    required this.detail,
    required this.tone,
  });

  final String label;
  final String detail;
  final TransparencySignalTone tone;
}

class TransparencyRiskReport {
  const TransparencyRiskReport({
    required this.rating,
    required this.ratingLabel,
    required this.summary,
    required this.distinctJurisdictions,
    required this.offshoreConduitJurisdictions,
    required this.offshoreNodeCount,
    required this.upstreamOwnerCount,
    required this.uboCount,
    required this.officerCount,
    required this.cycleCount,
    required this.sourceRegistries,
    required this.signals,
  });

  final TransparencyRating rating;
  final String ratingLabel;
  final String summary;
  final List<String> distinctJurisdictions;
  final List<String> offshoreConduitJurisdictions;
  final int offshoreNodeCount;
  final int upstreamOwnerCount;
  final int uboCount;
  final int officerCount;
  final int cycleCount;
  final List<String> sourceRegistries;
  final List<TransparencySignal> signals;

  int get sourceRegistryCount => sourceRegistries.length;
}

/// Pure-domain structural transparency & cross-border risk indicator analyzer.
///
/// Operates synchronously on any loaded [OwnershipGraphDto] + [EntityDossierDto]
/// (including historical `asOf` snapshots) with zero network round-trips.
class TransparencyRiskAnalyzer {
  /// Well-known international low-tax, offshore, or corporate conduit
  /// jurisdictions flagged for factual cross-border structure visibility.
  static const Set<String> offshoreConduitCodes = {
    'KY', // Cayman Islands
    'VG', // British Virgin Islands
    'BM', // Bermuda
    'JE', // Jersey
    'GG', // Guernsey
    'IM', // Isle of Man
    'LU', // Luxembourg
    'IE', // Ireland
    'SG', // Singapore
    'NL', // Netherlands
    'CH', // Switzerland
    'PA', // Panama
    'MT', // Malta
    'CY', // Cyprus
    'HK', // Hong Kong
    'AE', // United Arab Emirates
    'MU', // Mauritius
    'BZ', // Belize
    'SC', // Seychelles
  };

  static TransparencyRiskReport analyze({
    required EntityDossierDto dossier,
    required OwnershipGraphDto graph,
  }) {
    final isPerson = dossier.entity.entityKind == EntityKind.naturalPerson;

    // 1. Cross-border jurisdiction footprint across all graph nodes.
    final jurisdictions = <String>{};
    final conduitCodes = <String>{};
    var offshoreNodeCount = 0;

    for (final node in graph.nodes) {
      final code = node.primaryJurisdiction.trim().toUpperCase();
      if (code.isEmpty || code == 'UNKNOWN' || code == 'GLOBAL') continue;
      jurisdictions.add(code);
      if (offshoreConduitCodes.contains(code)) {
        conduitCodes.add(code);
        offshoreNodeCount++;
      }
    }
    final sortedJurisdictions = jurisdictions.toList()..sort();
    final sortedConduits = conduitCodes.toList()..sort();

    // 2. Ownership & governance coverage.
    final upstreamOwnerIds = <String>{
      for (final s in graph.stakes) s.ownerId.toString(),
      for (final u in graph.ubos) u.ownerId.toString(),
    };
    final focusId = graph.focusEntity.id?.toString();
    for (final edge in graph.edges) {
      if (edge.targetEntityId.toString() == focusId &&
          edge.relationshipType != RelationshipType.officerDirector) {
        upstreamOwnerIds.add(edge.sourceEntityId.toString());
      }
    }
    final upstreamOwnerCount = upstreamOwnerIds.length;
    final uboCount = graph.ubos.length;
    final officerCount =
        isPerson ? graph.personCompanies.length : graph.officers.length;
    final cycleCount = graph.detectedCyclesCount;

    // 3. Multi-registry corroboration from verified source assertions.
    final registries = <String>{};
    for (final a in dossier.assertions) {
      final reg = a.sourceRegistry.trim();
      if (reg.isNotEmpty) registries.add(reg);
    }
    final sortedRegistries = registries.toList()..sort();
    final nonSandboxRegistries = sortedRegistries
        .where((r) => !r.toLowerCase().contains('sandbox'))
        .toList();
    final liveRegCount = nonSandboxRegistries.length;

    // 4. Build factual, non-alarmist signal chips.
    final signals = <TransparencySignal>[];

    if (sortedJurisdictions.isNotEmpty) {
      signals.add(
        TransparencySignal(
          label:
              '${sortedJurisdictions.length} Jurisdiction${sortedJurisdictions.length == 1 ? '' : 's'}',
          detail: sortedJurisdictions.length <= 6
              ? sortedJurisdictions.join(' · ')
              : '${sortedJurisdictions.take(6).join(' · ')} +${sortedJurisdictions.length - 6}',
          tone: sortedJurisdictions.length > 1
              ? TransparencySignalTone.neutral
              : TransparencySignalTone.positive,
        ),
      );
    }

    if (sortedConduits.isNotEmpty) {
      signals.add(
        TransparencySignal(
          label:
              'Conduit / Offshore: ${sortedConduits.join(', ')} ($offshoreNodeCount)',
          detail:
              '$offshoreNodeCount connected entit${offshoreNodeCount == 1 ? 'y' : 'ies'} domiciled in cross-border conduit or low-tax jurisdictions',
          tone: TransparencySignalTone.caution,
        ),
      );
    }

    if (!isPerson) {
      if (upstreamOwnerCount > 0) {
        final uboPart = uboCount > 0 ? ' · $uboCount UBO ≥25%' : '';
        signals.add(
          TransparencySignal(
            label:
                '$upstreamOwnerCount Upstream Owner${upstreamOwnerCount == 1 ? '' : 's'}$uboPart',
            detail:
                'Resolved parent, institutional 5%+ holder, or beneficial ownership links above focus entity',
            tone: TransparencySignalTone.positive,
          ),
        );
      } else {
        signals.add(
          const TransparencySignal(
            label: 'No Upstream Owner Filed',
            detail:
                'No ≥5% beneficial owner or parent entity resolved in active official feeds',
            tone: TransparencySignalTone.neutral,
          ),
        );
      }

      if (officerCount > 0) {
        signals.add(
          TransparencySignal(
            label:
                '$officerCount Officer${officerCount == 1 ? '' : 's'} / Director${officerCount == 1 ? '' : 's'}',
            detail: 'Natural-person governance appointments resolved from official filings',
            tone: TransparencySignalTone.positive,
          ),
        );
      }
    } else {
      signals.add(
        TransparencySignal(
          label:
              '$officerCount Linked Compan${officerCount == 1 ? 'y' : 'ies'}',
          detail: 'Corporate governance or shareholding roles resolved for this person',
          tone: officerCount > 0
              ? TransparencySignalTone.positive
              : TransparencySignalTone.neutral,
        ),
      );
    }

    if (cycleCount > 0) {
      signals.add(
        TransparencySignal(
          label: '$cycleCount Circular Loop${cycleCount == 1 ? '' : 's'}',
          detail: 'Directed circular ownership path detected in active graph edges',
          tone: TransparencySignalTone.caution,
        ),
      );
    }

    signals.add(
      TransparencySignal(
        label: liveRegCount > 0
            ? '$liveRegCount Live Registr${liveRegCount == 1 ? 'y' : 'ies'}'
            : '${sortedRegistries.length} Source Registr${sortedRegistries.length == 1 ? 'y' : 'ies'}',
        detail: sortedRegistries.isEmpty
            ? 'No registry assertions recorded yet'
            : sortedRegistries.join(' · '),
        tone: liveRegCount >= 2
            ? TransparencySignalTone.positive
            : TransparencySignalTone.neutral,
      ),
    );

    // 5. Factual coverage rating.
    var coveragePoints = 0;
    if (liveRegCount >= 2 || sortedRegistries.length >= 2) {
      coveragePoints += 2;
    } else if (sortedRegistries.isNotEmpty) {
      coveragePoints += 1;
    }
    if (upstreamOwnerCount > 0 || (isPerson && officerCount > 0)) {
      coveragePoints += 2;
    }
    if (officerCount > 0) coveragePoints += 1;
    if (cycleCount > 0) coveragePoints -= 1;

    final TransparencyRating rating;
    final String ratingLabel;
    final String summary;
    if (coveragePoints >= 4 && cycleCount == 0) {
      rating = TransparencyRating.high;
      ratingLabel = 'High Transparency';
      summary = isPerson
          ? 'Verified official filings resolve this person\'s corporate roles with zero circular loops.'
          : 'Corroborated across official registries with resolved ownership & governance and zero ownership cycles.';
    } else if (coveragePoints >= 2) {
      rating = TransparencyRating.moderate;
      ratingLabel = 'Moderate Transparency';
      summary = cycleCount > 0
          ? 'Partial official registry coverage with $cycleCount circular ownership loop(s) requiring review.'
          : 'Official registry identifiers verified; additional upstream ownership or governance filings may improve coverage.';
    } else {
      rating = TransparencyRating.limited;
      ratingLabel = 'Limited Transparency';
      summary =
          'Minimal official ownership or governance disclosures available in currently active public feeds.';
    }

    return TransparencyRiskReport(
      rating: rating,
      ratingLabel: ratingLabel,
      summary: summary,
      distinctJurisdictions: sortedJurisdictions,
      offshoreConduitJurisdictions: sortedConduits,
      offshoreNodeCount: offshoreNodeCount,
      upstreamOwnerCount: upstreamOwnerCount,
      uboCount: uboCount,
      officerCount: officerCount,
      cycleCount: cycleCount,
      sourceRegistries: sortedRegistries,
      signals: signals,
    );
  }
}
