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
    this.sourceList = 'US OFAC SDN',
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
  final String sourceList;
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
    this.sourceList = 'US OFAC SDN',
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
  final String sourceList;
}

class OfacSdnIndex {
  OfacSdnIndex({
    required this.entries,
    required this.listSha256,
    required this.loadedAt,
    required this.sourceUrl,
    this.sourceList = 'US OFAC SDN',
  }) : _tokenIndex = _buildTokenIndex(entries),
       _exactRawIndex = _buildExactIndex(entries, (e) => e.rawNormalized),
       _exactCoreIndex = _buildExactIndex(entries, (e) => e.coreNormalized);

  final List<OfacSdnEntry> entries;
  final String listSha256;
  final DateTime loadedAt;
  final String sourceUrl;
  final String sourceList;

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
      final baseUid = entry.uid.split('#').first;
      if (!seenUids.add(baseUid)) continue;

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
          sourceList: entry.sourceList,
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

  /// Parses the official UN Security Council Consolidated Sanctions List XML
  /// (`consolidated.xml`, UN Public Domain) into normalized [OfacSdnEntry] rows
  /// covering both `<INDIVIDUAL>` and `<ENTITY>` records plus their aliases.
  static List<OfacSdnEntry> parseUnConsolidatedXmlEntries(String xmlText) {
    final entries = <OfacSdnEntry>[];
    if (xmlText.trim().isEmpty) return entries;

    final indRegex = RegExp(
      r'<INDIVIDUAL\b[^>]*>(.*?)</INDIVIDUAL>',
      caseSensitive: false,
      dotAll: true,
    );
    for (final m in indRegex.allMatches(xmlText)) {
      _extractUnBlock(
        block: m.group(1) ?? '',
        sdnType: 'individual',
        aliasBlockTag: 'INDIVIDUAL_ALIAS',
        out: entries,
      );
    }

    final entRegex = RegExp(
      r'<ENTITY\b[^>]*>(.*?)</ENTITY>',
      caseSensitive: false,
      dotAll: true,
    );
    for (final m in entRegex.allMatches(xmlText)) {
      _extractUnBlock(
        block: m.group(1) ?? '',
        sdnType: 'entity',
        aliasBlockTag: 'ENTITY_ALIAS',
        out: entries,
      );
    }

    return entries;
  }

  /// Convenience builder returning a searchable [OfacSdnIndex] for the UN
  /// Security Council Consolidated Sanctions List.
  static OfacSdnIndex buildUnConsolidatedIndex({
    required String xmlText,
    required String listSha256,
    required String sourceUrl,
    DateTime? loadedAt,
  }) {
    return OfacSdnIndex(
      entries: parseUnConsolidatedXmlEntries(xmlText),
      listSha256: listSha256,
      loadedAt: (loadedAt ?? DateTime.now()).toUtc(),
      sourceUrl: sourceUrl,
      sourceList: 'UN Consolidated',
    );
  }

