import 'dart:math' as math;

import 'package:earendil_client/earendil_client.dart';

/// Filter mode for rendered edges in both the interactive canvas and SVG export.
enum GraphEdgeFilter {
  all,
  ownership,
  officers,
  cycles,
}

/// Deterministic, publication-ready vector SVG exporter for Earendil ownership
/// graphs, plus provenance-backed Markdown dossier formatter.
class GraphSvgExporter {
  const GraphSvgExporter._();

  static const int maxNodesPerRow = 4;
  static const double _nodeWidth = 238;
  static const double _nodeHeight = 112;
  static const double _hGap = 28;
  static const double _vGap = 86;
  static const double _subRowGap = 36;

  /// Splits a wide logical tier (> [maxPerRow] nodes) into wrapped sub-rows
  /// so corporate trees with 10-30 subsidiaries render as a clean compact grid.
  static List<List<CanonicalEntity>> wrapLayerRows(
    List<CanonicalEntity> nodes, {
    int maxPerRow = maxNodesPerRow,
  }) {
    if (nodes.length <= maxPerRow) return [nodes];
    final rows = <List<CanonicalEntity>>[];
    for (var i = 0; i < nodes.length; i += maxPerRow) {
      final end = math.min(i + maxPerRow, nodes.length);
      rows.add(nodes.sublist(i, end));
    }
    return rows;
  }
  static const double _padX = 48;
  static const double _padTop = 64;
  static const double _padBottom = 56;

  /// Converts an entity name into a clean filename slug.
  static String toFilenameSlug(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'entity' : slug;
  }

