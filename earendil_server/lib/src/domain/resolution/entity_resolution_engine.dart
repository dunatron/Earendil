import '../graph/ownership_graph_engine.dart';

/// Pure-domain candidate descriptor for cross-registry entity resolution.
class ResolutionCandidate {
  const ResolutionCandidate({
    required this.id,
    required this.canonicalName,
    required this.jurisdiction,
    required this.entityKind,
    this.identifierKeys = const {},
  });

  final String id;
  final String canonicalName;
  final String jurisdiction;
  final GraphEntityKind entityKind;

  /// Normalized identifier keys formatted as `COUNTRY:SCHEME:VALUE`.
  final Set<String> identifierKeys;
}

/// Outcome of comparing two [ResolutionCandidate] records across registries.
class EntityResolutionMatch {
  const EntityResolutionMatch({
    required this.isMatch,
    required this.confidence,
    required this.reason,
  });

  final bool isMatch;
  final double confidence;
  final String reason;
}

/// Result of a bounded multi-hop BFS expansion planning step.
class TreeExpansionPlan {
  const TreeExpansionPlan({
    required this.maxDepth,
    required this.maxExpandedNodes,
  });

  final int maxDepth;
  final int maxExpandedNodes;
}

/// Pure-domain cross-registry entity resolution engine (e.g., GLEIF LEI ↔ US SEC CIK).
///
/// Deterministically normalizes corporate legal names and evaluates high-confidence
/// matches only when entity kind and jurisdiction align (or an official identifier
/// overlaps), preventing false-positive merges across jurisdictions or natural persons.
class EntityResolutionEngine {
  const EntityResolutionEngine._();

  static const double highConfidenceThreshold = 0.90;

  /// Ordered multi-word and single-word legal-form suffixes stripped from the end
  /// of corporate names during cross-registry normalization.
  static const List<String> _trailingLegalSuffixes = [
    'PUBLIC LIMITED COMPANY',
    'PROPRIETARY LIMITED',
    'LIMITED LIABILITY COMPANY',
    'LIMITED LIABILITY PARTNERSHIP',
    'CO OPERATIVE GROUP LIMITED',
    'PTY LTD',
    'PTE LTD',
    'SDN BHD',
    'INCORPORATED',
    'CORPORATION',
    'LIMITED',
    'COMPANY',
    'INC',
    'LTD',
    'PLC',
    'CORP',
    'LLC',
    'LLP',
    'LP',
    'PTY',
    'PTE',
    'CO',
    'GMBH',
    'SARL',
    'SAS',
    'SPA',
    'BHD',
    'OYJ',
    'ASA',
    'AG',
    'SA',
    'NV',
    'BV',
    'SE',
    'AB',
    'AS',
    'KK',
  ];

  /// Normalizes a jurisdiction code (e.g. `UK` -> `GB`, trimmed uppercase).
  static String normalizeJurisdiction(String raw) {
    final cleaned = raw.trim().toUpperCase();
    if (cleaned.isEmpty) return 'GLOBAL';
    if (cleaned == 'UK') return 'GB';
    if (cleaned == 'USA') return 'US';
    return cleaned;
  }

  /// Normalizes a corporate legal name by uppercasing, unifying `&` -> `AND`,
  /// stripping punctuation, collapsing whitespace, and removing trailing legal
  /// suffixes such as `Inc.`, `Ltd`, `Limited`, `Pty Ltd`, `plc`, `Corp.`.
  static String normalizeCorporateName(String rawName) {
    var text = rawName.trim().toUpperCase();
    if (text.isEmpty) return '';

    // Replace ampersands and punctuation with spaces.
    text = text.replaceAll('&', ' AND ');
    text = text.replaceAll(RegExp(r'[^A-Z0-9]+'), ' ').trim();
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    // Collapse spaced single-letter abbreviations at the end (e.g. "S A" -> "SA", "N V" -> "NV").
    text = text.replaceAll(RegExp(r'\bP L C\b'), 'PLC');
    text = text.replaceAll(RegExp(r'\bL L C\b'), 'LLC');
    text = text.replaceAll(RegExp(r'\bL L P\b'), 'LLP');
    text = text.replaceAll(RegExp(r'\bS A R L\b'), 'SARL');
    text = text.replaceAll(RegExp(r'\bS P A\b'), 'SPA');
    text = text.replaceAll(RegExp(r'\bN V\b'), 'NV');
    text = text.replaceAll(RegExp(r'\bB V\b'), 'BV');
    text = text.replaceAll(RegExp(r'\bS A\b'), 'SA');

    // Iteratively strip trailing legal suffixes while preserving at least one core token.
    var changed = true;
    while (changed) {
      changed = false;
      for (final suffix in _trailingLegalSuffixes) {
        if (text.endsWith(' $suffix')) {
          final candidate = text.substring(0, text.length - suffix.length - 1).trim();
          if (candidate.isNotEmpty) {
            text = candidate;
            changed = true;
            break;
          }
        }
      }
    }

    return text;
  }