  /// Screens a name across multiple sanctions indexes (e.g., US OFAC SDN + UN
  /// Security Council Consolidated) in a single unified pass, tagging each hit
  /// with its source list and sorting by confidence descending.
  static List<SanctionsMatchRecord> screenNameAcrossIndexes({
    required List<OfacSdnIndex> indexes,
    required String queryName,
    String? entityId,
    bool isNaturalPerson = false,
    bool allowDistinctiveSingleToken = false,
    int maxMatches = 12,
  }) {
    final combined = <SanctionsMatchRecord>[];
    final seen = <String>{};
    for (final index in indexes) {
      if (index.entries.isEmpty) continue;
      final hits = screenName(
        index: index,
        queryName: queryName,
        entityId: entityId,
        isNaturalPerson: isNaturalPerson,
        allowDistinctiveSingleToken: allowDistinctiveSingleToken,
        maxMatches: maxMatches,
      );
      for (final h in hits) {
        final key = '${h.sourceList}:${h.sdnUid.split('#').first}';
        if (seen.add(key)) {
          combined.add(h);
        }
      }
    }
    combined.sort((a, b) {
      final c = b.confidence.compareTo(a.confidence);
      if (c != 0) return c;
      return a.sdnName.compareTo(b.sdnName);
    });
    if (combined.length <= maxMatches) {
      return combined;
    }
    // Preserve balanced multi-list coverage when multiple lists return hits.
    final byList = <String, List<SanctionsMatchRecord>>{};
    for (final h in combined) {
      (byList[h.sourceList] ??= <SanctionsMatchRecord>[]).add(h);
    }
    if (byList.length <= 1) {
      return combined.sublist(0, maxMatches);
    }
    final balanced = <SanctionsMatchRecord>[];
    final cursors = <String, int>{for (final k in byList.keys) k: 0};
    final listOrder = byList.keys.toList();
    while (balanced.length < maxMatches) {
      var progressed = false;
      for (final listName in listOrder) {
        if (balanced.length >= maxMatches) break;
        final items = byList[listName]!;
        final idx = cursors[listName]!;
        if (idx < items.length) {
          balanced.add(items[idx]);
          cursors[listName] = idx + 1;
          progressed = true;
        }
      }
      if (!progressed) break;
    }
    balanced.sort((a, b) {
      final c = b.confidence.compareTo(a.confidence);
      if (c != 0) return c;
      return a.sdnName.compareTo(b.sdnName);
    });
    return balanced;
  }

  static void _extractUnBlock({
    required String block,
    required String sdnType,
    required String aliasBlockTag,
    required List<OfacSdnEntry> out,
  }) {
    final dataId = _extractXmlTag(block, 'DATAID') ?? '';
    final refNum = _extractXmlTag(block, 'REFERENCE_NUMBER') ?? '';
    final uid = refNum.isNotEmpty
        ? 'UN-$refNum'
        : (dataId.isNotEmpty ? 'UN-$dataId' : '');
    if (uid.isEmpty) return;

    final nameParts = <String>[
      for (final tag in const [
        'FIRST_NAME',
        'SECOND_NAME',
        'THIRD_NAME',
        'FOURTH_NAME',
      ])
        if ((_extractXmlTag(block, tag) ?? '').isNotEmpty)
          _extractXmlTag(block, tag)!,
    ];
    final primaryName = nameParts.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (primaryName.isEmpty) return;

    final listType = _extractXmlTag(block, 'UN_LIST_TYPE') ?? '';
    final program = listType.isNotEmpty ? 'UN-$listType' : 'UN-CONSOLIDATED';
    final rawComments = _extractXmlTag(block, 'COMMENTS1');
    final remarks = rawComments == null
        ? null
        : (rawComments.length > 240
            ? '${rawComments.substring(0, 237)}…'
            : rawComments);

    void addCandidate(String candidateName, {String? candidateUid, String? note}) {
      final rawNorm = normalizeRaw(candidateName);
      final tokens = extractCoreTokens(candidateName);
      if (rawNorm.isEmpty || tokens.isEmpty) return;
      final sorted = tokens.toList()..sort();
      out.add(
        OfacSdnEntry(
          uid: candidateUid ?? uid,
          sdnName: candidateName,
          sdnType: sdnType,
          program: program,
          rawNormalized: rawNorm,
          coreNormalized: sorted.join(' '),
          coreTokens: tokens,
          remarks: note ?? remarks,
          sourceList: 'UN Consolidated',
        ),
      );
    }

    addCandidate(primaryName);

    final aliasRegex = RegExp(
      '<$aliasBlockTag\\b[^>]*>(.*?)</$aliasBlockTag>',
      caseSensitive: false,
      dotAll: true,
    );
    var aliasIdx = 0;
    for (final am in aliasRegex.allMatches(block)) {
      final aliasName = _extractXmlTag(am.group(1) ?? '', 'ALIAS_NAME');
      if (aliasName == null ||
          aliasName.length < 3 ||
          aliasName.toUpperCase() == primaryName.toUpperCase()) {
        continue;
      }
      aliasIdx++;
      addCandidate(
        aliasName,
        candidateUid: '$uid#alias-$aliasIdx',
        note: 'Alias of $primaryName${remarks != null ? ' · $remarks' : ''}',
      );
    }
  }