  /// Escapes XML special characters for safe SVG text interpolation.
  static String escapeXml(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  /// Canonical key identifying an [OwnershipEdge] in cycle-detection sets.
  static String edgeKey(OwnershipEdge edge) =>
      '${edge.sourceEntityId}->${edge.targetEntityId}|${edge.relationshipType.name}';

  /// Detects all ownership edges that participate in a true directed cycle
  /// (i.e. `source == target` or `target` can reach `source` along directed
  /// ownership edges). Transitive / diamond DAG edges (e.g. parent -> child ->
  /// grandchild alongside ultimate-parent -> grandchild) are never flagged.
  static Set<String> detectCycleEdgeKeys(List<OwnershipEdge> edges) {
    final ownershipEdges = edges
        .where((e) => e.relationshipType != RelationshipType.officerDirector)
        .toList();
    final adj = <UuidValue, List<UuidValue>>{};
    for (final e in ownershipEdges) {
      (adj[e.sourceEntityId] ??= <UuidValue>[]).add(e.targetEntityId);
    }

    bool canReach(UuidValue start, UuidValue goal) {
      if (start == goal) return true;
      final visited = <UuidValue>{start};
      final queue = <UuidValue>[start];
      var head = 0;
      while (head < queue.length) {
        final curr = queue[head++];
        final nexts = adj[curr];
        if (nexts == null) continue;
        for (final n in nexts) {
          if (n == goal) return true;
          if (visited.add(n)) queue.add(n);
        }
      }
      return false;
    }

    final cycleKeys = <String>{};
    for (final e in ownershipEdges) {
      if (e.sourceEntityId == e.targetEntityId ||
          canReach(e.targetEntityId, e.sourceEntityId)) {
        cycleKeys.add(edgeKey(e));
      }
    }
    return cycleKeys;
  }

  /// Determines whether [edge] participates in a true directed ownership cycle
  /// (falling back to layer order only when [allEdges] is not supplied).
  static bool isCycleEdge(
    OwnershipEdge edge,
    Map<UuidValue, int> layerByNode, {
    Set<String>? cycleEdgeKeys,
  }) {
    if (cycleEdgeKeys != null) {
      return cycleEdgeKeys.contains(edgeKey(edge));
    }
    final srcLayer = layerByNode[edge.sourceEntityId] ?? 0;
    final dstLayer = layerByNode[edge.targetEntityId] ?? 0;
    return srcLayer >= dstLayer;
  }

  /// Filters [edges] according to [filter] using exact directed cycle detection.
  static List<OwnershipEdge> filterEdges(
    List<OwnershipEdge> edges,
    GraphEdgeFilter filter,
    Map<UuidValue, int> layerByNode,
  ) {
    return switch (filter) {
      GraphEdgeFilter.all => edges,
      GraphEdgeFilter.ownership => edges
          .where((e) => e.relationshipType != RelationshipType.officerDirector)
          .toList(),
      GraphEdgeFilter.officers => edges
          .where((e) => e.relationshipType == RelationshipType.officerDirector)
          .toList(),
      GraphEdgeFilter.cycles => () {
          final cycleKeys = detectCycleEdgeKeys(edges);
          return edges
              .where((e) => cycleKeys.contains(edgeKey(e)))
              .toList();
        }(),
    };
  }

  /// Formats an edge label consistently across Canvas and SVG export.
  static String edgeLabel(OwnershipEdge edge) {
    if (edge.relationshipType == RelationshipType.officerDirector) {
      return 'Director';
    }
    if (edge.sharePctMin != null && edge.sharePctMax != null) {
      final min = edge.sharePctMin!;
      final max = edge.sharePctMax!;
      if ((max - min).abs() < 0.05) {
        return max == max.roundToDouble()
            ? '${max.toInt()}%'
            : '${max.toStringAsFixed(1)}%';
      }
      final minStr = min == min.roundToDouble()
          ? '${min.toInt()}%'
          : '${min.toStringAsFixed(1)}%';
      final maxStr = max == max.roundToDouble()
          ? '${max.toInt()}%'
          : '${max.toStringAsFixed(1)}%';
      return '$minStr–$maxStr';
    }
    return switch (edge.relationshipType) {
      RelationshipType.ultimateParent => 'Ultimate Parent',
      RelationshipType.parentConsolidating => 'Parent',
      RelationshipType.votingRights => 'Voting',
      RelationshipType.controlRight => 'Control',
      RelationshipType.shareholding => 'Shares',
      RelationshipType.officerDirector => 'Director',
    };
  }

  /// Renders [graph] as a self-contained, publication-ready vector `.svg` string.
  static String exportSvg({
    required OwnershipGraphDto graph,
    bool isDark = true,
    GraphEdgeFilter filter = GraphEdgeFilter.all,
  }) {
    final focusId = graph.focusEntity.id;
    final allNodeById = <UuidValue, CanonicalEntity>{
      for (final n in graph.nodes)
        if (n.id != null) n.id!: n,
    };
    if (focusId != null && !allNodeById.containsKey(focusId)) {
      allNodeById[focusId] = graph.focusEntity;
    }

    // 1. Assign deterministic layers using full graph topology so cycle detection
    // remains invariant under filtering.
    final rawLayer = computeLayers(graph, allNodeById);

    // 2. Filter edges & visible nodes.
    final cycleEdgeKeys = detectCycleEdgeKeys(graph.edges);
    final visibleEdges = filterEdges(graph.edges, filter, rawLayer);
    final visibleNodeIds = <UuidValue>{};
    if (focusId != null) visibleNodeIds.add(focusId);
    if (filter == GraphEdgeFilter.all) {
      visibleNodeIds.addAll(allNodeById.keys);
    } else {
      for (final e in visibleEdges) {
        visibleNodeIds.add(e.sourceEntityId);
        visibleNodeIds.add(e.targetEntityId);
      }
    }

    final sortedLayerKeys = visibleNodeIds
        .map((id) => rawLayer[id] ?? 1)
        .toSet()
        .toList()
      ..sort();
    final grouped = <int, List<CanonicalEntity>>{
      for (final k in sortedLayerKeys) k: <CanonicalEntity>[],
    };
    for (final id in visibleNodeIds) {
      final node = allNodeById[id];
      if (node != null) {
        grouped[rawLayer[id] ?? 1]!.add(node);
      }
    }
    for (final list in grouped.values) {
      list.sort((a, b) {
        final aIsPerson = a.entityKind == EntityKind.naturalPerson ? 0 : 1;
        final bIsPerson = b.entityKind == EntityKind.naturalPerson ? 0 : 1;
        if (aIsPerson != bIsPerson) return aIsPerson.compareTo(bIsPerson);
        return a.canonicalName.compareTo(b.canonicalName);
      });
    }

    final wrappedTiers = <List<List<CanonicalEntity>>>[
      for (final key in sortedLayerKeys) wrapLayerRows(grouped[key]!),
    ];
    final maxCols = wrappedTiers.fold<int>(
      1,
      (best, subRows) => subRows.fold<int>(
        best,
        (b, r) => math.max(b, r.length),
      ),
    );
    final width = math.max(
      760.0,
      _padX * 2 + maxCols * _nodeWidth + math.max(0, maxCols - 1) * _hGap,
    );

    var cursorY = _padTop;
    final rects = <UuidValue, _SvgRect>{};
    for (var tierIdx = 0; tierIdx < wrappedTiers.length; tierIdx++) {
      if (tierIdx > 0) cursorY += _vGap;
      final subRows = wrappedTiers[tierIdx];
      for (var subIdx = 0; subIdx < subRows.length; subIdx++) {
        if (subIdx > 0) cursorY += _subRowGap;
        final rowNodes = subRows[subIdx];
        final rowWidth = rowNodes.length * _nodeWidth +
            math.max(0, rowNodes.length - 1) * _hGap;
        final startX = (width - rowWidth) / 2;
        for (var colIdx = 0; colIdx < rowNodes.length; colIdx++) {
          final node = rowNodes[colIdx];
          final id = node.id;
          if (id != null) {
            rects[id] = _SvgRect(
              startX + colIdx * (_nodeWidth + _hGap),
              cursorY,
              _nodeWidth,
              _nodeHeight,
            );
          }
        }
        cursorY += _nodeHeight;
      }
    }
    final height = math.max(420.0, cursorY + _padBottom);

    // Palette matching Zylvani UI Mono Dark / Light.
    final bg = isDark ? '#0B0D11' : '#F8FAFC';
    final surface = isDark ? '#141820' : '#FFFFFF';
    final border = isDark ? '#2A3140' : '#CBD5E1';
    final gridDot = isDark ? '#1E2533' : '#E2E8F0';
    final textPrimary = isDark ? '#F3F4F6' : '#0F172A';
    final textMuted = isDark ? '#9CA3AF' : '#475569';
    final accent = isDark ? '#60A5FA' : '#2563EB';
    final accentBg = isDark ? '#172554' : '#DBEAFE';
    final personBorder = isDark ? '#93C5FD' : '#1D4ED8';
    final cycleColor = isDark ? '#F59E0B' : '#B45309';
    final cycleBg = isDark ? '#451A03' : '#FEF3C7';
    final suppressedColor = isDark ? '#F87171' : '#B91C1C';
    final suppressedBg = isDark ? '#450A0A' : '#FEE2E2';
    final edgeStroke = isDark ? '#64748B' : '#64748B';

    final uboIds = <UuidValue>{for (final u in graph.ubos) u.ownerId};
    final stakeByOwner = <UuidValue, OwnershipStakeDto>{
      for (final s in graph.stakes) s.ownerId: s,
    };
    final primaryIdByEntity = <UuidValue, EntityIdentifier>{};
    for (final ident in graph.identifiers) {
      primaryIdByEntity.putIfAbsent(ident.entityId, () => ident);
    }

    final buf = StringBuffer();
    buf.writeln(
      '<svg xmlns="http://www.w3.org/2000/svg" '
      'viewBox="0 0 ${width.toStringAsFixed(0)} ${height.toStringAsFixed(0)}" '
      'width="${width.toStringAsFixed(0)}" height="${height.toStringAsFixed(0)}">',
    );
    buf.writeln('  <defs>');
    buf.writeln(
      '    <pattern id="earendil-grid" width="24" height="24" patternUnits="userSpaceOnUse">'
      '<circle cx="1" cy="1" r="1" fill="$gridDot" />'
      '</pattern>',
    );
    buf.writeln(
      '    <marker id="arrow-normal" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">'
      '<path d="M 0 1 L 10 5 L 0 9 z" fill="$edgeStroke" />'
      '</marker>',
    );
    buf.writeln(
      '    <marker id="arrow-accent" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">'
      '<path d="M 0 1 L 10 5 L 0 9 z" fill="$accent" />'
      '</marker>',
    );
    buf.writeln(
      '    <marker id="arrow-cycle" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">'
      '<path d="M 0 1 L 10 5 L 0 9 z" fill="$cycleColor" />'
      '</marker>',
    );
    buf.writeln('  </defs>');

    // Background + dot grid.
    buf.writeln(
      '  <rect width="100%" height="100%" fill="$bg" rx="10" />',
    );
    buf.writeln(
      '  <rect width="100%" height="100%" fill="url(#earendil-grid)" rx="10" />',
    );

    // Header bar.
    final filterTag = filter == GraphEdgeFilter.all
        ? 'All relationships'
        : 'Filter: ${filter.name}';
    final titleText = escapeXml(
      '${graph.focusEntity.canonicalName} · Ownership &amp; People Graph',
    ).replaceAll('&amp;amp;', '&amp;');
    buf.writeln(
      '  <text x="24" y="30" fill="$textPrimary" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="14" font-weight="700">$titleText</text>',
    );
    buf.writeln(
      '  <text x="${(width - 24).toStringAsFixed(0)}" y="30" text-anchor="end" fill="$textMuted" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="11" font-weight="600">${escapeXml(filterTag)} · ${rects.length} nodes · ${visibleEdges.length} edges</text>',
    );

    // Group parallel edges between the same (source, target) pair.
    final groupedEdges = <String, List<OwnershipEdge>>{};
    for (final edge in visibleEdges) {
      final key = '${edge.sourceEntityId}->${edge.targetEntityId}';
      groupedEdges.putIfAbsent(key, () => <OwnershipEdge>[]).add(edge);
    }

    // Render vector edges.
    buf.writeln('  <g id="edges">');
    for (final parallel in groupedEdges.values) {
      final primary = parallel.first;
      final srcRect = rects[primary.sourceEntityId];
      final dstRect = rects[primary.targetEntityId];
      if (srcRect == null || dstRect == null) continue;

      final isCycle = cycleEdgeKeys.contains(edgeKey(primary));
      final hasOwnership = parallel.any(
        (e) => e.relationshipType != RelationshipType.officerDirector,
      );
      final strokeColor = isCycle
          ? cycleColor
          : hasOwnership
              ? accent
              : edgeStroke;
      final markerId = isCycle
          ? 'url(#arrow-cycle)'
          : hasOwnership
              ? 'url(#arrow-accent)'
              : 'url(#arrow-normal)';

      final labels = <String>[];
      for (final e in parallel) {
        final lbl = edgeLabel(e);
        if (lbl.isNotEmpty && !labels.contains(lbl)) {
          labels.add(lbl);
        }
      }
      final mergedLabel = labels.join(' · ');

      double midX;
      double midY;
      String pathD;

      if (isCycle) {
        final startX = srcRect.right;
        final startY = srcRect.centerY;
        final endX = dstRect.right;
        final endY = dstRect.centerY;
        final arcX = math.max(startX, endX) + 54;
        pathD =
            'M ${startX.toStringAsFixed(1)} ${startY.toStringAsFixed(1)} '
            'C ${arcX.toStringAsFixed(1)} ${startY.toStringAsFixed(1)}, '
            '${arcX.toStringAsFixed(1)} ${endY.toStringAsFixed(1)}, '
            '${endX.toStringAsFixed(1)} ${endY.toStringAsFixed(1)}';
        midX = arcX - 8;
        midY = (startY + endY) / 2;
      } else {
        final startX = srcRect.centerX;
        final startY = srcRect.bottom;
        final endX = dstRect.centerX;
        final endY = dstRect.top;
        final ctrlY = (startY + endY) / 2;
        pathD =
            'M ${startX.toStringAsFixed(1)} ${startY.toStringAsFixed(1)} '
            'C ${startX.toStringAsFixed(1)} ${ctrlY.toStringAsFixed(1)}, '
            '${endX.toStringAsFixed(1)} ${ctrlY.toStringAsFixed(1)}, '
            '${endX.toStringAsFixed(1)} ${endY.toStringAsFixed(1)}';
        midX = (startX + endX) / 2;
        midY = ctrlY;
      }

      final dashAttr = isCycle ? ' stroke-dasharray="5 3"' : '';
      buf.writeln(
        '    <path d="$pathD" fill="none" stroke="$strokeColor" stroke-width="${isCycle ? '2.0' : '1.6'}"$dashAttr marker-end="$markerId" />',
      );

      if (mergedLabel.isNotEmpty) {
        final pillW = math.max(46.0, mergedLabel.length * 6.4 + 14);
        const pillH = 20.0;
        final pillX = midX - pillW / 2;
        final pillY = midY - pillH / 2;
        final pillBorder = isCycle ? cycleColor : border;
        final pillFill = isCycle ? cycleBg : surface;
        final pillText = isCycle ? cycleColor : textPrimary;
        buf.writeln(
          '    <rect x="${pillX.toStringAsFixed(1)}" y="${pillY.toStringAsFixed(1)}" width="${pillW.toStringAsFixed(1)}" height="${pillH.toStringAsFixed(1)}" rx="6" fill="$pillFill" stroke="$pillBorder" stroke-width="1" />',
        );
        buf.writeln(
          '    <text x="${midX.toStringAsFixed(1)}" y="${(midY + 3.5).toStringAsFixed(1)}" text-anchor="middle" fill="$pillText" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="10" font-weight="600">${escapeXml(mergedLabel)}</text>',
        );
      }
    }
    buf.writeln('  </g>');

    // Render vector node cards.
    buf.writeln('  <g id="nodes">');
    for (final entry in rects.entries) {
      final id = entry.key;
      final r = entry.value;
      final node = allNodeById[id]!;
      final isFocus = id == focusId;
      final isPerson = node.entityKind == EntityKind.naturalPerson;
      final isUbo = uboIds.contains(id);
      final stake = stakeByOwner[id];
      final primaryId = primaryIdByEntity[id];

      final cardStroke = isFocus
          ? accent
          : isPerson
              ? personBorder
              : border;
      final strokeWidth = isFocus ? '2.2' : '1.2';

      buf.writeln(
        '    <rect x="${r.left.toStringAsFixed(1)}" y="${r.top.toStringAsFixed(1)}" width="${r.width.toStringAsFixed(1)}" height="${r.height.toStringAsFixed(1)}" rx="10" fill="$surface" stroke="$cardStroke" stroke-width="$strokeWidth" />',
      );

      // Kind / Jurisdiction header tag.
      final kindLabel = isPerson ? 'PERSON' : 'COMPANY';
      final tagText = '$kindLabel · ${node.primaryJurisdiction}';
      buf.writeln(
        '    <text x="${(r.left + 12).toStringAsFixed(1)}" y="${(r.top + 20).toStringAsFixed(1)}" fill="${isPerson ? personBorder : textMuted}" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="9.5" font-weight="700">${escapeXml(tagText)}</text>',
      );

      // Right-aligned badge: UBO >=25% or [Suppressed] or Focus.
      if (node.privacySuppressed) {
        final bx = r.right - 84;
        buf.writeln(
          '    <rect x="${bx.toStringAsFixed(1)}" y="${(r.top + 8).toStringAsFixed(1)}" width="74" height="17" rx="5" fill="$suppressedBg" />',
        );
        buf.writeln(
          '    <text x="${(bx + 37).toStringAsFixed(1)}" y="${(r.top + 19.5).toStringAsFixed(1)}" text-anchor="middle" fill="$suppressedColor" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="9" font-weight="700">[Suppressed]</text>',
        );
      } else if (isUbo && stake != null) {
        final pctStr = _formatStakePct(stake);
        final badgeText = 'UBO $pctStr';
        final bw = math.max(58.0, badgeText.length * 5.8 + 12);
        final bx = r.right - bw - 10;
        buf.writeln(
          '    <rect x="${bx.toStringAsFixed(1)}" y="${(r.top + 8).toStringAsFixed(1)}" width="${bw.toStringAsFixed(1)}" height="17" rx="5" fill="$accentBg" stroke="$accent" stroke-width="0.8" />',
        );
        buf.writeln(
          '    <text x="${(bx + bw / 2).toStringAsFixed(1)}" y="${(r.top + 19.5).toStringAsFixed(1)}" text-anchor="middle" fill="$accent" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="9" font-weight="700">${escapeXml(badgeText)}</text>',
        );
      } else if (isFocus) {
        final bx = r.right - 56;
        buf.writeln(
          '    <rect x="${bx.toStringAsFixed(1)}" y="${(r.top + 8).toStringAsFixed(1)}" width="46" height="17" rx="5" fill="$accentBg" />',
        );
        buf.writeln(
          '    <text x="${(bx + 23).toStringAsFixed(1)}" y="${(r.top + 19.5).toStringAsFixed(1)}" text-anchor="middle" fill="$accent" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="9" font-weight="700">FOCUS</text>',
        );
      }

      // 2-line wrapped canonical name.
      final wrapped = _wrapTwoLines(node.canonicalName, maxCharsPerLine: 26);
      buf.writeln(
        '    <text x="${(r.left + 12).toStringAsFixed(1)}" y="${(r.top + 44).toStringAsFixed(1)}" fill="$textPrimary" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="12.5" font-weight="700">${escapeXml(wrapped.first)}</text>',
      );
      if (wrapped.length > 1) {
        buf.writeln(
          '    <text x="${(r.left + 12).toStringAsFixed(1)}" y="${(r.top + 60).toStringAsFixed(1)}" fill="$textPrimary" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="12.5" font-weight="700">${escapeXml(wrapped[1])}</text>',
        );
      }

      // Identifier or subtitle footer.
      final subtitle = primaryId != null
          ? '${_schemeShort(primaryId.scheme)}: ${primaryId.value}'
          : (isPerson ? 'Natural Person' : node.status);
      buf.writeln(
        '    <text x="${(r.left + 12).toStringAsFixed(1)}" y="${(r.bottom - 14).toStringAsFixed(1)}" fill="$textMuted" font-family="ui-monospace, SFMono-Regular, Menlo, monospace" font-size="10">${escapeXml(_truncate(subtitle, 30))}</text>',
      );
    }
    buf.writeln('  </g>');

    // Provenance footer bar.
    final asOfStr = graph.asOf.toIso8601String().split('T').first;
    final regs = graph.provenanceRegistries.isEmpty
        ? 'Earendil'
        : graph.provenanceRegistries.join(', ');
    final cycleNote = graph.detectedCyclesCount > 0
        ? ' · ${graph.detectedCyclesCount} cycle(s) terminated safely'
        : '';
    final footerText =
        'Earendil by Zylvani · As of $asOfStr · Registries: $regs$cycleNote';
    buf.writeln(
      '  <line x1="24" y1="${(height - 34).toStringAsFixed(0)}" x2="${(width - 24).toStringAsFixed(0)}" y2="${(height - 34).toStringAsFixed(0)}" stroke="$border" stroke-width="1" />',
    );
    buf.writeln(
      '  <text x="24" y="${(height - 15).toStringAsFixed(0)}" fill="$textMuted" font-family="Inter, system-ui, -apple-system, sans-serif" font-size="10.5">${escapeXml(footerText)}</text>',
    );

    buf.writeln('</svg>');
    return buf.toString();
  }

  /// Computes deterministic node layers matching [InteractiveOwnershipGraph].
  static Map<UuidValue, int> computeLayers(
    OwnershipGraphDto graph,
    Map<UuidValue, CanonicalEntity> nodeById,
  ) {
    final focusId = graph.focusEntity.id;
    final rawLayer = <UuidValue, int>{};
    if (focusId != null) {
      rawLayer[focusId] = 0;

      if (graph.focusEntity.entityKind == EntityKind.naturalPerson) {
        final directCompanies = <UuidValue>{};
        for (final edge in graph.edges) {
          if (edge.sourceEntityId == focusId) {
            rawLayer.putIfAbsent(edge.targetEntityId, () => 1);
            directCompanies.add(edge.targetEntityId);
          }
        }
        for (final edge in graph.edges) {
          if (directCompanies.contains(edge.sourceEntityId) &&
              !rawLayer.containsKey(edge.targetEntityId)) {
            rawLayer[edge.targetEntityId] = 2;
          }
          if (directCompanies.contains(edge.targetEntityId) &&
              !rawLayer.containsKey(edge.sourceEntityId)) {
            rawLayer[edge.sourceEntityId] = 2;
          }
        }
      } else {
        var upFrontier = <UuidValue>{focusId};
        for (var hop = 1; hop <= 3 && upFrontier.isNotEmpty; hop++) {
          final next = <UuidValue>{};
          for (final cur in upFrontier) {
            for (final edge in graph.edges) {
              if (edge.targetEntityId == cur &&
                  !rawLayer.containsKey(edge.sourceEntityId)) {
                rawLayer[edge.sourceEntityId] = -hop;
                next.add(edge.sourceEntityId);
              }
            }
          }
          upFrontier = next;
        }

        var downFrontier = <UuidValue>{focusId};
        for (var hop = 1; hop <= 2 && downFrontier.isNotEmpty; hop++) {
          final next = <UuidValue>{};
          for (final cur in downFrontier) {
            for (final edge in graph.edges) {
              if (edge.sourceEntityId == cur &&
                  !rawLayer.containsKey(edge.targetEntityId)) {
                rawLayer[edge.targetEntityId] = hop;
                next.add(edge.targetEntityId);
              }
            }
          }
          downFrontier = next;
        }
      }
    }

    for (final id in nodeById.keys) {
      rawLayer.putIfAbsent(id, () => 1);
    }
    return rawLayer;
  }

  /// Formats a clean, provenance-backed Markdown dossier ready to paste into
  /// investigation notes or compliance reports.
  static String buildDossierMarkdown({
    required EntityDossierDto dossier,
    OwnershipGraphDto? graph,
  }) {
    final entity = dossier.entity;
    final asOfStr = (graph?.asOf ?? DateTime.now().toUtc())
        .toIso8601String()
        .split('T')
        .first;
    final registries = dossier.assertions
        .map((a) => a.sourceRegistry)
        .toSet()
        .toList()
      ..sort();

    final buf = StringBuffer();
    buf.writeln('# ${entity.canonicalName}');
    buf.writeln();
    buf.writeln(
      '- **Jurisdiction:** ${entity.primaryJurisdiction} · **Kind:** ${entity.entityKind.name} · **Status:** ${entity.status}',
    );
    buf.writeln('- **As of:** $asOfStr · **Registries:** ${registries.isEmpty ? 'N/A' : registries.join(', ')}');
    if (registries.length >= 2) {
      buf.writeln('- **Verification:** Multi-Registry Verified (${registries.length} registries)');
    }
    buf.writeln();

    buf.writeln('## Official Identifiers');
    if (dossier.identifiers.isEmpty) {
      buf.writeln('_No official identifiers recorded._');
    } else {
      buf.writeln('| Scheme | Country | Value | Status |');
      buf.writeln('| :--- | :--- | :--- | :--- |');
      for (final id in dossier.identifiers) {
        buf.writeln(
          '| ${_schemeShort(id.scheme)} | ${id.country} | `${id.value}` | ${id.status} |',
        );
      }
    }
    buf.writeln();

    if (graph != null && graph.ubos.isNotEmpty) {
      buf.writeln('## Ultimate Beneficial Owners (≥25%)');
      buf.writeln('| Owner | Kind | Effective Ownership | Paths |');
      buf.writeln('| :--- | :--- | :--- | :--- |');
      for (final ubo in graph.ubos) {
        buf.writeln(
          '| ${ubo.ownerName} | ${ubo.ownerKind.name} | ${_formatStakePct(ubo)} | ${ubo.pathCount} |',
        );
      }
      buf.writeln();
    }

    if (graph != null && graph.officers.isNotEmpty) {
      buf.writeln('## Officers & Directors');
      buf.writeln('| Name | Role | Company |');
      buf.writeln('| :--- | :--- | :--- |');
      for (final o in graph.officers) {
        buf.writeln('| ${o.officerName} | ${o.roleBasis ?? 'Director'} | ${o.companyName} |');
      }
      buf.writeln();
    }

    buf.writeln('## Provenance & SHA-256 Source Assertions');
    if (dossier.assertions.isEmpty) {
      buf.writeln('_No source assertions recorded._');
    } else {
      buf.writeln('| Registry | License | Observed (UTC) | Payload SHA-256 |');
      buf.writeln('| :--- | :--- | :--- | :--- |');
      for (final a in dossier.assertions) {
        final obs = a.observedAt.toIso8601String().split('T').first;
        final shortSha = a.payloadSha256.length > 16
            ? '${a.payloadSha256.substring(0, 16)}…'
            : a.payloadSha256;
        buf.writeln(
          '| ${a.sourceRegistry} | ${a.licenseId} | $obs | `$shortSha` |',
        );
      }
    }
    buf.writeln();
    buf.writeln('_Exported from Earendil by Zylvani._');
    return buf.toString();
  }

  static String _formatStakePct(OwnershipStakeDto stake) {
    final min = stake.effectiveMinPct;
    final max = stake.effectiveMaxPct;
    if ((max - min).abs() < 0.05) {
      return max == max.roundToDouble()
          ? '${max.toInt()}%'
          : '${max.toStringAsFixed(1)}%';
    }
    final minStr = min == min.roundToDouble()
        ? '${min.toInt()}%'
        : '${min.toStringAsFixed(1)}%';
    final maxStr = max == max.roundToDouble()
        ? '${max.toInt()}%'
        : '${max.toStringAsFixed(1)}%';
    return '$minStr–$maxStr';
  }

  static List<String> _wrapTwoLines(String text, {required int maxCharsPerLine}) {
    final words = text.trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return [''];
    final line1 = StringBuffer();
    var idx = 0;
    while (idx < words.length) {
      final w = words[idx];
      if (line1.isEmpty) {
        line1.write(_truncate(w, maxCharsPerLine));
        idx++;
      } else if (line1.length + 1 + w.length <= maxCharsPerLine) {
        line1.write(' $w');
        idx++;
      } else {
        break;
      }
    }
    if (idx >= words.length) return [line1.toString()];
    final rest = words.sublist(idx).join(' ');
    return [line1.toString(), _truncate(rest, maxCharsPerLine)];
  }

  static String _truncate(String s, int maxLen) =>
      s.length <= maxLen ? s : '${s.substring(0, maxLen - 1)}…';

  static String _schemeShort(IdentifierScheme scheme) => switch (scheme) {
        IdentifierScheme.nzbn => 'NZBN',
        IdentifierScheme.nzCompanyNumber => 'NZ Co.',
        IdentifierScheme.auAbn => 'ABN',
        IdentifierScheme.auAcn => 'ACN',
        IdentifierScheme.gleifLei => 'LEI',
        IdentifierScheme.ukCrn => 'UK CRN',
        IdentifierScheme.usCik => 'US CIK',
        IdentifierScheme.usEin => 'US EIN',
        IdentifierScheme.other => 'ID',
      };
}

class _SvgRect {
  const _SvgRect(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;
  double get centerX => left + width / 2;
  double get centerY => top + height / 2;
}
