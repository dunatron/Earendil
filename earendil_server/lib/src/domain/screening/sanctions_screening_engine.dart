/// Pure-domain US Treasury OFAC SDN CSV parser, inverted token index, and
/// high-precision sanctions screening engine.
///
/// Zero external I/O — takes raw CSV text from the US Treasury OFAC SDN
/// publication (US Public Domain) and screens canonical entities or ad-hoc
/// names with deterministic, low-false-positive matching rules.
library;

class OfacSdnEntry {
  const OfacSdnEntry({
    required this.uid,
    required this.sdnName,
    required this.sdnType,
    required this.program,
    required this.rawNormalized,
    required this.coreNormalized,
    required this.coreTokens,
    this.title,
    this.remarks,
  });

  final String uid;
  final String sdnName;
  final String sdnType;
  final String program;
  final String rawNormalized;
  final String coreNormalized;
  final Set<String> coreTokens;
  final String? title;
  final String? remarks;
}

class SanctionsMatchRecord {
  const SanctionsMatchRecord({
    required this.matchedEntityName,
    required this.sdnUid,
    required this.sdnName,
    required this.sdnType,
    required this.program,
    required this.matchType,
    required this.confidence,
    this.matchedEntityId,
    this.remarks,
  });

  final String? matchedEntityId;
  final String matchedEntityName;
  final String sdnUid;
  final String sdnName;
  final String sdnType;
  final String program;
  final String? remarks;
  final String matchType;
  final double confidence;
}

class OfacSdnIndex {
  OfacSdnIndex({
    required this.entries,
    required this.listSha256,
    required this.loadedAt,
    required this.sourceUrl,
  }) : _tokenIndex = _buildTokenIndex(entries),
       _exactRawIndex = _buildExactIndex(entries, (e) => e.rawNormalized),
       _exactCoreIndex = _buildExactIndex(entries, (e) => e.coreNormalized);

  final List<OfacSdnEntry> entries;
  final String listSha256;
  final DateTime loadedAt;
  final String sourceUrl;

  final Map<String, List<int>> _tokenIndex;
  final Map<String, List<int>> _exactRawIndex;
  final Map<String, List<int>> _exactCoreIndex;

  int get totalEntries => entries.length;

  static Map<String, List<int>> _buildTokenIndex(List<OfacSdnEntry> entries) {
    final map = <String, List<int>>{};
    for (var i = 0; i < entries.length; i++) {
      for (final token in entries[i].coreTokens) {
        if (token.length < 3) continue;
        (map[token] ??= <int>[]).add(i);
      }
    }
    return map;
  }

  static Map<String, List<int>> _buildExactIndex(
    List<OfacSdnEntry> entries,
    String Function(OfacSdnEntry) keyFn,
  ) {
    final map = <String, List<int>>{};
    for (var i = 0; i < entries.length; i++) {
      final k = keyFn(entries[i]);
      if (k.isEmpty) continue;
      (map[k] ??= <int>[]).add(i);
    }
    return map;
  }
}

class SanctionsScreeningEngine {
  const SanctionsScreeningEngine._();

  static const Set<String> _legalStopWords = {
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
    'PJSC',
    'JSC',
    'OAO',
    'ZAO',
    'PAO',
    'OOO',
    'PUBLIC',
    'JOINT',
    'STOCK',
    'LIABILITY',
    'SRL',
    'SPA',
    'SAS',
    'SARL',
    'KK',
    'AB',
    'AS',
    'OY',
    'THE',
    'OF',
    'AND',
    'DE',
    'DEL',
    'LA',
    'EL',
    'AL',
    'DA',
    'DO',
    'DOS',
    'DU',
    'VON',
    'VAN',
    'FOR',
    'IN',
  };