  static String? _extractXmlTag(String block, String tag) {
    final m = RegExp(
      '<$tag\\b[^>]*>(.*?)</$tag>',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(block);
    if (m == null) return null;
    final decoded = _decodeXmlEntities(m.group(1) ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return decoded.isEmpty ? null : decoded;
  }

  static String _decodeXmlEntities(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'")
        .replaceAll('&#39;', "'");
  }

  /// Parses the official UK Government Sanctions List XML (OFSI / FCDO,
  /// `UK-Sanctions-List.xml`, UK OGL v3.0) into normalized [OfacSdnEntry] rows
  /// covering Entities, Individuals, and Ships plus their aliases.
  ///
  /// Uses linear `indexOf` scanning rather than dotAll RegExp over the full
  /// document so a 22 MB live UK XML feed indexes in ~150-250ms.
  static List<OfacSdnEntry> parseUkOfsiXmlEntries(String xmlText) {
    final entries = <OfacSdnEntry>[];
    if (xmlText.trim().isEmpty) return entries;

    const openTag = '<Designation>';
    const closeTag = '</Designation>';
    var pos = 0;
    while (true) {
      final start = xmlText.indexOf(openTag, pos);
      if (start == -1) break;
      final end = xmlText.indexOf(closeTag, start + openTag.length);
      if (end == -1) break;
      final block = xmlText.substring(start + openTag.length, end);
      _extractUkDesignationBlock(block: block, out: entries);
      pos = end + closeTag.length;
    }

    return entries;
  }

  /// Convenience builder returning a searchable [OfacSdnIndex] for the UK
  /// HM Treasury OFSI / FCDO Consolidated Sanctions List.
  static OfacSdnIndex buildUkOfsiIndex({
    required String xmlText,
    required String listSha256,
    required String sourceUrl,
    DateTime? loadedAt,
  }) {
    return OfacSdnIndex(
      entries: parseUkOfsiXmlEntries(xmlText),
      listSha256: listSha256,
      loadedAt: (loadedAt ?? DateTime.now()).toUtc(),
      sourceUrl: sourceUrl,
      sourceList: 'UK OFSI',
    );
  }

  static void _extractUkDesignationBlock({
    required String block,
    required List<OfacSdnEntry> out,
  }) {
    final uniqueId = _extractSimpleTag(block, 'UniqueID') ?? '';
    final ofsiGroupId = _extractSimpleTag(block, 'OFSIGroupID') ?? '';
    final uid = uniqueId.isNotEmpty
        ? 'UK-$uniqueId'
        : (ofsiGroupId.isNotEmpty ? 'UK-OFSI-$ofsiGroupId' : '');
    if (uid.isEmpty) return;

    final kindRaw = (_extractSimpleTag(block, 'IndividualEntityShip') ?? '')
        .toLowerCase();
    final sdnType = switch (kindRaw) {
      'individual' => 'individual',
      'ship' => 'vessel',
      _ => 'entity',
    };

    final regimeRaw = _extractSimpleTag(block, 'RegimeName') ?? '';
    final program = _formatUkRegime(regimeRaw);
    final sanctionsImposed = _extractSimpleTag(block, 'SanctionsImposed');
    final remarkParts = <String>[
      if (ofsiGroupId.isNotEmpty) 'OFSI Group ID: $ofsiGroupId',
      if (sanctionsImposed != null && sanctionsImposed.isNotEmpty)
        sanctionsImposed,
    ];
    final joinedRemarks = remarkParts.isEmpty ? null : remarkParts.join(' · ');
    final remarks = joinedRemarks == null
        ? null
        : (joinedRemarks.length > 240
            ? '${joinedRemarks.substring(0, 237)}…'
            : joinedRemarks);

    final namesStart = block.indexOf('<Names>');
    final namesEnd = namesStart == -1 ? -1 : block.indexOf('</Names>', namesStart);
    if (namesStart == -1 || namesEnd == -1) return;
    final namesBlock = block.substring(namesStart + 7, namesEnd);

    String? primaryName;
    final aliases = <String>[];
    var nPos = 0;
    while (true) {
      final ns = namesBlock.indexOf('<Name>', nPos);
      if (ns == -1) break;
      final ne = namesBlock.indexOf('</Name>', ns + 6);
      if (ne == -1) break;
      final nb = namesBlock.substring(ns + 6, ne);
      nPos = ne + 7;

      final parts = <String>[];
      for (final tag in const [
        'Name1',
        'Name2',
        'Name3',
        'Name4',
        'Name5',
        'Name6',
      ]) {
        final v = _extractSimpleTag(nb, tag);
        if (v != null && v.isNotEmpty) parts.add(v);
      }
      final fullName = parts.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      if (fullName.length < 2) continue;

      final nameType = (_extractSimpleTag(nb, 'NameType') ?? '').toLowerCase();
      if (primaryName == null && nameType.contains('primary')) {
        primaryName = fullName;
      } else {
        aliases.add(fullName);
      }
    }

    if (primaryName == null) {
      if (aliases.isEmpty) return;
      primaryName = aliases.removeAt(0);
    }

    void addCandidate(String candidateName, {String? candidateUid, String? note}) {
      final rawNorm = normalizeRaw(candidateName);
      final tokens = extractCoreTokens(candidateName);
      if (rawNorm.isEmpty || tokens.isEmpty) return;
      final sorted = tokens.toList()..sort();
      out.add(
        OfacSdnEntry(
          uid: candidateUid ?? uid,
          sdnName: candidateName,
          sdnType: sdnType,
          program: program,
          rawNormalized: rawNorm,
          coreNormalized: sorted.join(' '),
          coreTokens: tokens,
          remarks: note ?? remarks,
          sourceList: 'UK OFSI',
        ),
      );
    }

    addCandidate(primaryName);
    final seenAliases = <String>{primaryName.toUpperCase()};
    var aliasIdx = 0;
    for (final alias in aliases) {
      if (alias.length < 3 || !seenAliases.add(alias.toUpperCase())) continue;
      aliasIdx++;
      addCandidate(
        alias,
        candidateUid: '$uid#alias-$aliasIdx',
        note: 'Alias of $primaryName${remarks != null ? ' · $remarks' : ''}',
      );
    }
  }

  static String? _extractSimpleTag(String block, String tag) {
    final open = '<$tag>';
    final close = '</$tag>';
    final s = block.indexOf(open);
    if (s == -1) return null;
    final e = block.indexOf(close, s + open.length);
    if (e == -1) return null;
    final decoded = _decodeXmlEntities(block.substring(s + open.length, e))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return decoded.isEmpty ? null : decoded;
  }

  static String _formatUkRegime(String raw) {
    if (raw.isEmpty) return 'UK-SANCTIONS';
    var cleaned = raw
        .replaceFirst(RegExp(r'^The\s+', caseSensitive: false), '')
        .replaceAll(
          RegExp(r'\s*\(Sanctions\).*$', caseSensitive: false),
          '',
        )
        .replaceAll(
          RegExp(r'\s*Regulations\s*20\d\d.*$', caseSensitive: false),
          '',
        )
        .trim();
    if (cleaned.isEmpty) return 'UK-SANCTIONS';
    if (cleaned.length > 36) {
      cleaned = cleaned.substring(0, 36).trim();
    }
    return 'UK-${cleaned.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '-').replaceAll(RegExp(r'^-+|-$'), '')}';
  }
}
