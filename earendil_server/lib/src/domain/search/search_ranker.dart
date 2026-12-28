/// Pure-domain relevance ranker for Earendil entity search results.
///
/// Ranks exact legal-name, identifier, and ticker matches first, prioritizes
/// multi-registry corroborated operating companies over derivative/leveraged
/// ETFs and structured funds, and rewards active status and graph connectivity.
library;

class SearchCandidate<T> {
  const SearchCandidate({
    required this.payload,
    required this.canonicalName,
    required this.status,
    required this.identifierValues,
    required this.identifierCount,
    required this.edgeCount,
    required this.isSandboxData,
    this.legalForm,
    this.distinctRegistryCount = 1,
  });

  final T payload;
  final String canonicalName;
  final String? legalForm;
  final String status;
  final List<String> identifierValues;
  final int identifierCount;
  final int edgeCount;
  final bool isSandboxData;
  final int distinctRegistryCount;
}

abstract final class SearchRanker {
  static const Set<String> _legalSuffixes = {
    'INC',
    'INCORPORATED',
    'CORP',
    'CORPORATION',
    'CO',
    'COMPANY',
    'LTD',
    'LIMITED',
    'LLC',
    'LP',
    'LLP',
    'PLC',
    'PTY',
    'SA',
    'AG',
    'GMBH',
    'BV',
    'NV',
    'SRL',
    'SPA',
    'SAS',
    'KK',
    'AB',
    'AS',
    'OY',
    'THE',
  };

  /// Markers indicating a derivative, leveraged, or single-stock ETF/fund
  /// product rather than the underlying operating company.
  static const Set<String> _derivativeEtfTokens = {
    'ETF',
    '2X',
    '3X',
    '15X',
    'BULL',
    'BEAR',
    'INVERSE',
    'LEVERAGED',
    'DIREXION',
    'GRANITESHARES',
    'PROSHARES',
    'YIELDMAX',
    'ROUNDHILL',
    'KURV',
    'DEFIANCE',
    'REX',
    'TRADR',
    'T-REX',
    'DAILY',
  };

  static const Set<String> _fundStructureTokens = {
    'FUND',
    'TRUST',
    'SHARES',
    'PORTFOLIO',
    'SERIES',
    'INCOME',
    'OPTION',
    'STRATEGY',
  };