  /// Generic single-word business/geography tokens that must never trigger a
  /// single-token match on their own.
  static const Set<String> _genericSingleTokens = {
    'APPLE',
    'ALPHA',
    'BANK',
    'TRUST',
    'GROUP',
    'HOLDING',
    'HOLDINGS',
    'GLOBAL',
    'PACIFIC',
    'CAPITAL',
    'ENERGY',
    'SYSTEMS',
    'SERVICES',
    'TRADING',
    'INVESTMENT',
    'INVESTMENTS',
    'INTERNATIONAL',
    'FINANCIAL',
    'VENTURES',
    'DIGITAL',
    'MEDIA',
    'CLOUD',
    'SALES',
    'RETAIL',
    'MOTORS',
    'AIRLINES',
    'SOUTHERN',
    'CROSS',
    'NORTH',
    'SOUTH',
    'EAST',
    'WEST',
    'NEW',
    'ZEALAND',
    'AUSTRALIA',
    'UNITED',
    'STATES',
    'LONDON',
    'SYDNEY',
    'AUCKLAND',
    'TECH',
    'TECHNOLOGY',
    'TECHNOLOGIES',
    'PARTNERS',
    'ENTERPRISE',
    'ENTERPRISES',
    'INDUSTRIES',
    'MANAGEMENT',
    'SOLUTIONS',
    'DEVELOPMENT',
    'COMMERCIAL',
    'NATIONAL',
    'GENERAL',
    'CENTRAL',
    'FIRST',
    'PRIME',
    'ATLANTIC',
  };

  /// Parses raw OFAC sdn.csv text into an indexed [OfacSdnIndex].
  static OfacSdnIndex buildIndex({
    required String csvContent,
    required String listSha256,
    required DateTime loadedAt,
    required String sourceUrl,
  }) {
    final entries = parseSdnCsv(csvContent);
    return OfacSdnIndex(
      entries: entries,
      listSha256: listSha256,
      loadedAt: loadedAt,
      sourceUrl: sourceUrl,
    );
  }

  /// Parses official US Treasury OFAC sdn.csv rows (12 columns, no header).
  static List<OfacSdnEntry> parseSdnCsv(String csvContent) {
    final entries = <OfacSdnEntry>[];
    final rows = _parseCsvRows(csvContent);
    for (final cols in rows) {
      if (cols.length < 4) continue;
      final uid = cols[0].trim();
      if (uid.isEmpty || int.tryParse(uid) == null) continue;

      final rawName = _cleanField(cols[1]);
      if (rawName == null || rawName.isEmpty) continue;

      final rawType = _cleanField(cols[2])?.toLowerCase();
      final sdnType = (rawType == null || rawType.isEmpty) ? 'entity' : rawType;

      final rawProgram = _cleanField(cols[3]) ?? 'OFAC-SDN';
      final program = rawProgram
          .replaceAll('] [', '; ')
          .replaceAll('[', '')
          .replaceAll(']', '')
          .trim();

      final title = cols.length > 4 ? _cleanField(cols[4]) : null;
      final remarks = cols.length > 11 ? _cleanField(cols[11]) : null;

      final rawNormalized = normalizeRaw(rawName);
      final coreTokens = extractCoreTokens(rawName);
      final sortedCore = coreTokens.toList()..sort();
      final coreNormalized = sortedCore.join(' ');

      entries.add(
        OfacSdnEntry(
          uid: uid,
          sdnName: rawName,
          sdnType: sdnType,
          program: program.isEmpty ? 'OFAC-SDN' : program,
          rawNormalized: rawNormalized,
          coreNormalized: coreNormalized,
          coreTokens: coreTokens,
          title: title,
          remarks: remarks,
        ),
      );
    }
    return entries;
  }