  /// Evaluates whether two candidates from different registries represent the same
  /// canonical entity with high confidence.
  static EntityResolutionMatch evaluateMatch(
    ResolutionCandidate a,
    ResolutionCandidate b,
  ) {
    if (a.entityKind != b.entityKind) {
      return const EntityResolutionMatch(
        isMatch: false,
        confidence: 0.0,
        reason: 'Entity kind mismatch',
      );
    }

    if (a.identifierKeys.isNotEmpty &&
        b.identifierKeys.isNotEmpty &&
        a.identifierKeys.intersection(b.identifierKeys).isNotEmpty) {
      return const EntityResolutionMatch(
        isMatch: true,
        confidence: 1.0,
        reason: 'Exact official identifier overlap',
      );
    }

    // Never auto-merge natural persons by name alone.
    if (a.entityKind == GraphEntityKind.naturalPerson) {
      return const EntityResolutionMatch(
        isMatch: false,
        confidence: 0.0,
        reason: 'Natural persons require an exact official identifier match',
      );
    }

    final jurA = normalizeJurisdiction(a.jurisdiction);
    final jurB = normalizeJurisdiction(b.jurisdiction);
    if (jurA != 'GLOBAL' && jurB != 'GLOBAL' && jurA != jurB) {
      return EntityResolutionMatch(
        isMatch: false,
        confidence: 0.0,
        reason: 'Jurisdiction mismatch ($jurA vs $jurB)',
      );
    }
    if (jurA == 'GLOBAL' && jurB == 'GLOBAL') {
      return const EntityResolutionMatch(
        isMatch: false,
        confidence: 0.0,
        reason: 'At least one concrete jurisdiction is required for name matching',
      );
    }

    final rawA = a.canonicalName.trim().toUpperCase();
    final rawB = b.canonicalName.trim().toUpperCase();
    final normA = normalizeCorporateName(a.canonicalName);
    final normB = normalizeCorporateName(b.canonicalName);

    if (normA.length < 3 || normB.length < 3) {
      return const EntityResolutionMatch(
        isMatch: false,
        confidence: 0.0,
        reason: 'Normalized corporate name too short for safe matching',
      );
    }

    final effectiveJur = jurA != 'GLOBAL' ? jurA : jurB;
    if (rawA == rawB) {
      return EntityResolutionMatch(
        isMatch: true,
        confidence: 0.98,
        reason: 'Exact legal name & jurisdiction ($effectiveJur)',
      );
    }

    if (normA == normB) {
      return EntityResolutionMatch(
        isMatch: true,
        confidence: 0.94,
        reason: 'Normalized corporate name & jurisdiction ($effectiveJur)',
      );
    }

    return const EntityResolutionMatch(
      isMatch: false,
      confidence: 0.0,
      reason: 'Normalized corporate names do not match',
    );
  }

  /// Selects the single highest-confidence match for [target] among [candidates],
  /// or returns `null` when no candidate meets [highConfidenceThreshold].
  static ({ResolutionCandidate candidate, EntityResolutionMatch match})?
      selectBestMatch(
    ResolutionCandidate target,
    Iterable<ResolutionCandidate> candidates,
  ) {
    ResolutionCandidate? bestCandidate;
    EntityResolutionMatch? bestMatch;

    for (final candidate in candidates) {
      if (candidate.id == target.id) continue;
      final match = evaluateMatch(target, candidate);
      if (!match.isMatch || match.confidence < highConfidenceThreshold) {
        continue;
      }
      if (bestMatch == null || match.confidence > bestMatch.confidence) {
        bestCandidate = candidate;
        bestMatch = match;
      }
    }

    if (bestCandidate == null || bestMatch == null) return null;
    return (candidate: bestCandidate, match: bestMatch);
  }

  /// Computes bounded BFS limits for live multi-hop corporate tree expansion.
  static TreeExpansionPlan clampExpansionPlan({
    int requestedDepth = 2,
    int requestedMaxNodes = 12,
  }) {
    return TreeExpansionPlan(
      maxDepth: requestedDepth.clamp(1, 3),
      maxExpandedNodes: requestedMaxNodes.clamp(1, 12),
    );
  }
}