  /// Ranks [candidates] by descending relevance to [query], preserving
  /// deterministic tie-breaking by shorter name and alphabetical order.
  static List<T> rank<T>({
    required String query,
    required List<SearchCandidate<T>> candidates,
  }) {
    if (candidates.length <= 1) {
      return candidates.map((c) => c.payload).toList();
    }

    final qTrim = query.trim();
    if (qTrim.isEmpty) {
      return candidates.map((c) => c.payload).toList();
    }

    final qNorm = _normalize(qTrim);
    final qCore = _stripLegalSuffixes(qNorm);
    final qTokens = qNorm.split(' ').where((t) => t.isNotEmpty).toSet();
    final qCleanId = qTrim.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final queryWantsEtf = qTokens.any(
      (t) => _derivativeEtfTokens.contains(t) || _fundStructureTokens.contains(t),
    );

    final scored = <({SearchCandidate<T> candidate, double score})>[];
    for (final c in candidates) {
      final score = scoreCandidate(
        candidate: c,
        qNorm: qNorm,
        qCore: qCore,
        qTokens: qTokens,
        qCleanId: qCleanId,
        queryWantsEtf: queryWantsEtf,
      );
      scored.add((candidate: c, score: score));
    }

    scored.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      final lenCmp = a.candidate.canonicalName.length
          .compareTo(b.candidate.canonicalName.length);
      if (lenCmp != 0) return lenCmp;
      return a.candidate.canonicalName
          .toUpperCase()
          .compareTo(b.candidate.canonicalName.toUpperCase());
    });

    return scored.map((s) => s.candidate.payload).toList();
  }

  static double scoreCandidate<T>({
    required SearchCandidate<T> candidate,
    required String qNorm,
    required String qCore,
    required Set<String> qTokens,
    required String qCleanId,
    required bool queryWantsEtf,
  }) {
    var score = 0.0;
    final nameNorm = _normalize(candidate.canonicalName);
    final nameCore = _stripLegalSuffixes(nameNorm);
    final nameTokens = nameNorm.split(' ').where((t) => t.isNotEmpty).toList();
    final nameTokenSet = nameTokens.toSet();
    final legalFormUpper = (candidate.legalForm ?? '').toUpperCase();

    // 1. Exact legal name or exact core legal name match.
    if (nameNorm == qNorm) {
      score += 1100;
    } else if (qCore.isNotEmpty && nameCore == qCore) {
      score += 980;
    } else if (nameTokens.isNotEmpty && nameTokens.first == qNorm) {
      // e.g. "Apple Inc." when searching "Apple"
      score += 650;
    } else if (nameNorm.startsWith('$qNorm ')) {
      score += 600;
    } else if (nameNorm.startsWith(qNorm)) {
      score += 420;
    } else if (qTokens.isNotEmpty && qTokens.every(nameTokenSet.contains)) {
      score += 300;
    } else if (nameNorm.contains(qNorm)) {
      score += 160;
    }

    // 2. Exact identifier value match (LEI, CIK, NZBN, ABN, ACN, UK CRN, etc.).
    if (qCleanId.length >= 3) {
      var bestIdBoost = 0.0;
      for (final rawId in candidate.identifierValues) {
        final normId = rawId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
        if (normId == qCleanId) {
          bestIdBoost = 1050;
          break;
        }
        // Padded 10-digit SEC CIK match (e.g. "320193" == "0000320193")
        if (RegExp(r'^[0-9]+$').hasMatch(qCleanId) &&
            qCleanId.length <= 10 &&
            normId == qCleanId.padLeft(10, '0')) {
          bestIdBoost = 1050;
          break;
        }
        if (normId.startsWith(qCleanId) && bestIdBoost < 350) {
          bestIdBoost = 350;
        }
      }
      score += bestIdBoost;
    }

    // 3. Exact stock ticker match in legalForm metadata (e.g. "US Public Company (AAPL)").
    if (qCleanId.isNotEmpty &&
        qCleanId.length <= 6 &&
        RegExp(r'^[A-Z]+$').hasMatch(qCleanId) &&
        legalFormUpper.isNotEmpty) {
      final tickerTokens = _extractTickerTokens(legalFormUpper);
      if (tickerTokens.contains(qCleanId)) {
        score += 960;
      }
    }

    // 4. Derivative / leveraged ETF penalty when user is not explicitly searching for an ETF.
    if (!queryWantsEtf) {
      final etfHits =
          nameTokenSet.where(_derivativeEtfTokens.contains).length;
      final fundHits =
          nameTokenSet.where(_fundStructureTokens.contains).length;
      if (etfHits > 0) {
        score -= 520 + (etfHits - 1) * 80;
      } else if (fundHits >= 2) {
        score -= 260;
      } else if (fundHits == 1 && !nameCore.startsWith(qCore)) {
        score -= 120;
      }
    }

    // 5. Status: active entities ahead of inactive/dissolved.
    final statusUpper = candidate.status.toUpperCase();
    if (statusUpper == 'ACTIVE' || statusUpper == 'ISSUED' || statusUpper == 'REGISTERED') {
      score += 80;
    } else if (statusUpper.contains('INACTIVE') ||
        statusUpper.contains('DISSOLVED') ||
        statusUpper.contains('LIQUIDAT') ||
        statusUpper.contains('REMOVED')) {
      score -= 80;
    }

    // 6. Multi-registry corroboration, identifier richness, and graph edges.
    if (candidate.distinctRegistryCount > 1) {
      score += 140 + (candidate.distinctRegistryCount - 1) * 40;
    }
    score += (candidate.identifierCount.clamp(0, 6)) * 45;
    score += (candidate.edgeCount.clamp(0, 25)) * 8;

    // 7. Prefer live official registry entities slightly over sandbox fixtures.
    score += candidate.isSandboxData ? -25 : 30;

    // 8. Slight preference for concise parent names over long subsidiary names.
    if (nameTokens.length <= 3) {
      score += 25;
    } else if (nameTokens.length >= 6) {
      score -= 25;
    }

    return score;
  }

  static Set<String> _extractTickerTokens(String legalFormUpper) {
    final result = <String>{};
    // Extract ticker tokens inside parentheses, e.g. "(AAPL · CA · Electronic Computers)" or "(AAPL)"
    for (final m in RegExp(r'\(([^)]+)\)').allMatches(legalFormUpper)) {
      final inside = m.group(1) ?? '';
      for (final part in inside.split(RegExp(r'[,;/:|·\s]+'))) {
        final clean = part.trim();
        if (clean.isNotEmpty &&
            clean.length <= 6 &&
            RegExp(r'^[A-Z]+$').hasMatch(clean)) {
          result.add(clean);
        }
      }
    }
    return result;
  }

  static String _normalize(String input) {
    return input
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _stripLegalSuffixes(String normalized) {
    if (normalized.isEmpty) return '';
    final parts = normalized
        .split(' ')
        .where((p) => p.isNotEmpty && !_legalSuffixes.contains(p))
        .toList();
    return parts.join(' ');
  }
}
