import 'dart:math' as math;

import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

import '../services/browser_file_download.dart';
import '../services/graph_csv_exporter.dart';
import '../services/graph_svg_exporter.dart';

/// Interactive pan/zoom layered directed graph for Earendil company & people
/// ownership chains, UBO badges, UK PSC bands, and circular cross-shareholdings.
class InteractiveOwnershipGraph extends StatefulWidget {
  const InteractiveOwnershipGraph({
    super.key,
    required this.graph,
    required this.onSelectNode,
    this.height = 460,
    this.onExpandFullscreen,
  });

  final OwnershipGraphDto graph;
  final ValueChanged<UuidValue> onSelectNode;
  final double height;
  final VoidCallback? onExpandFullscreen;

  @override
  State<InteractiveOwnershipGraph> createState() =>
      _InteractiveOwnershipGraphState();
}

class _InteractiveOwnershipGraphState extends State<InteractiveOwnershipGraph> {
  final TransformationController _transformController =
      TransformationController();
  double _zoom = 1.0;
  double _lastCanvasWidth = 640.0;
  double _lastCanvasHeight = 420.0;
  double _lastViewportWidth = 640.0;
  double _lastViewportHeight = 420.0;
  UuidValue? _fittedForFocusId;
  GraphEdgeFilter _fittedForFilter = GraphEdgeFilter.all;
  GraphEdgeFilter _edgeFilter = GraphEdgeFilter.all;
  UuidValue? _hoveredNodeId;
  String? _svgExportFeedback;
  String? _csvExportFeedback;
  final TextEditingController _nodeSearchController = TextEditingController();
  String _nodeSearchQuery = '';
  String? _selectedJurisdiction;
  _GraphLayout? _lastLayout;

  static const double _nodeWidth = 238;
  static const double _nodeHeight = 112;
  static const double _hGap = 28;
  static const double _vGap = 86;
  static const double _subRowGap = 36;
  static const double _padX = 48;
  static const double _padY = 44;