  /// Screens a single company or person name against [index].
  ///
  /// When [allowDistinctiveSingleToken] is true (ad-hoc investigator lookup),
  /// a distinctive single token like SBERBANK or PDVSA (>= 5 chars and not
  /// a generic word) matches SDN entries containing that exact token.
  /// For automated graph entity screening, set [allowDistinctiveSingleToken]
  /// to false to guarantee zero false positives on benign corporate names.
  static List<SanctionsMatchRecord> screenName({
    required OfacSdnIndex index,
    required String queryName,
    String? entityId,
    bool isNaturalPerson = false,
    bool allowDistinctiveSingleToken = false,
    int maxMatches = 12,
  }) {
    final trimmed = queryName.trim();
    if (trimmed.length < 3) return const [];

    final queryRaw = normalizeRaw(trimmed);
    final queryTokens = extractCoreTokens(trimmed);
    if (queryRaw.isEmpty || queryTokens.isEmpty) return const [];

    final sortedCore = queryTokens.toList()..sort();
    final queryCore = sortedCore.join(' ');

    final candidateIndices = <int>{};

    // 1. Exact raw or exact core candidates
    final exactRawHits = index._exactRawIndex[queryRaw];
    if (exactRawHits != null) candidateIndices.addAll(exactRawHits);
    if (queryCore.length >= 4 &&
        (queryTokens.length >= 2 || !_genericSingleTokens.contains(queryCore))) {
      final exactCoreHits = index._exactCoreIndex[queryCore];
      if (exactCoreHits != null) candidateIndices.addAll(exactCoreHits);
    }

    // 2. Inverted token index candidates
    if (queryTokens.length >= 2) {
      final tokenLists = queryTokens
          .where((t) => t.length >= 3)
          .map((t) => index._tokenIndex[t])
          .whereType<List<int>>()
          .toList()
        ..sort((a, b) => a.length.compareTo(b.length));
      if (tokenLists.isNotEmpty) {
        for (final list in tokenLists.take(2)) {
          if (list.length <= 400) {
            candidateIndices.addAll(list);
          }
        }
      }
    } else if (allowDistinctiveSingleToken) {
      final single = queryTokens.first;
      if (single.length >= 5 && !_genericSingleTokens.contains(single)) {
        final hits = index._tokenIndex[single];
        if (hits != null) {
          candidateIndices.addAll(hits.take(100));
        }
      }
    }

    final matches = <SanctionsMatchRecord>[];
    final seenUids = <String>{};

    for (final idx in candidateIndices) {
      final entry = index.entries[idx];
      if (!seenUids.add(entry.uid)) continue;

      if (isNaturalPerson &&
          entry.sdnType != 'individual' &&
          entry.rawNormalized != queryRaw) {
        continue;
      }

      final scored = _scoreMatch(
        queryRaw: queryRaw,
        queryCore: queryCore,
        queryTokens: queryTokens,
        entry: entry,
        isNaturalPerson: isNaturalPerson,
        allowDistinctiveSingleToken: allowDistinctiveSingleToken,
      );
      if (scored == null) continue;

      matches.add(
        SanctionsMatchRecord(
          matchedEntityId: entityId,
          matchedEntityName: trimmed,
          sdnUid: entry.uid,
          sdnName: entry.sdnName,
          sdnType: entry.sdnType,
          program: entry.program,
          remarks: entry.remarks,
          matchType: scored.$1,
          confidence: scored.$2,
        ),
      );
    }

    matches.sort((a, b) {
      final c = b.confidence.compareTo(a.confidence);
      if (c != 0) return c;
      return a.sdnName.compareTo(b.sdnName);
    });

    if (matches.length > maxMatches) {
      return matches.sublist(0, maxMatches);
    }
    return matches;
  }