  @override
  void didUpdateWidget(covariant InteractiveOwnershipGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.graph.focusEntity.id != widget.graph.focusEntity.id ||
        oldWidget.graph.asOf != widget.graph.asOf ||
        oldWidget.graph.nodes.length != widget.graph.nodes.length ||
        oldWidget.graph.edges.length != widget.graph.edges.length) {
      _fittedForFocusId = null;
      _hoveredNodeId = null;
      if (oldWidget.graph.focusEntity.id != widget.graph.focusEntity.id) {
        _edgeFilter = GraphEdgeFilter.all;
        _nodeSearchQuery = '';
        _selectedJurisdiction = null;
        _nodeSearchController.clear();
      }
    }
  }

  @override
  void dispose() {
    _nodeSearchController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(0.35, 2.0);
    setState(() => _zoom = clamped);
    _transformController.value = Matrix4.diagonal3Values(clamped, clamped, 1.0);
  }

  void _centerOnNode(UuidValue nodeId, _GraphLayout layout) {
    final rect = layout.rects[nodeId];
    if (rect == null) return;
    final targetScale = math.max(_zoom, 0.78).clamp(0.55, 1.25);
    final dx = (_lastViewportWidth / 2) - rect.center.dx * targetScale;
    final dy = (_lastViewportHeight / 2) - rect.center.dy * targetScale;
    final matrix = Matrix4.identity()
      ..setEntry(0, 3, dx)
      ..setEntry(1, 3, dy)
      ..setEntry(0, 0, targetScale)
      ..setEntry(1, 1, targetScale);
    _transformController.value = matrix;
    if (mounted) {
      setState(() => _zoom = targetScale);
    }
  }

  void _applyFitTransform({
    required double viewportWidth,
    required double viewportHeight,
    required double canvasWidth,
    required double canvasHeight,
    bool updateState = true,
  }) {
    final scaleX = (viewportWidth - 16) / canvasWidth;
    final scaleY = (viewportHeight - 68) / canvasHeight;
    final fitScale = math.min(1.0, math.min(scaleX, scaleY)).clamp(0.38, 1.0);
    final dx = math.max(0.0, (viewportWidth - canvasWidth * fitScale) / 2);
    const dy = 34.0;
    final matrix = Matrix4.identity()
      ..setEntry(0, 3, dx)
      ..setEntry(1, 3, dy)
      ..setEntry(0, 0, fitScale)
      ..setEntry(1, 1, fitScale);
    _transformController.value = matrix;
    if (updateState && mounted) {
      setState(() => _zoom = fitScale);
    } else {
      _zoom = fitScale;
    }
  }

  void _resetView() {
    _applyFitTransform(
      viewportWidth: _lastViewportWidth,
      viewportHeight: _lastViewportHeight,
      canvasWidth: _lastCanvasWidth,
      canvasHeight: _lastCanvasHeight,
    );
  }

  void _selectFilter(GraphEdgeFilter next) {
    if (_edgeFilter == next) return;
    setState(() {
      _edgeFilter = next;
      _fittedForFocusId = null;
    });
  }

  void _exportGraphCsv(List<OwnershipEdge> visibleEdges) {
    final csv = GraphCsvExporter.exportCsv(
      graph: widget.graph,
      visibleEdges: visibleEdges,
    );
    final filename = GraphCsvExporter.suggestedFilename(
      widget.graph.focusEntity.canonicalName,
    );
    final downloaded = downloadTextFile(
      filename: filename,
      content: csv,
      mimeType: 'text/csv;charset=utf-8',
    );
    if (!downloaded) {
      Clipboard.setData(ClipboardData(text: csv));
    }
    setState(() {
      _csvExportFeedback = downloaded ? 'CSV saved' : 'CSV copied';
    });
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _csvExportFeedback = null);
    });
  }

  Future<void> _exportVectorSvg(bool isDark) async {
    final svg = GraphSvgExporter.exportSvg(
      graph: widget.graph,
      isDark: isDark,
      filter: _edgeFilter,
    );
    final slug = GraphSvgExporter.toFilenameSlug(
      widget.graph.focusEntity.canonicalName,
    );
    final filename = '$slug-ownership-graph.svg';
    final downloaded = downloadTextFile(
      filename: filename,
      content: svg,
      mimeType: 'image/svg+xml;charset=utf-8',
    );
    if (!downloaded) {
      try {
        await Clipboard.setData(ClipboardData(text: svg));
      } catch (_) {
        // Ignore clipboard errors in restricted environments.
      }
    }
    if (!mounted) return;
    setState(() {
      _svgExportFeedback = downloaded ? 'SVG saved' : 'SVG copied';
    });
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _svgExportFeedback = null);
      }
    });
  }

  _GraphLayout _computeLayout(
    OwnershipGraphDto graph, {
    required Map<UuidValue, int> rawLayer,
    required List<OwnershipEdge> visibleEdges,
  }) {
    final focusId = graph.focusEntity.id;
    final allNodeById = <UuidValue, CanonicalEntity>{
      for (final n in graph.nodes)
        if (n.id != null) n.id!: n,
    };
    if (focusId != null && !allNodeById.containsKey(focusId)) {
      allNodeById[focusId] = graph.focusEntity;
    }

    final visibleNodeIds = <UuidValue>{};
    if (focusId != null) visibleNodeIds.add(focusId);
    if (_edgeFilter == GraphEdgeFilter.all) {
      visibleNodeIds.addAll(allNodeById.keys);
    } else {
      for (final e in visibleEdges) {
        visibleNodeIds.add(e.sourceEntityId);
        visibleNodeIds.add(e.targetEntityId);
      }
    }

    final nodeById = <UuidValue, CanonicalEntity>{
      for (final id in visibleNodeIds)
        if (allNodeById.containsKey(id)) id: allNodeById[id]!,
    };

    final sortedLayerKeys = nodeById.keys
        .map((id) => rawLayer[id] ?? 1)
        .toSet()
        .toList()
      ..sort();
    final grouped = <int, List<CanonicalEntity>>{
      for (final k in sortedLayerKeys) k: <CanonicalEntity>[],
    };
    for (final entry in nodeById.entries) {
      grouped[rawLayer[entry.key] ?? 1]!.add(entry.value);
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
      for (final key in sortedLayerKeys)
        GraphSvgExporter.wrapLayerRows(grouped[key]!),
    ];
    final maxCols = wrappedTiers.fold<int>(
      1,
      (best, subRows) => subRows.fold<int>(
        best,
        (b, r) => math.max(b, r.length),
      ),
    );
    final canvasWidth = math.max(
      640.0,
      _padX * 2 + maxCols * _nodeWidth + math.max(0, maxCols - 1) * _hGap,
    );

    var cursorY = _padY;
    final rects = <UuidValue, Rect>{};
    for (var tierIdx = 0; tierIdx < wrappedTiers.length; tierIdx++) {
      if (tierIdx > 0) cursorY += _vGap;
      final subRows = wrappedTiers[tierIdx];
      for (var subIdx = 0; subIdx < subRows.length; subIdx++) {
        if (subIdx > 0) cursorY += _subRowGap;
        final rowNodes = subRows[subIdx];
        final rowWidth =
            rowNodes.length * _nodeWidth +
            math.max(0, rowNodes.length - 1) * _hGap;
        final startX = (canvasWidth - rowWidth) / 2;
        for (var colIdx = 0; colIdx < rowNodes.length; colIdx++) {
          final node = rowNodes[colIdx];
          final id = node.id;
          if (id != null) {
            rects[id] = Rect.fromLTWH(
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
    final canvasHeight = math.max(widget.height - 96, cursorY + _padY);

    return _GraphLayout(
      width: canvasWidth,
      height: canvasHeight,
      rects: rects,
      nodeById: nodeById,
      layerByNode: rawLayer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ZylvaniTheme.of(context).colors;
    final graph = widget.graph;
    final focusId = graph.focusEntity.id;

    final allNodeById = <UuidValue, CanonicalEntity>{
      for (final n in graph.nodes)
        if (n.id != null) n.id!: n,
    };
    if (focusId != null && !allNodeById.containsKey(focusId)) {
      allNodeById[focusId] = graph.focusEntity;
    }

    final rawLayer = GraphSvgExporter.computeLayers(graph, allNodeById);
    final ownershipEdges = GraphSvgExporter.filterEdges(
      graph.edges,
      GraphEdgeFilter.ownership,
      rawLayer,
    );
    final officerEdges = GraphSvgExporter.filterEdges(
      graph.edges,
      GraphEdgeFilter.officers,
      rawLayer,
    );
    final cycleEdgeKeys = GraphSvgExporter.detectCycleEdgeKeys(graph.edges);
    final cycleEdges = GraphSvgExporter.filterEdges(
      graph.edges,
      GraphEdgeFilter.cycles,
      rawLayer,
    );
    final visibleEdges = GraphSvgExporter.filterEdges(
      graph.edges,
      _edgeFilter,
      rawLayer,
    );

    final layout = _computeLayout(
      graph,
      rawLayer: rawLayer,
      visibleEdges: visibleEdges,
    );

    final uboIds = <UuidValue>{
      for (final u in graph.ubos) u.ownerId,
    };
    final stakeByOwner = <UuidValue, OwnershipStakeDto>{
      for (final s in graph.stakes) s.ownerId: s,
    };
    final primaryIdByEntity = <UuidValue, EntityIdentifier>{};
    for (final ident in graph.identifiers) {
      primaryIdByEntity.putIfAbsent(ident.entityId, () => ident);
    }
    _lastLayout = layout;

    // Compute jurisdiction breakdown across all laid-out nodes.
    final jurisdictionCountMap = <String, int>{};
    for (final node in layout.nodeById.values) {
      final code = node.primaryJurisdiction.trim().toUpperCase();
      if (code.isNotEmpty) {
        jurisdictionCountMap[code] = (jurisdictionCountMap[code] ?? 0) + 1;
      }
    }
    final sortedJurisdictions = jurisdictionCountMap.entries.toList()
      ..sort((a, b) {
        final c = b.value.compareTo(a.value);
        if (c != 0) return c;
        return a.key.compareTo(b.key);
      });
    final activeJurisdiction =
        (_selectedJurisdiction != null &&
                jurisdictionCountMap.containsKey(_selectedJurisdiction))
            ? _selectedJurisdiction
            : null;

    final normalizedSearch = _nodeSearchQuery.trim().toLowerCase();
    final hasActiveHighlight =
        normalizedSearch.isNotEmpty || activeJurisdiction != null;
    final matchedNodeIds = <UuidValue>{};
    if (hasActiveHighlight) {
      for (final entry in layout.nodeById.entries) {
        final node = entry.value;
        final nodeJur = node.primaryJurisdiction.trim().toUpperCase();
        final idVal = primaryIdByEntity[entry.key]?.value ?? '';
        final matchesJur =
            activeJurisdiction == null || nodeJur == activeJurisdiction;
        final matchesText = normalizedSearch.isEmpty ||
            node.canonicalName.toLowerCase().contains(normalizedSearch) ||
            nodeJur.toLowerCase().contains(normalizedSearch) ||
            idVal.toLowerCase().contains(normalizedSearch);
        if (matchesJur && matchesText) {
          matchedNodeIds.add(entry.key);
        }
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cycleColor = isDark
        ? const Color(0xFFF59E0B)
        : const Color(0xFFB45309);
    final personBorderColor = isDark
        ? const Color(0xFF93C5FD)
        : const Color(0xFF1D4ED8);

    // Inspected node summary for the relationship inspector pill.
    final inspectedId =
        (_hoveredNodeId != null && layout.nodeById.containsKey(_hoveredNodeId))
            ? _hoveredNodeId
            : focusId;
    final inspectedNode =
        inspectedId != null ? layout.nodeById[inspectedId] : null;
    final incomingCount = inspectedId == null
        ? 0
        : visibleEdges.where((e) => e.targetEntityId == inspectedId).length;
    final outgoingCount = inspectedId == null
        ? 0
        : visibleEdges.where((e) => e.sourceEntityId == inspectedId).length;

    return Container(
      height: widget.height,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          // Top interactive toolbar: edge filter pills + Export SVG + zoom controls.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _filterChip(
                      colors,
                      label: 'All (${graph.edges.length})',
                      selected: _edgeFilter == GraphEdgeFilter.all,
                      onTap: () => _selectFilter(GraphEdgeFilter.all),
                    ),
                    _filterChip(
                      colors,
                      label: 'Ownership (${ownershipEdges.length})',
                      selected: _edgeFilter == GraphEdgeFilter.ownership,
                      onTap: () => _selectFilter(GraphEdgeFilter.ownership),
                    ),
                    _filterChip(
                      colors,
                      label: 'Officers (${officerEdges.length})',
                      selected: _edgeFilter == GraphEdgeFilter.officers,
                      onTap: () => _selectFilter(GraphEdgeFilter.officers),
                    ),
                    _filterChip(
                      colors,
                      label: 'Cycles (${cycleEdges.length})',
                      selected: _edgeFilter == GraphEdgeFilter.cycles,
                      accentOverride: cycleEdges.isNotEmpty ? cycleColor : null,
                      onTap: () => _selectFilter(GraphEdgeFilter.cycles),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 170,
                      height: 28,
                      child: TextField(
                        controller: _nodeSearchController,
                        style: TextStyle(color: colors.text, fontSize: 11.5),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Find node…',
                          hintStyle: TextStyle(
                            color: colors.textMuted,
                            fontSize: 11.5,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 14,
                            color: colors.textMuted,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 26,
                            minHeight: 24,
                          ),
                          suffixIcon: normalizedSearch.isEmpty
                              ? null
                              : IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 22,
                                    minHeight: 22,
                                  ),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 13,
                                    color: colors.textMuted,
                                  ),
                                  onPressed: () {
                                    _nodeSearchController.clear();
                                    setState(() => _nodeSearchQuery = '');
                                    _resetView();
                                  },
                                ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 5,
                          ),
                          filled: true,
                          fillColor: colors.bg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(
                              color: normalizedSearch.isNotEmpty
                                  ? colors.success
                                  : colors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: colors.accent),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() => _nodeSearchQuery = value);
                          final q = value.trim().toLowerCase();
                          final activeLayout = _lastLayout;
                          if (q.isNotEmpty && activeLayout != null) {
                            for (final entry in activeLayout.nodeById.entries) {
                              final n = entry.value;
                              final idVal =
                                  primaryIdByEntity[entry.key]?.value ?? '';
                              if (n.canonicalName.toLowerCase().contains(q) ||
                                  n.primaryJurisdiction
                                      .toLowerCase()
                                      .contains(q) ||
                                  idVal.toLowerCase().contains(q)) {
                                _centerOnNode(entry.key, activeLayout);
                                break;
                              }
                            }
                          }
                        },
                      ),
                    ),
                    if (normalizedSearch.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (matchedNodeIds.isNotEmpty
                                  ? colors.success
                                  : colors.textMuted)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: (matchedNodeIds.isNotEmpty
                                    ? colors.success
                                    : colors.border)
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          matchedNodeIds.isEmpty
                              ? '0 matches'
                              : '${matchedNodeIds.length} match${matchedNodeIds.length == 1 ? '' : 'es'}',
                          style: TextStyle(
                            color: matchedNodeIds.isNotEmpty
                                ? colors.success
                                : colors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    InkWell(
                      onTap: () => _exportGraphCsv(visibleEdges),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _csvExportFeedback != null
                              ? colors.success.withValues(alpha: 0.14)
                              : colors.bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _csvExportFeedback != null
                                ? colors.success
                                : colors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _csvExportFeedback != null
                                  ? Icons.check_rounded
                                  : Icons.table_view_rounded,
                              size: 13,
                              color: _csvExportFeedback != null
                                  ? colors.success
                                  : colors.text,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _csvExportFeedback ?? 'Export CSV',
                              style: TextStyle(
                                color: _csvExportFeedback != null
                                    ? colors.success
                                    : colors.text,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _exportVectorSvg(isDark),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _svgExportFeedback != null
                              ? colors.success.withValues(alpha: 0.14)
                              : colors.bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _svgExportFeedback != null
                                ? colors.success
                                : colors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _svgExportFeedback != null
                                  ? Icons.check_rounded
                                  : Icons.download_rounded,
                              size: 13,
                              color: _svgExportFeedback != null
                                  ? colors.success
                                  : colors.text,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _svgExportFeedback ?? 'Export SVG',
                              style: TextStyle(
                                color: _svgExportFeedback != null
                                    ? colors.success
                                    : colors.text,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: colors.bg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _zoomBtn(
                            colors,
                            icon: Icons.remove_rounded,
                            tooltip: 'Zoom out',
                            onTap: () => _setZoom(_zoom - 0.15),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              '${(_zoom * 100).round()}%',
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _zoomBtn(
                            colors,
                            icon: Icons.add_rounded,
                            tooltip: 'Zoom in',
                            onTap: () => _setZoom(_zoom + 0.15),
                          ),
                          _zoomBtn(
                            colors,
                            icon: Icons.center_focus_strong_rounded,
                            tooltip: 'Reset view',
                            onTap: _resetView,
                          ),
                          if (widget.onExpandFullscreen != null)
                            _zoomBtn(
                              colors,
                              icon: Icons.open_in_full_rounded,
                              tooltip: 'Expand fullscreen',
                              onTap: widget.onExpandFullscreen!,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Interactive Jurisdiction Breakdown Strip (click to highlight nodes by country).
          if (sortedJurisdictions.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.bg,
                border: Border(bottom: BorderSide(color: colors.border)),
              ),
              child: Wrap(
                spacing: 5,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.public_rounded,
                        size: 12,
                        color: colors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Jurisdictions:',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  for (final entry in sortedJurisdictions.take(8))
                    InkWell(
                      onTap: () {
                        final next =
                            activeJurisdiction == entry.key ? null : entry.key;
                        setState(() => _selectedJurisdiction = next);
                        if (next != null) {
                          for (final n in layout.nodeById.entries) {
                            if (n.value.primaryJurisdiction
                                    .trim()
                                    .toUpperCase() ==
                                next) {
                              _centerOnNode(n.key, layout);
                              break;
                            }
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: activeJurisdiction == entry.key
                              ? colors.success.withValues(alpha: 0.16)
                              : colors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: activeJurisdiction == entry.key
                                ? colors.success
                                : colors.border,
                          ),
                        ),
                        child: Text(
                          '${entry.key} (${entry.value})',
                          style: TextStyle(
                            color: activeJurisdiction == entry.key
                                ? colors.success
                                : colors.text,
                            fontSize: 10.5,
                            fontWeight: activeJurisdiction == entry.key
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (sortedJurisdictions.length > 8)
                    Text(
                      '+${sortedJurisdictions.length - 8} more',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (activeJurisdiction != null)
                    InkWell(
                      onTap: () => setState(() => _selectedJurisdiction = null),
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Text(
                          'Clear',
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          // Interactive graph canvas.
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final vpW = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 640.0;
                final vpH = constraints.maxHeight.isFinite
                    ? constraints.maxHeight
                    : 360.0;
                _lastViewportWidth = vpW;
                _lastViewportHeight = vpH;
                _lastCanvasWidth = layout.width;
                _lastCanvasHeight = layout.height;
                if (_fittedForFocusId != focusId ||
                    _fittedForFilter != _edgeFilter) {
                  _fittedForFocusId = focusId;
                  _fittedForFilter = _edgeFilter;
                  _applyFitTransform(
                    viewportWidth: vpW,
                    viewportHeight: vpH,
                    canvasWidth: layout.width,
                    canvasHeight: layout.height,
                    updateState: false,
                  );
                }

                return Stack(
                  children: [
                    Positioned.fill(
                      child: InteractiveViewer(
                        transformationController: _transformController,
                        constrained: false,
                        boundaryMargin: const EdgeInsets.all(140),
                        minScale: 0.45,
                        maxScale: 2.0,
                        onInteractionEnd: (_) {
                          final scale =
                              _transformController.value.getMaxScaleOnAxis();
                          if ((scale - _zoom).abs() > 0.01) {
                            setState(() => _zoom = scale);
                          }
                        },
                        child: SizedBox(
                          width: layout.width,
                          height: layout.height,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _OwnershipEdgePainter(
                                    edges: visibleEdges,
                                    rects: layout.rects,
                                    layerByNode: layout.layerByNode,
                                    edgeColor: colors.textMuted
                                        .withValues(alpha: 0.65),
                                    accentColor: colors.accent,
                                    cycleColor: cycleColor,
                                    cycleEdgeKeys: cycleEdgeKeys,
                                    labelBgColor: colors.surface,
                                    labelBorderColor: colors.border,
                                    labelTextColor: colors.text,
                                    gridDotColor: colors.border
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                              ),
                              for (final entry in layout.rects.entries)
                                Positioned.fromRect(
                                  rect: entry.value,
                                  child: MouseRegion(
                                    onEnter: (_) => setState(
                                      () => _hoveredNodeId = entry.key,
                                    ),
                                    onExit: (_) {
                                      if (_hoveredNodeId == entry.key) {
                                        setState(() => _hoveredNodeId = null);
                                      }
                                    },
                                    child: _buildNodeCard(
                                      colors: colors,
                                      node: layout.nodeById[entry.key]!,
                                      isFocus: entry.key == focusId,
                                      isUbo: uboIds.contains(entry.key),
                                      stake: stakeByOwner[entry.key],
                                      primaryIdentifier:
                                          primaryIdByEntity[entry.key],
                                      personBorderColor: personBorderColor,
                                      isSearchMatch:
                                          matchedNodeIds.contains(entry.key),
                                      isDimmedBySearch:
                                          hasActiveHighlight &&
                                          !matchedNodeIds.contains(entry.key),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Subtle legend overlay.
                    Positioned(
                      top: 8,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors.border),
                        ),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _legendItem(
                              colors,
                              Icons.apartment_rounded,
                              'Company',
                              colors.textMuted,
                            ),
                            _legendItem(
                              colors,
                              Icons.person_outline_rounded,
                              'Person',
                              personBorderColor,
                            ),
                            _legendItem(
                              colors,
                              Icons.verified_user_outlined,
                              'UBO ≥25%',
                              colors.accent,
                            ),
                            if (graph.detectedCyclesCount > 0)
                              _legendItem(
                                colors,
                                Icons.sync_problem_rounded,
                                'Cycle (${graph.detectedCyclesCount})',
                                cycleColor,
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Relationship inspector & interaction hint strip.
                    Positioned(
                      bottom: 8,
                      left: 10,
                      right: 10,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (inspectedNode != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.border),
                              ),
                              child: Text(
                                '${inspectedId == focusId ? 'Focus' : 'Inspect'}: ${inspectedNode.canonicalName} · $incomingCount incoming · $outgoingCount outgoing',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          if (vpW >= 540)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.border),
                              ),
                              child: Text(
                                'Drag to pan · Pinch/scroll to zoom · Tap any node to focus',
                                style: TextStyle(
                                  color: colors.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
    ZylvaniSemanticColors colors, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? accentOverride,
  }) {
    final activeColor = accentOverride ?? colors.accent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? activeColor.withValues(alpha: 0.16) : colors.bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? activeColor : colors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeColor : colors.textMuted,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildNodeCard({
    required ZylvaniSemanticColors colors,
    required CanonicalEntity node,
    required bool isFocus,
    required bool isUbo,
    required OwnershipStakeDto? stake,
    required EntityIdentifier? primaryIdentifier,
    required Color personBorderColor,
    bool isSearchMatch = false,
    bool isDimmedBySearch = false,
  }) {
    final isPerson = node.entityKind == EntityKind.naturalPerson;
    final isSuppressed = node.privacySuppressed;
    final borderColor = isSearchMatch
        ? colors.success
        : isFocus
            ? colors.accent
            : isPerson
                ? personBorderColor.withValues(alpha: 0.75)
                : colors.border;

    final bgColor = isSearchMatch
        ? colors.success.withValues(alpha: 0.16)
        : isFocus
            ? colors.accent.withValues(alpha: 0.14)
            : colors.surface;

    final radius = isPerson ? 18.0 : 10.0;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: isDimmedBySearch ? 0.34 : 1.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: node.id == null ? null : () => widget.onSelectNode(node.id!),
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: borderColor,
                width: isSearchMatch ? 2.4 : (isFocus ? 2.0 : 1.2),
              ),
              boxShadow: [
                if (isSearchMatch)
                  BoxShadow(
                    color: colors.success.withValues(alpha: 0.32),
                    blurRadius: 12,
                    spreadRadius: 1,
                  )
                else
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1.5),
                    child: Icon(
                      isSuppressed
                          ? Icons.visibility_off_outlined
                          : isPerson
                              ? Icons.person_outline_rounded
                              : Icons.apartment_rounded,
                      size: 14,
                      color: isFocus
                          ? colors.accent
                          : isPerson
                              ? personBorderColor
                              : colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      node.canonicalName,
                      softWrap: true,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.22,
                      ),
                    ),
                  ),
                ],
              ),
              Builder(
                builder: (_) {
                  final isSyntheticPerson = primaryIdentifier != null &&
                      primaryIdentifier.value
                          .toUpperCase()
                          .startsWith('SANDBOXPERSON');
                  final subtitleText = isSyntheticPerson
                      ? '${node.primaryJurisdiction} · Natural Person (Sandbox)'
                      : primaryIdentifier != null
                          ? '${node.primaryJurisdiction} · ${primaryIdentifier.value}'
                          : '${node.primaryJurisdiction} · ${isPerson ? 'Natural Person' : 'Corporate'}';
                  return Text(
                    subtitleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.textMuted,
                      fontSize: 10,
                      fontFamily:
                          (primaryIdentifier != null && !isSyntheticPerson)
                              ? 'monospace'
                              : null,
                    ),
                  );
                },
              ),
              Row(
                children: [
                  if (isFocus) _miniTag(colors, 'FOCUS', colors.accent),
                  if (isUbo) ...[
                    if (isFocus) const SizedBox(width: 4),
                    _miniTag(
                      colors,
                      stake != null
                          ? 'UBO ${_fmtRange(stake.effectiveMinPct, stake.effectiveMaxPct)}'
                          : 'UBO',
                      colors.accent,
                    ),
                  ] else if (stake != null && stake.effectiveMaxPct > 0) ...[
                    if (isFocus) const SizedBox(width: 4),
                    _miniTag(
                      colors,
                      'Eff. ${_fmtRange(stake.effectiveMinPct, stake.effectiveMaxPct)}',
                      colors.textMuted,
                    ),
                  ] else if (isSuppressed) ...[
                    _miniTag(colors, 'REDACTED', colors.textMuted),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _miniTag(ZylvaniSemanticColors colors, String label, Color tint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: tint.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: tint,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _legendItem(
    ZylvaniSemanticColors colors,
    IconData icon,
    String label,
    Color tint,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: tint),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: colors.textMuted,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _zoomBtn(
    ZylvaniSemanticColors colors, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(icon, size: 15, color: colors.text),
        ),
      ),
    );
  }

  static String _fmtRange(double min, double max) {
    String fmt(double v) =>
        v == v.roundToDouble() ? '${v.toInt()}%' : '${v.toStringAsFixed(1)}%';
    if ((max - min).abs() < 0.05) return fmt(max);
    return '${fmt(min)}–${fmt(max)}';
  }
}

class _GraphLayout {
  const _GraphLayout({
    required this.width,
    required this.height,
    required this.rects,
    required this.nodeById,
    required this.layerByNode,
  });

  final double width;
  final double height;
  final Map<UuidValue, Rect> rects;
  final Map<UuidValue, CanonicalEntity> nodeById;
  final Map<UuidValue, int> layerByNode;
}

class _OwnershipEdgePainter extends CustomPainter {
  const _OwnershipEdgePainter({
    required this.edges,
    required this.rects,
    required this.layerByNode,
    required this.edgeColor,
    required this.accentColor,
    required this.cycleColor,
    required this.cycleEdgeKeys,
    required this.labelBgColor,
    required this.labelBorderColor,
    required this.labelTextColor,
    required this.gridDotColor,
  });

  final List<OwnershipEdge> edges;
  final Map<UuidValue, Rect> rects;
  final Map<UuidValue, int> layerByNode;
  final Color edgeColor;
  final Color accentColor;
  final Color cycleColor;
  final Set<String> cycleEdgeKeys;
  final Color labelBgColor;
  final Color labelBorderColor;
  final Color labelTextColor;
  final Color gridDotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = gridDotColor;
    for (double x = 24; x < size.width; x += 28) {
      for (double y = 24; y < size.height; y += 28) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }

    // Group parallel edges sharing the same (source -> target) direction so
    // labels like "40%" and "Director" merge into one clean pill ("40% · Director")
    // and never overlap on the canvas.
    final groupedByDirectedPair = <String, List<OwnershipEdge>>{};
    for (final edge in edges) {
      if (!rects.containsKey(edge.sourceEntityId) ||
          !rects.containsKey(edge.targetEntityId)) {
        continue;
      }
      final key = '${edge.sourceEntityId}->${edge.targetEntityId}';
      groupedByDirectedPair.putIfAbsent(key, () => []).add(edge);
    }

    for (final entry in groupedByDirectedPair.entries) {
      final group = entry.value;
      // Sort so ownership/equity edges come before officerDirector labels.
      group.sort((a, b) {
        final aIsOff = a.relationshipType == RelationshipType.officerDirector ? 1 : 0;
        final bIsOff = b.relationshipType == RelationshipType.officerDirector ? 1 : 0;
        return aIsOff.compareTo(bIsOff);
      });

      final edge = group.first;
      final srcRect = rects[edge.sourceEntityId]!;
      final dstRect = rects[edge.targetEntityId]!;

      final reverseKey = '${edge.targetEntityId}->${edge.sourceEntityId}';
      final hasReverse = groupedByDirectedPair.containsKey(reverseKey);

      final srcLayer = layerByNode[edge.sourceEntityId] ?? 0;
      final dstLayer = layerByNode[edge.targetEntityId] ?? 0;
      final isTrueCycle = group.any(
        (e) => cycleEdgeKeys.contains(GraphSvgExporter.edgeKey(e)),
      );
      final allOfficers = group.every(
        (e) => e.relationshipType == RelationshipType.officerDirector,
      );

      final strokeColor = isTrueCycle
          ? cycleColor
          : allOfficers
              ? accentColor.withValues(alpha: 0.7)
              : edgeColor;

      final paint = Paint()
        ..color = strokeColor
        ..strokeWidth = isTrueCycle ? 1.8 : 1.4
        ..style = PaintingStyle.stroke;

      late Offset start;
      late Offset end;
      late Offset c1;
      late Offset c2;
      late Offset midLabelPos;

      final offsetShift = hasReverse
          ? (edge.sourceEntityId.toString().compareTo(edge.targetEntityId.toString()) < 0
              ? -24.0
              : 24.0)
          : 0.0;

      if (srcLayer < dstLayer) {
        start = Offset(srcRect.center.dx + offsetShift, srcRect.bottom);
        end = Offset(dstRect.center.dx + offsetShift, dstRect.top - 4);
        final dy = (end.dy - start.dy).abs();
        c1 = Offset(start.dx, start.dy + dy * 0.45);
        c2 = Offset(end.dx, end.dy - dy * 0.45);
        midLabelPos = Offset(
          (start.dx + end.dx) / 2 + offsetShift,
          (start.dy + end.dy) / 2,
        );
      } else if (srcLayer == dstLayer) {
        final leftToRight = srcRect.center.dx < dstRect.center.dx;
        start = Offset(
          leftToRight ? srcRect.right : srcRect.left,
          srcRect.center.dy + (leftToRight ? -10 : 10),
        );
        end = Offset(
          leftToRight ? dstRect.left - 4 : dstRect.right + 4,
          dstRect.center.dy + (leftToRight ? -10 : 10),
        );
        final bow = leftToRight ? -26.0 : 26.0;
        c1 = Offset((start.dx + end.dx) / 2, start.dy + bow);
        c2 = Offset((start.dx + end.dx) / 2, end.dy + bow);
        midLabelPos = Offset((start.dx + end.dx) / 2, start.dy + bow * 0.85);
      } else {
        start = Offset(srcRect.right, srcRect.center.dy);
        end = Offset(dstRect.right + 4, dstRect.center.dy);
        final rightBow = math.max(srcRect.right, dstRect.right) + 46 + offsetShift;
        c1 = Offset(rightBow, start.dy);
        c2 = Offset(rightBow, end.dy);
        midLabelPos = Offset(rightBow - 4, (start.dy + end.dy) / 2);
      }

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
      canvas.drawPath(path, paint);

      final tangent = end - c2;
      final angle = math.atan2(tangent.dy, tangent.dx);
      const arrowLen = 7.5;
      final arrowPath = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(
          end.dx - arrowLen * math.cos(angle - 0.45),
          end.dy - arrowLen * math.sin(angle - 0.45),
        )
        ..lineTo(
          end.dx - arrowLen * math.cos(angle + 0.45),
          end.dy - arrowLen * math.sin(angle + 0.45),
        )
        ..close();
      canvas.drawPath(arrowPath, Paint()..color = strokeColor);

      final labels = <String>[];
      for (final e in group) {
        final l = _edgeLabel(e);
        if (l.isNotEmpty && !labels.contains(l)) labels.add(l);
      }
      final label = labels.join(' · ');
      if (label.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: isTrueCycle ? cycleColor : labelTextColor,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final pillRect = Rect.fromCenter(
          center: midLabelPos,
          width: tp.width + 10,
          height: tp.height + 5,
        );
        final rrect = RRect.fromRectAndRadius(
          pillRect,
          const Radius.circular(6),
        );
        canvas.drawRRect(rrect, Paint()..color = labelBgColor);
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = isTrueCycle ? cycleColor : labelBorderColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        tp.paint(
          canvas,
          Offset(
            pillRect.left + 5,
            pillRect.top + 2.5,
          ),
        );
      }
    }
  }

  static String _edgeLabel(OwnershipEdge edge) {
    if (edge.relationshipType == RelationshipType.officerDirector) {
      final basis = (edge.controlBasis ?? '').toLowerCase();
      final isDir = basis.contains('director');
      final isOff = basis.contains('officer') ||
          basis.contains('svp') ||
          basis.contains('vp') ||
          basis.contains('ceo') ||
          basis.contains('cfo') ||
          basis.contains('coo') ||
          basis.contains('counsel') ||
          basis.contains('chief') ||
          basis.contains('president') ||
          basis.contains('secretary') ||
          basis.contains('treasurer');
      if (isDir && isOff) return 'Director / Officer';
      if (isOff && !isDir) return 'Officer';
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
      final minStr =
          min == min.roundToDouble() ? '${min.toInt()}%' : '${min.toStringAsFixed(1)}%';
      final maxStr =
          max == max.roundToDouble() ? '${max.toInt()}%' : '${max.toStringAsFixed(1)}%';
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

  @override
  bool shouldRepaint(covariant _OwnershipEdgePainter oldDelegate) =>
      oldDelegate.edges != edges ||
      oldDelegate.rects != rects ||
      oldDelegate.edgeColor != edgeColor;
}