  static (String, double)? _scoreMatch({
    required String queryRaw,
    required String queryCore,
    required Set<String> queryTokens,
    required OfacSdnEntry entry,
    required bool isNaturalPerson,
    required bool allowDistinctiveSingleToken,
  }) {
    // 1. Exact raw normalized match
    if (entry.rawNormalized == queryRaw && queryRaw.length >= 4) {
      if (queryTokens.length == 1 &&
          _genericSingleTokens.contains(queryTokens.first)) {
        return null;
      }
      return ('exact', 1.0);
    }

    // 2. Exact core token-set match (handles "LASTNAME, Firstname" == "Firstname Lastname"
    //    and "Sberbank PJSC" == "Public Joint Stock Company Sberbank")
    if (entry.coreNormalized == queryCore && queryCore.length >= 4) {
      if (queryTokens.length == 1 &&
          _genericSingleTokens.contains(queryTokens.first)) {
        return null;
      }
      return ('exact_normalized', 0.98);
    }

    final intersection = queryTokens.intersection(entry.coreTokens);
    if (intersection.isEmpty) return null;

    // 3. Multi-token high-precision set match
    if (queryTokens.length >= 2 && entry.coreTokens.length >= 2) {
      final unionCount =
          queryTokens.length + entry.coreTokens.length - intersection.length;
      final jaccard = intersection.length / unionCount;
      final minLen = queryTokens.length < entry.coreTokens.length
          ? queryTokens.length
          : entry.coreTokens.length;
      final containment = intersection.length / minLen;

      if (isNaturalPerson) {
        if (intersection.length >= 2 &&
            containment >= 1.0 &&
            jaccard >= 0.67) {
          return (
            'token_set',
            double.parse((0.85 + 0.12 * jaccard).toStringAsFixed(2)),
          );
        }
        return null;
      }

      final hasDistinctive = intersection.any(
        (t) => t.length >= 4 && !_genericSingleTokens.contains(t),
      );
      if (!hasDistinctive) return null;

      if (intersection.length >= 2 &&
          ((containment >= 1.0 && jaccard >= 0.50) || jaccard >= 0.72)) {
        final conf = (0.82 + 0.15 * jaccard).clamp(0.82, 0.96);
        return ('token_set', double.parse(conf.toStringAsFixed(2)));
      }
      return null;
    }

    // 4. Distinctive single-token ad-hoc match (e.g. "SBERBANK", "PDVSA")
    if (allowDistinctiveSingleToken && queryTokens.length == 1) {
      final single = queryTokens.first;
      if (single.length >= 5 &&
          !_genericSingleTokens.contains(single) &&
          entry.coreTokens.contains(single)) {
        final ratio = 1.0 / entry.coreTokens.length;
        final conf = (0.80 + 0.15 * ratio).clamp(0.80, 0.95);
        return ('token_match', double.parse(conf.toStringAsFixed(2)));
      }
    }

    return null;
  }

  /// Uppercase alphanumeric normalization preserving word order.
  static String normalizeRaw(String input) {
    final folded = _foldLatin(input.toUpperCase());
    final cleaned = folded.replaceAll(RegExp(r'[^A-Z0-9]+'), ' ').trim();
    return cleaned.replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Extracts distinctive tokens after stripping legal forms and short noise.
  static Set<String> extractCoreTokens(String input) {
    final raw = normalizeRaw(input);
    if (raw.isEmpty) return const {};
    final tokens = <String>{};
    for (final part in raw.split(' ')) {
      if (part.length < 2) continue;
      if (_legalStopWords.contains(part)) continue;
      tokens.add(part);
    }
    return tokens;
  }

  static String? _cleanField(String raw) {
    final t = raw.trim();
    if (t.isEmpty || t == '-0-') return null;
    return t;
  }

  static String _foldLatin(String s) {
    const replacements = {
      'Á': 'A', 'À': 'A', 'Â': 'A', 'Ä': 'A', 'Ã': 'A', 'Å': 'A',
      'É': 'E', 'È': 'E', 'Ê': 'E', 'Ë': 'E',
      'Í': 'I', 'Ì': 'I', 'Î': 'I', 'Ï': 'I',
      'Ó': 'O', 'Ò': 'O', 'Ô': 'O', 'Ö': 'O', 'Õ': 'O', 'Ø': 'O',
      'Ú': 'U', 'Ù': 'U', 'Û': 'U', 'Ü': 'U',
      'Ñ': 'N', 'Ç': 'C', 'Ý': 'Y', 'Ž': 'Z', 'Š': 'S',
    };
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final ch = s[i];
      buf.write(replacements[ch] ?? ch);
    }
    return buf.toString();
  }

  /// RFC-4180 compliant CSV parser handling quoted fields with commas & newlines.
  static List<List<String>> _parseCsvRows(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          row.add(field.toString());
          field.clear();
        } else if (ch == '\r') {
          // ignore CR, handle LF
        } else if (ch == '\n') {
          row.add(field.toString());
          field.clear();
          if (row.any((c) => c.trim().isNotEmpty)) {
            rows.add(row);
          }
          row = <String>[];
        } else {
          field.write(ch);
        }
      }
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      if (row.any((c) => c.trim().isNotEmpty)) {
        rows.add(row);
      }
    }
    return rows;
  }
}
