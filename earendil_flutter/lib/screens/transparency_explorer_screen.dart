import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

import 'package:flutter/services.dart';

import '../services/browser_url_sync.dart';
import '../services/transparency_risk_analyzer.dart';
import '../services/graph_svg_exporter.dart';
import '../widgets/dossier_export_dialog.dart';
import '../widgets/interactive_ownership_graph.dart';
import '../widgets/transparency_tools_panel.dart';

class TransparencyExplorerScreen extends StatefulWidget {
  const TransparencyExplorerScreen({
    super.key,
    required this.client,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.disableAutoLoad = false,
  });

  final Client client;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final bool disableAutoLoad;

  @override
  State<TransparencyExplorerScreen> createState() =>
      _TransparencyExplorerScreenState();
}

class _TransparencyExplorerScreenState
    extends State<TransparencyExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCountry = 'ALL';
  String _entityFilter = 'ALL'; // ALL | CORPORATE | PERSON
  bool _visualGraphMode = true; // Visual Graph (default) | Structured List
  String _asOfPreset = 'today'; // 2022 | 2023 | 2024 | today

  bool _isBootstrapping = false;
  bool _isSearching = false;
  bool _isLoadingDetail = false;
  bool _isExporting = false;
  bool _isExportingBods = false;
  bool _isExpandingTree = false;
  bool _markdownCopied = false;
  String? _treeExpansionBanner;
  bool _isTogglingWatch = false;
  final GlobalKey _toolsPanelKey = GlobalKey();
  UuidValue? _traceFromEntityId;
  int _traceRequestSeq = 0;
  bool _linkCopied = false;
  String? _errorMessage;

  List<EntitySearchResultDto> _results = const [];
  List<ConnectorStatusDto> _connectors = const [];
  List<WatchlistItemDto> _watchlist = const [];
  TransparencyStatsDto? _stats;
  EntityDossierDto? _dossier;
  OwnershipGraphDto? _graph;
  OwnershipDiffDto? _ownershipDiff;
  SanctionsScreeningResultDto? _sanctionsResult;
  bool _isScreeningSanctions = false;
  bool _showAllAssertions = false;
  String? _sanctionsError;
  UuidValue? _selectedEntityId;
  final List<({UuidValue id, String name, EntityKind kind})> _trail = [];

  static const _asOfPresets = [
    ('2022', '2022'),
    ('2023', '2023'),
    ('2024', '2024'),
    ('today', 'Today'),
  ];

  DateTime? _asOfDateForPreset(String preset) => switch (preset) {
        '2022' => DateTime.utc(2022, 6, 1),
        '2023' => DateTime.utc(2023, 6, 1),
        '2024' => DateTime.utc(2024, 9, 1),
        _ => null,
      };

  static const _countries = ['ALL', 'NZ', 'AU', 'GB', 'US', 'DE'];
  static const _liveExampleQueries = [
    'Fonterra',
    'Air New Zealand',
    'Unilever',
  ];
  static const _secExampleQueries = [
    ('Apple (AAPL)', 'AAPL'),
    ('Microsoft (MSFT)', 'MSFT'),
  ];
  static const _sandboxExampleQueries = [
    'Southern Cross',
    'Claire Bennett',
  ];

  @override
  void initState() {
    super.initState();
    if (!widget.disableAutoLoad) {
      _bootstrap();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _isBootstrapping = true;
      _errorMessage = null;
    });
    try {
      final urlParams = readInitialUrlParams();
      if (urlParams.asOf != null &&
          const {'2022', '2023', '2024', 'today'}.contains(urlParams.asOf)) {
        _asOfPreset = urlParams.asOf!;
      }

      final showcaseFuture = widget.client.transparency.ensureShowcaseSeeded();
      final connectorsFuture = widget.client.transparency
          .listConnectorStatuses();
      final statsFuture = widget.client.transparency.getStats();
      final watchlistFuture = widget.client.transparency.listWatchlist();

      final showcase = await showcaseFuture;
      final connectors = await connectorsFuture;
      final stats = await statsFuture;
      final watchlist = await watchlistFuture;

      if (!mounted) return;
      setState(() {
        _results = showcase;
        _connectors = connectors;
        _watchlist = watchlist;
        _stats = stats;
        _isBootstrapping = false;
      });

      UuidValue? initialEntityId;
      if (urlParams.entityId != null && urlParams.entityId!.trim().isNotEmpty) {
        try {
          initialEntityId = UuidValue.fromString(urlParams.entityId!.trim());
        } catch (_) {
          initialEntityId = null;
        }
      }

      if (initialEntityId != null) {
        await _selectEntity(initialEntityId, hydrateLive: false);
      } else if (showcase.isNotEmpty) {
        final featured = showcase.firstWhere(
          (r) => r.entity.canonicalName.contains('Southern Cross Operating'),
          orElse: () => showcase.firstWhere(
            (r) => r.childCount > 0 || r.parentCount > 0,
            orElse: () => showcase.first,
          ),
        );
        final id = featured.entity.id;
        if (id != null) {
          await _selectEntity(id, hydrateLive: false);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBootstrapping = false;
        _errorMessage = 'Could not reach Earendil API: $e';
      });
    }
  }

  Future<void> _runSearch([String? overrideQuery, String? forceEntityFilter]) async {
    if (overrideQuery != null) {
      _searchController.text = overrideQuery;
    }
    if (forceEntityFilter != null) {
      _entityFilter = forceEntityFilter;
    }
    final query = _searchController.text.trim();
    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });
    try {
      final kind = switch (_entityFilter) {
        'CORPORATE' => EntityKind.corporate,
        'PERSON' => EntityKind.naturalPerson,
        _ => null,
      };
      final country = _selectedCountry == 'ALL' ? null : _selectedCountry;

      final hits = await widget.client.transparency.searchEntities(
        query: query,
        country: country,
        kind: kind,
        includeLiveGleif: true,
        limit: 20,
      );
      final stats = await widget.client.transparency.getStats();

      if (!mounted) return;
      setState(() {
        _results = hits;
        _stats = stats;
        _isSearching = false;
      });

      if (hits.isNotEmpty) {
        final preferred = hits.firstWhere(
          (h) => h.entity.canonicalName.contains('Southern Cross Operating'),
          orElse: () => hits.first,
        );
        if (preferred.entity.id != null) {
          await _selectEntity(preferred.entity.id!, hydrateLive: !preferred.isSandbox);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _errorMessage = 'Lookup failed: $e';
      });
    }
  }

  Future<void> _selectEntity(
    UuidValue entityId, {
    bool hydrateLive = true,
    int? truncateTrailToIndex,
  }) async {
    final asOfDate = _asOfDateForPreset(_asOfPreset);
    syncBrowserUrl(entityId: entityId, asOfPreset: _asOfPreset);
    setState(() {
      _selectedEntityId = entityId;
      _showAllAssertions = false;
      _isLoadingDetail = true;
      _errorMessage = null;
      _linkCopied = false;
      _markdownCopied = false;
      _treeExpansionBanner = null;
    });
    try {
      final dossierFuture = widget.client.transparency.getEntityDossier(
        entityId: entityId,
        hydrateLive: hydrateLive,
      );
      final graphFuture = widget.client.transparency.getOwnershipGraph(
        entityId: entityId,
        asOf: asOfDate,
        hydrateLive: false,
      );
      final diffFuture = asOfDate != null
          ? widget.client.transparency.getOwnershipDiff(
              entityId: entityId,
              fromDate: asOfDate,
              toDate: DateTime.now().toUtc(),
            )
          : Future<OwnershipDiffDto?>.value(null);
      final statsFuture = widget.client.transparency.getStats();

      final dossier = await dossierFuture;
      final graph = await graphFuture;
      final diff = await diffFuture;
      final stats = await statsFuture;

      if (!mounted) return;
      setState(() {
        _dossier = dossier;
        _graph = graph;
        _ownershipDiff =
            (dossier?.entity.entityKind == EntityKind.naturalPerson)
                ? null
                : diff;
        _stats = stats;
        _isLoadingDetail = false;
        if (dossier != null && dossier.entity.id != null) {
          if (truncateTrailToIndex != null &&
              truncateTrailToIndex >= 0 &&
              truncateTrailToIndex < _trail.length) {
            _trail.removeRange(truncateTrailToIndex + 1, _trail.length);
          } else if (_trail.isEmpty || _trail.last.id != dossier.entity.id) {
            _trail.add((
              id: dossier.entity.id!,
              name: dossier.entity.canonicalName,
              kind: dossier.entity.entityKind,
            ));
            if (_trail.length > 8) {
              _trail.removeAt(0);
            }
          }
        }
      });
      if (dossier?.entity.id != null) {
        _screenEntitySanctions(dossier!.entity.id!);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _errorMessage = 'Could not load entity graph: $e';
      });
    }
  }

  Future<void> _selectAsOfPreset(String preset) async {
    if (_asOfPreset == preset) return;
    setState(() => _asOfPreset = preset);
    final entityId = _selectedEntityId;
    if (entityId != null) {
      await _selectEntity(entityId, hydrateLive: false);
    }
  }

  bool _isWatched(UuidValue? entityId) {
    if (entityId == null) return false;
    return _watchlist.any((w) => w.entityId == entityId);
  }

  Future<void> _toggleWatchlist(UuidValue entityId) async {
    if (_isTogglingWatch) return;
    setState(() => _isTogglingWatch = true);
    try {
      await widget.client.transparency.toggleWatchlist(entityId: entityId);
      final updated = await widget.client.transparency.listWatchlist();
      if (!mounted) return;
      setState(() {
        _watchlist = updated;
        _isTogglingWatch = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTogglingWatch = false;
        _errorMessage = 'Could not update watchlist: $e';
      });
    }
  }

  Future<void> _updateWatchlistNote(UuidValue entityId, String? note) async {
    try {
      await widget.client.transparency.updateWatchlistNote(
        entityId: entityId,
        note: note,
      );
      final updated = await widget.client.transparency.listWatchlist();
      if (!mounted) return;
      setState(() => _watchlist = updated);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not save watchlist note: $e');
    }
  }

  Future<void> _screenEntitySanctions(UuidValue entityId) async {
    setState(() {
      _isScreeningSanctions = true;
      _sanctionsError = null;
      if (_sanctionsResult?.queryLabel != _dossier?.entity.canonicalName) {
        _sanctionsResult = null;
      }
    });
    try {
      final result = await widget.client.transparency.screenEntitySanctions(
        entityId: entityId,
      );
      if (!mounted || _selectedEntityId != entityId) return;
      setState(() {
        _sanctionsResult = result;
        _isScreeningSanctions = false;
      });
    } catch (e) {
      if (!mounted || _selectedEntityId != entityId) return;
      setState(() {
        _isScreeningSanctions = false;
        _sanctionsError = 'Sanctions screening unavailable: $e';
      });
    }
  }

  Future<void> _exportCurrentBods() async {
    final entityId = _selectedEntityId;
    final entityName = _dossier?.entity.canonicalName ?? 'entity';
    if (entityId == null || _isExportingBods) return;
    setState(() => _isExportingBods = true);
    try {
      final jsonStr = await widget.client.transparency.exportBodsV04Json(
        entityId: entityId,
        asOf: _asOfDateForPreset(_asOfPreset),
      );
      if (!mounted) return;
      setState(() => _isExportingBods = false);
      if (jsonStr == null) return;
      try {
        await Clipboard.setData(ClipboardData(text: jsonStr));
      } catch (_) {}
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OpenOwnership BODS v0.4 JSON copied to clipboard.'),
          duration: Duration(seconds: 2),
        ),
      );
      await showDialog<void>(
        context: context,
        builder: (_) => DossierExportDialog(
          entityName: entityName,
          jsonContent: jsonStr,
          title: 'OpenOwnership BODS v0.4 Export',
          filenameSuffix: 'bods-v0.4.json',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isExportingBods = false;
        _errorMessage = 'BODS v0.4 export failed: $e';
      });
    }
  }

  Future<void> _copyDossierMarkdown() async {
    final dossier = _dossier;
    if (dossier == null) return;
    final md = GraphSvgExporter.buildDossierMarkdown(
      dossier: dossier,
      graph: _graph,
    );
    var copied = false;
    try {
      await Clipboard.setData(ClipboardData(text: md));
      copied = true;
    } catch (_) {
      copied = false;
    }
    if (!mounted) return;
    if (copied) {
      setState(() => _markdownCopied = true);
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _markdownCopied = false);
      });
    } else {
      await showDialog<void>(
        context: context,
        builder: (_) => DossierExportDialog(
          entityName: '${dossier.entity.canonicalName} (Markdown)',
          jsonContent: md,
        ),
      );
    }
  }

  Future<void> _expandLiveCorporateTree() async {
    final focusId = _graph?.focusEntity.id ?? _dossier?.entity.id;
    if (focusId == null || _isExpandingTree) return;
    setState(() {
      _isExpandingTree = true;
      _errorMessage = null;
      _treeExpansionBanner = null;
    });
    try {
      final summary = await widget.client.transparency.expandCorporateTree(
        entityId: focusId,
        maxDepth: 2,
      );
      final asOf = _asOfDateForPreset(_asOfPreset);
      final results = await Future.wait([
        widget.client.transparency.getEntityDossier(
          entityId: focusId,
          hydrateLive: false,
        ),
        widget.client.transparency.getOwnershipGraph(
          entityId: focusId,
          asOf: asOf,
          hydrateLive: false,
        ),
        widget.client.transparency.getStats(),
      ]);
      if (!mounted) return;
      final sources = summary.sourcesUsed.isEmpty
          ? ''
          : ' [${summary.sourcesUsed.join(', ')}]';
      setState(() {
        _dossier = results[0] as EntityDossierDto?;
        _graph = results[1] as OwnershipGraphDto?;
        _stats = results[2] as TransparencyStatsDto?;
        _treeExpansionBanner = '${summary.note}$sources';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Live tree expansion failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isExpandingTree = false);
      }
    }
  }

  List<String> _verifiedOfficialRegistries(EntityDossierDto dossier) {
    final labels = <String>[];
    final seen = <String>{};
    for (final a in dossier.assertions) {
      if (_isSandboxAssertion(a)) continue;
      final key = a.sourceRegistry.toLowerCase();
      if (!seen.add(key)) continue;
      if (key.contains('sec_edgar')) {
        labels.add('LIVE · SEC EDGAR');
      } else if (key.contains('gleif')) {
        labels.add('LIVE · GLEIF CC0-1.0');
      } else if (key.contains('asic')) {
        labels.add('LIVE · AU ASIC CC-BY-4.0');
      } else {
        labels.add('LIVE · ${a.sourceRegistry.toUpperCase()}');
      }
    }
    return labels;
  }

  bool _canExpandLiveTree(OwnershipGraphDto? graph, EntityDossierDto? dossier) {
    final focusId = graph?.focusEntity.id ?? dossier?.entity.id;
    if (focusId == null) return false;
    final allIds = <EntityIdentifier>[
      ...?dossier?.identifiers,
      if (graph != null)
        ...graph.identifiers.where((i) => i.entityId == focusId),
    ];
    return allIds.any(
      (i) =>
          i.scheme == IdentifierScheme.gleifLei ||
          i.scheme == IdentifierScheme.usCik,
    );
  }

  void _traceConnectionFromEntity(UuidValue entityId) {
    setState(() {
      _traceFromEntityId = entityId;
      _traceRequestSeq++;
    });
    final ctx = _toolsPanelKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _copyCurrentDeepLink() async {
    final entityId = _dossier?.entity.id;
    if (entityId == null) return;
    final url = buildShareableUrl(
      entityId: entityId,
      asOfPreset: _asOfPreset,
    );
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    setState(() => _linkCopied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _linkCopied = false);
    });
  }

  Future<void> _openFullscreenGraph(
    ZylvaniSemanticColors colors,
    OwnershipGraphDto graph,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final size = MediaQuery.sizeOf(dialogContext);
        final dialogWidth = (size.width * 0.94).clamp(320.0, 1440.0);
        final dialogHeight = (size.height * 0.88).clamp(420.0, 960.0);
        return Dialog(
          backgroundColor: colors.surface,
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colors.border),
          ),
          child: SizedBox(
            width: dialogWidth,
            height: dialogHeight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.hub_outlined,
                        color: colors.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${graph.focusEntity.canonicalName} · ${_asOfPreset == 'today' ? 'Today' : 'As of $_asOfPreset'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close fullscreen graph',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: Icon(Icons.close_rounded, color: colors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: InteractiveOwnershipGraph(
                      graph: graph,
                      height: dialogHeight - 96,
                      onSelectNode: (id) {
                        Navigator.of(dialogContext).pop();
                        _selectEntity(id, hydrateLive: !graph.isSandboxData);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportCurrentDossier() async {
    final entityId = _dossier?.entity.id;
    if (entityId == null || _isExporting) return;
    setState(() => _isExporting = true);
    try {
      final json = await widget.client.transparency.exportDossierJson(
        entityId: entityId,
      );
      if (!mounted) return;
      setState(() => _isExporting = false);
      if (json == null) return;
      await showDialog<void>(
        context: context,
        builder: (_) => DossierExportDialog(
          entityName: _dossier!.entity.canonicalName,
          jsonContent: json,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isExporting = false;
        _errorMessage = 'Could not export JSON dossier: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ZylvaniTheme.of(context).colors;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(colors),
                  const SizedBox(height: 16),
                  _buildSearchSection(colors),
                  if (_trail.length >= 2) ...[
                    const SizedBox(height: 10),
                    _buildInvestigationTrail(colors),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _buildBanner(colors, _errorMessage!, isError: true),
                  ],
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 920;
                      final dossierCard = _buildDossierPanel(colors);
                      final graphCard = _buildGraphPanel(colors, isWide: isWide);
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: dossierCard),
                            const SizedBox(width: 16),
                            Expanded(flex: 7, child: graphCard),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          graphCard,
                          const SizedBox(height: 16),
                          dossierCard,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  TransparencyToolsPanel(
                    key: _toolsPanelKey,
                    client: widget.client,
                    watchlist: _watchlist,
                    asOf: _asOfDateForPreset(_asOfPreset),
                    knownEntities: _results,
                    traceFromEntityId: _traceFromEntityId,
                    traceRequestSeq: _traceRequestSeq,
                    onSelectEntity: (id) => _selectEntity(id, hydrateLive: false),
                    onToggleWatch: _toggleWatchlist,
                    onUpdateWatchlistNote: _updateWatchlistNote,
                    onAsicIngested: () async {
                      final stats = await widget.client.transparency.getStats();
                      if (mounted) setState(() => _stats = stats);
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildConnectorsFooter(colors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ZylvaniSemanticColors colors) {
    final stats = _stats;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(
                  Icons.hub_outlined,
                  color: colors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Earendil',
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Global Company & People Transparency Graph — by Zylvani',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: widget.isDarkMode
                    ? 'Switch to light theme'
                    : 'Switch to dark theme',
                onPressed: widget.onToggleTheme,
                icon: Icon(
                  widget.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  color: colors.text,
                ),
              ),
            ],
          ),
          if (stats != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _pill(
                  colors,
                  '${stats.canonicalEntities} entities (${stats.corporateEntities} corps · ${stats.naturalPersons} people)',
                  accent: true,
                ),
                _pill(colors, '${stats.identifiers} verified IDs'),
                _pill(colors, '${stats.ownershipEdges} ownership & officer edges'),
                _pill(colors, '${stats.sourceAssertions} SHA-256 assertions'),
                _pill(
                  colors,
                  '${stats.activeConnectors}/${stats.totalConnectors} connectors ready',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchSection(ZylvaniSemanticColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _runSearch(),
                  style: TextStyle(color: colors.text, fontSize: 14),
                  decoration: InputDecoration(
                    hintText:
                        'Search company, person, LEI, NZBN, ABN, ACN, or UK CRN…',
                    hintStyle: TextStyle(color: colors.textMuted, fontSize: 13),
                    prefixIcon: Icon(
                      Icons.search,
                      color: colors.textMuted,
                      size: 18,
                    ),
                    filled: true,
                    fillColor: colors.bg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colors.accent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _isSearching ? null : () => _runSearch(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: colors.bg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  icon: _isSearching
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.bg,
                          ),
                        )
                      : const Icon(Icons.travel_explore, size: 16),
                  label: const Text('Search'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _filterChip(
                colors,
                'All Entities',
                _entityFilter == 'ALL',
                () {
                  setState(() => _entityFilter = 'ALL');
                  _runSearch();
                },
              ),
              _filterChip(
                colors,
                'Companies',
                _entityFilter == 'CORPORATE',
                () {
                  setState(() => _entityFilter = 'CORPORATE');
                  _runSearch();
                },
              ),
              _filterChip(
                colors,
                'People',
                _entityFilter == 'PERSON',
                () {
                  setState(() => _entityFilter = 'PERSON');
                  _runSearch();
                },
              ),
              const SizedBox(width: 6),
              for (final c in _countries)
                _filterChip(
                  colors,
                  c == 'ALL' ? 'Global' : c,
                  _selectedCountry == c,
                  () {
                    setState(() => _selectedCountry = c);
                    _runSearch();
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Live GLEIF:',
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              for (final q in _liveExampleQueries)
                _quickChip(
                  colors,
                  label: q,
                  isSandbox: false,
                  onTap: () => _runSearch(q, 'ALL'),
                ),
              const SizedBox(width: 6),
              Text(
                'Live SEC:',
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              for (final sec in _secExampleQueries)
                _quickChip(
                  colors,
                  label: sec.$1,
                  isSandbox: false,
                  onTap: () => _runSearch(sec.$2, 'US'),
                ),
              const SizedBox(width: 6),
              Text(
                'Sandbox NZ/AU/UK:',
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              for (final q in _sandboxExampleQueries)
                _quickChip(
                  colors,
                  label: q,
                  isSandbox: true,
                  onTap: () => _runSearch(q, 'ALL'),
                ),
            ],
          ),
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Matched Entities (${_results.length})',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _results.take(10).map((item) {
                final id = item.entity.id;
                final isSelected = id != null && id == _selectedEntityId;
                final primaryId = item.identifiers.isNotEmpty
                    ? item.identifiers.first
                    : null;
                final isPerson =
                    item.entity.entityKind == EntityKind.naturalPerson;
                return InkWell(
                  onTap: id == null
                      ? null
                      : () => _selectEntity(
                            id,
                            hydrateLive: !item.isSandbox,
                          ),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 340),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.accent.withValues(alpha: 0.14)
                          : colors.bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? colors.accent : colors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isPerson
                                  ? Icons.person_outline_rounded
                                  : Icons.apartment_rounded,
                              size: 14,
                              color: isSelected
                                  ? colors.accent
                                  : colors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.entity.canonicalName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _provenancePill(
                              colors,
                              isSandbox: item.isSandbox,
                              sourceRegistry: item.sourceRegistry,
                              licenseId: item.licenseId,
                            ),
                            Text(
                              [
                                item.entity.primaryJurisdiction,
                                if (primaryId != null &&
                                    primaryId.value
                                        .toUpperCase()
                                        .startsWith('SANDBOXPERSON'))
                                  'Natural Person (Sandbox)'
                                else if (primaryId != null)
                                  '${_schemeLabel(primaryId.scheme)}: ${primaryId.value}',
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDossierPanel(ZylvaniSemanticColors colors) {
    final dossier = _dossier;
    final graph = _graph;
    final isPerson = dossier?.entity.entityKind == EntityKind.naturalPerson;
    final isSandboxDossier = dossier?.assertions.any(_isSandboxAssertion) ?? false;
    final primaryAssertion =
        (dossier != null && dossier.assertions.isNotEmpty)
            ? dossier.assertions.first
            : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPerson
                        ? Icons.person_search_outlined
                        : Icons.badge_outlined,
                    color: colors.accent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isPerson
                        ? 'Person Dossier & Transparency'
                        : 'Entity Dossier & Provenance',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_isLoadingDetail)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.accent,
                        ),
                      ),
                    ),
                ],
              ),
              if (dossier != null && dossier.entity.id != null)
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: _isTogglingWatch
                          ? null
                          : () => _toggleWatchlist(dossier.entity.id!),
                      style: TextButton.styleFrom(
                        foregroundColor: _isWatched(dossier.entity.id)
                            ? colors.success
                            : colors.textMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                      ),
                      icon: Icon(
                        _isWatched(dossier.entity.id)
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_add_outlined,
                        size: 15,
                      ),
                      label: Text(
                        _isWatched(dossier.entity.id) ? 'Watching' : 'Watch',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _copyCurrentDeepLink,
                      style: TextButton.styleFrom(
                        foregroundColor:
                            _linkCopied ? colors.success : colors.textMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                      ),
                      icon: Icon(
                        _linkCopied ? Icons.check_rounded : Icons.link_rounded,
                        size: 15,
                      ),
                      label: Text(
                        _linkCopied ? 'Copied' : 'Copy Link',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isExporting ? null : _exportCurrentDossier,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.accent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                      ),
                      icon: _isExporting
                          ? SizedBox(
                              width: 13,
                              height: 13,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.accent,
                              ),
                            )
                          : const Icon(Icons.download_outlined, size: 15),
                      label: const Text(
                        'Export JSON',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isExportingBods ? null : _exportCurrentBods,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.accent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                      ),
                      icon: _isExportingBods
                          ? SizedBox(
                              width: 13,
                              height: 13,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.accent,
                              ),
                            )
                          : const Icon(Icons.schema_outlined, size: 15),
                      label: const Text(
                        'Export BODS v0.4',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _copyDossierMarkdown,
                      style: TextButton.styleFrom(
                        foregroundColor:
                            _markdownCopied ? colors.success : colors.text,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                      ),
                      icon: Icon(
                        _markdownCopied
                            ? Icons.check_rounded
                            : Icons.description_outlined,
                        size: 15,
                      ),
                      label: Text(
                        _markdownCopied ? 'Copied MD' : 'Copy Markdown',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (dossier.entity.id != null)
                      TextButton.icon(
                        onPressed: () =>
                            _traceConnectionFromEntity(dossier.entity.id!),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.text,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                        ),
                        icon: const Icon(Icons.route_rounded, size: 15),
                        label: const Text(
                          'Trace Connection',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (dossier == null)
            Text(
              _isBootstrapping
                  ? 'Hydrating live GLEIF & cross-border sandbox records…'
                  : 'Select an entity or person above to inspect verified multi-jurisdiction identifiers and source assertions.',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            )
          else ...[
            Text(
              dossier.entity.canonicalName,
              style: TextStyle(
                color: colors.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Builder(
              builder: (_) {
                final verifiedRegs = _verifiedOfficialRegistries(dossier);
                final isMultiRegistry = verifiedRegs.length >= 2;
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (isMultiRegistry)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.success.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: colors.success.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 13,
                              color: colors.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Multi-Registry Verified (${verifiedRegs.length} registries)',
                              style: TextStyle(
                                color: colors.success,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isMultiRegistry)
                      for (final regLabel in verifiedRegs)
                        _pill(colors, regLabel, accent: true)
                    else
                      _provenancePill(
                        colors,
                        isSandbox: isSandboxDossier,
                        sourceRegistry: primaryAssertion?.sourceRegistry,
                        licenseId: primaryAssertion?.licenseId,
                      ),
                _pill(
                  colors,
                  isPerson ? 'Natural Person' : 'Corporate Entity',
                  accent: true,
                ),
                _pill(
                  colors,
                  'Jurisdiction: ${dossier.entity.primaryJurisdiction}',
                ),
                _pill(
                  colors,
                  'Status: ${dossier.entity.status.toUpperCase()}',
                ),
                if (dossier.entity.legalForm != null &&
                    dossier.entity.legalForm!.isNotEmpty)
                  _pill(colors, dossier.entity.legalForm!),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            _buildSanctionsBanner(colors, dossier.entity.id!),
            if (graph != null) ...[
              const SizedBox(height: 10),
              _buildStructureSignalsCard(colors, dossier, graph),
            ],
            if (isPerson) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 15,
                      color: colors.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Privacy guardrail active: natural-person lookups are logged to AccessAuditLog and statutory suppressions are automatically redacted as [Suppressed].',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (isPerson && graph != null && graph.personCompanies.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionLabel(
                colors,
                'Companies Directed & Owned (${graph.personCompanies.length})',
              ),
              const SizedBox(height: 8),
              for (final link in graph.personCompanies)
                _graphNodeTile(
                  colors,
                  title: link.companyName,
                  subtitle: _formatPersonLinkSubtitle(link),
                  badges: [
                    if (link.effectiveMaxPct > 0)
                      _fmtRange(link.effectiveMinPct, link.effectiveMaxPct),
                    if (link.isUbo) 'UBO ≥25%',
                    if (link.roleLabel != null && link.roleLabel!.isNotEmpty)
                      link.roleLabel!
                    else if (link.isDirectorOrOfficer)
                      'Officer / Director',
                  ],
                  onTap: () => _selectEntity(link.companyId, hydrateLive: false),
                ),
            ],
            if (isPerson &&
                graph != null &&
                graph.sharedConnections.isNotEmpty) ...[
              ..._buildSplitSharedConnections(colors, graph.sharedConnections),
            ],
            const SizedBox(height: 16),
            _sectionLabel(
              colors,
              'Verified Registry Identifiers (${dossier.identifiers.length})',
            ),
            const SizedBox(height: 8),
            for (final id in dossier.identifiers)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    _pill(colors, '${id.country} · ${_schemeLabel(id.scheme)}'),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SelectableText(
                        id.value,
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 12.5,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _sectionLabel(
                    colors,
                    'Immutable Source Assertions (${dossier.assertions.length})',
                  ),
                ),
                if (dossier.assertions.length > 3)
                  InkWell(
                    onTap: () => setState(
                      () => _showAllAssertions = !_showAllAssertions,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        _showAllAssertions
                            ? 'Show fewer'
                            : 'Show all (${dossier.assertions.length})',
                        style: TextStyle(
                          color: colors.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final a in (_showAllAssertions
                ? dossier.assertions
                : dossier.assertions.take(3)))
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _provenancePill(
                          colors,
                          isSandbox: _isSandboxAssertion(a),
                          sourceRegistry: a.sourceRegistry,
                          licenseId: a.licenseId,
                        ),
                        const Spacer(),
                        Text(
                          a.observedAt.toIso8601String().split('T').first,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SHA-256: ${a.payloadSha256.substring(0, a.payloadSha256.length > 20 ? 20 : a.payloadSha256.length)}…',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 10.5,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildGraphPanel(
    ZylvaniSemanticColors colors, {
    required bool isWide,
  }) {
    final graph = _graph;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cycleTint = isDark
        ? const Color(0xFFF59E0B)
        : const Color(0xFFB45309);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.account_tree_outlined, color: colors.accent, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Ownership & People Graph',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_canExpandLiveTree(graph, _dossier))
                    InkWell(
                      onTap: _isExpandingTree ? null : _expandLiveCorporateTree,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: colors.accent.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isExpandingTree)
                              SizedBox(
                                width: 13,
                                height: 13,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.accent,
                                ),
                              )
                            else
                              Icon(
                                Icons.account_tree_rounded,
                                size: 14,
                                color: colors.accent,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              _isExpandingTree
                                  ? 'Expanding…'
                                  : 'Expand Live Tree',
                              style: TextStyle(
                                color: colors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: colors.bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _modeButton(
                          colors,
                          label: 'Visual Graph',
                          icon: Icons.hub_outlined,
                          selected: _visualGraphMode,
                          onTap: () => setState(() => _visualGraphMode = true),
                        ),
                        _modeButton(
                          colors,
                          label: 'Structured List',
                          icon: Icons.format_list_bulleted_rounded,
                          selected: !_visualGraphMode,
                          onTap: () => setState(() => _visualGraphMode = false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (graph != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Builder(
                  builder: (_) {
                    final liveRegs = graph.provenanceRegistries
                        .where((r) => !r.toLowerCase().contains('mock'))
                        .toSet();
                    if (!graph.isSandboxData && liveRegs.length >= 2) {
                      return _provenancePill(
                        colors,
                        isSandbox: false,
                        overrideText:
                            'MULTI-REGISTRY · ${liveRegs.length} LIVE SOURCES',
                      );
                    }
                    final primaryReg = graph.provenanceRegistries.isNotEmpty
                        ? graph.provenanceRegistries.first
                        : null;
                    final matchedLicense = graph.isSandboxData
                        ? 'SANDBOX-MOCK'
                        : switch (primaryReg) {
                            'us_sec_edgar' => 'US-PUBLIC-DOMAIN',
                            'us_ofac_sdn' => 'US-PUBLIC-DOMAIN',
                            'au_asic' => 'CC-BY-4.0',
                            'gleif' => 'CC0-1.0',
                            _ => 'CC0-1.0',
                          };
                    return _provenancePill(
                      colors,
                      isSandbox: graph.isSandboxData,
                      sourceRegistry: primaryReg,
                      licenseId: matchedLicense,
                    );
                  },
                ),
                _pill(colors, '${graph.nodes.length} nodes'),
                _pill(colors, '${graph.edges.length} edges'),
                if (graph.ubos.isNotEmpty)
                  _pill(
                    colors,
                    '${graph.ubos.length} UBO${graph.ubos.length == 1 ? '' : 's'} ≥25%',
                    accent: true,
                  ),
              ],
            ),
            if (graph.detectedCyclesCount > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cycleTint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: cycleTint.withValues(alpha: 0.55)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.sync_problem_rounded,
                      size: 16,
                      color: cycleTint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Circular cross-shareholding detected (${graph.detectedCyclesCount} cycle path${graph.detectedCyclesCount == 1 ? '' : 's'}). Effective UBO percentages terminated safely.',
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          if (_treeExpansionBanner != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: colors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colors.success.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: colors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _treeExpansionBanner!,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          _buildAsOfTimelineBar(colors),
          if (_asOfPreset != 'today' && _ownershipDiff != null) ...[
            const SizedBox(height: 10),
            _buildOwnershipDiffCard(colors, _ownershipDiff!),
          ],
          const SizedBox(height: 12),
          if (graph == null)
            Text(
              _isBootstrapping
                  ? 'Building live ownership graph…'
                  : 'Select an entity to explore its multi-hop corporate parents, subsidiaries, UBOs, and directors.',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            )
          else if (_visualGraphMode) ...[
            InteractiveOwnershipGraph(
              graph: graph,
              height: isWide ? 470 : 370,
              onSelectNode: (id) =>
                  _selectEntity(id, hydrateLive: !graph.isSandboxData),
              onExpandFullscreen: () => _openFullscreenGraph(colors, graph),
            ),
            const SizedBox(height: 12),
            _buildCompactSummaryStrip(colors, graph),
          ] else
            _buildHierarchyView(colors, graph),
        ],
      ),
    );
  }

  Widget _buildCompactSummaryStrip(
    ZylvaniSemanticColors colors,
    OwnershipGraphDto graph,
  ) {
    if (graph.focusEntity.entityKind == EntityKind.naturalPerson) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final link in graph.personCompanies)
            InkWell(
              onTap: () => _selectEntity(link.companyId, hydrateLive: false),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  '${link.companyName} · ${link.effectiveMaxPct > 0 ? _fmtRange(link.effectiveMinPct, link.effectiveMaxPct) : (link.roleLabel ?? (link.isDirectorOrOfficer ? 'Officer / Director' : 'Shareholder'))}${link.isUbo ? ' (UBO)' : ''}',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    if (graph.ubos.isEmpty && graph.officers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (graph.ubos.isNotEmpty) ...[
          _sectionLabel(colors, 'Computed UBOs (≥25% Effective Ownership)'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final u in graph.ubos)
                InkWell(
                  onTap: () => _selectEntity(u.ownerId, hydrateLive: false),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '${u.ownerName} · ${_fmtRange(u.effectiveMinPct, u.effectiveMaxPct)} (${u.pathCount} path${u.pathCount == 1 ? '' : 's'})',
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (graph.officers.isNotEmpty) ...[
          const SizedBox(height: 10),
          _sectionLabel(colors, 'Directors & Officers (${graph.officers.length})'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final o in graph.officers)
                InkWell(
                  onTap: () => _selectEntity(o.officerId, hydrateLive: false),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      '${o.officerName} · ${o.roleBasis ?? 'Director'}',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildHierarchyView(
    ZylvaniSemanticColors colors,
    OwnershipGraphDto graph,
  ) {
    final focusId = graph.focusEntity.id;
    final nodeById = <UuidValue, CanonicalEntity>{
      for (final n in graph.nodes)
        if (n.id != null) n.id!: n,
    };

    if (graph.focusEntity.entityKind == EntityKind.naturalPerson) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionLabel(
            colors,
            'Controlled & Directed Companies (${graph.personCompanies.length})',
          ),
          const SizedBox(height: 6),
          for (final link in graph.personCompanies)
            _graphNodeTile(
              colors,
              title: link.companyName,
              subtitle: _formatPersonLinkSubtitle(link),
              badges: [
                if (link.effectiveMaxPct > 0)
                  _fmtRange(link.effectiveMinPct, link.effectiveMaxPct),
                if (link.isUbo) 'UBO ≥25%',
                if (link.roleLabel != null && link.roleLabel!.isNotEmpty)
                  link.roleLabel!
                else if (link.isDirectorOrOfficer)
                  'Officer / Director',
              ],
              onTap: () => _selectEntity(link.companyId, hydrateLive: false),
            ),
          if (graph.sharedConnections.isNotEmpty)
            ..._buildSplitSharedConnections(colors, graph.sharedConnections),
        ],
      );
    }

    final parents = graph.edges
        .where(
          (e) =>
              e.targetEntityId == focusId &&
              e.relationshipType != RelationshipType.officerDirector,
        )
        .toList();
    final children = graph.edges
        .where(
          (e) =>
              e.sourceEntityId == focusId &&
              e.relationshipType != RelationshipType.officerDirector,
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionLabel(
          colors,
          'Upstream Parents & Owners (${graph.stakes.length})',
        ),
        const SizedBox(height: 6),
        if (graph.stakes.isEmpty && parents.isEmpty)
          _emptyBox(
            colors,
            'No upstream parent or shareholder edges recorded yet for this entity.',
          )
        else
          for (final stake in graph.stakes)
            _graphNodeTile(
              colors,
              title: stake.ownerName,
              subtitle:
                  '${stake.ownerKind == EntityKind.naturalPerson ? 'Natural Person' : 'Corporate Owner'} · ${stake.pathCount} path${stake.pathCount == 1 ? '' : 's'}',
              badges: [
                _fmtRange(stake.effectiveMinPct, stake.effectiveMaxPct),
                if (stake.isUbo) 'UBO ≥25%',
                if (stake.isTerminalOwner) 'Terminal',
              ],
              onTap: () => _selectEntity(
                stake.ownerId,
                hydrateLive: !graph.isSandboxData,
              ),
            ),
        const SizedBox(height: 14),
        _sectionLabel(
          colors,
          'Direct Subsidiaries & Controlled Entities (${children.length})',
        ),
        const SizedBox(height: 6),
        if (children.isEmpty)
          _emptyBox(colors, 'No downstream subsidiaries recorded.')
        else
          for (final edge in children)
            _graphNodeTile(
              colors,
              title:
                  nodeById[edge.targetEntityId]?.canonicalName ??
                  edge.targetEntityId.toString(),
              subtitle: [
                nodeById[edge.targetEntityId]?.primaryJurisdiction ?? 'GLOBAL',
                edge.controlBasis ?? edge.relationshipType.name,
              ].join(' · '),
              badges: [
                if (edge.sharePctMin != null && edge.sharePctMax != null)
                  _fmtRange(edge.sharePctMin!, edge.sharePctMax!),
              ],
              onTap: () => _selectEntity(
                edge.targetEntityId,
                hydrateLive: !graph.isSandboxData,
              ),
            ),
        if (graph.officers.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionLabel(
            colors,
            'Directors & Officers (${graph.officers.length})',
          ),
          const SizedBox(height: 6),
          for (final o in graph.officers)
            _graphNodeTile(
              colors,
              title: o.officerName,
              subtitle: o.roleBasis ?? 'Director / Officer',
              badges: [
                if (o.officerName == '[Suppressed]') 'Redacted' else 'Person',
              ],
              onTap: () => _selectEntity(o.officerId, hydrateLive: false),
            ),
        ],
      ],
    );
  }


  Widget _buildInvestigationTrail(ZylvaniSemanticColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Icon(Icons.route_rounded, size: 15, color: colors.accent),
            const SizedBox(width: 8),
            Text(
              'Trail:',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            for (var i = 0; i < _trail.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 15,
                    color: colors.textMuted,
                  ),
                ),
              InkWell(
                onTap: i == _trail.length - 1
                    ? null
                    : () => _selectEntity(
                          _trail[i].id,
                          hydrateLive: false,
                          truncateTrailToIndex: i,
                        ),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: i == _trail.length - 1
                        ? colors.accent.withValues(alpha: 0.14)
                        : colors.bg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: i == _trail.length - 1
                          ? colors.accent
                          : colors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _trail[i].kind == EntityKind.naturalPerson
                            ? Icons.person_outline_rounded
                            : Icons.apartment_rounded,
                        size: 12,
                        color: i == _trail.length - 1
                            ? colors.accent
                            : colors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _trail[i].name,
                        style: TextStyle(
                          color: i == _trail.length - 1
                              ? colors.accent
                              : colors.text,
                          fontSize: 11.5,
                          fontWeight: i == _trail.length - 1
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAsOfTimelineBar(ZylvaniSemanticColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history_rounded, size: 15, color: colors.accent),
              const SizedBox(width: 6),
              Text(
                'As-of Date:',
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final preset in _asOfPresets)
                    InkWell(
                      onTap: () => _selectAsOfPreset(preset.$1),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _asOfPreset == preset.$1
                              ? colors.accent
                              : colors.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _asOfPreset == preset.$1
                                ? colors.accent
                                : colors.border,
                          ),
                        ),
                        child: Text(
                          preset.$2,
                          style: TextStyle(
                            color: _asOfPreset == preset.$1
                                ? colors.bg
                                : colors.text,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (_asOfPreset != 'today')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.accent.withValues(alpha: 0.5)),
              ),
              child: Text(
                'Compare vs Today · $_asOfPreset -> Today',
                style: TextStyle(
                  color: colors.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOwnershipDiffCard(
    ZylvaniSemanticColors colors,
    OwnershipDiffDto diff,
  ) {
    final hasAny = diff.addedOwners.isNotEmpty ||
        diff.removedOwners.isNotEmpty ||
        diff.changedStakes.isNotEmpty ||
        diff.addedOfficers.isNotEmpty ||
        diff.removedOfficers.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows_rounded, size: 16, color: colors.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Ownership & Officer Changes ($_asOfPreset -> Today)',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasAny)
            Text(
              'No ownership stake shifts or officer appointments changed between $_asOfPreset and Today.',
              style: TextStyle(color: colors.textMuted, fontSize: 12),
            )
          else ...[
            for (final item in diff.changedStakes)
              _diffRow(
                colors,
                symbol: 'Δ',
                tint: colors.accent,
                label: '${item.entityName}: ${item.changeSummary}',
                onTap: () => _selectEntity(item.entityId, hydrateLive: false),
              ),
            for (final item in diff.addedOwners)
              _diffRow(
                colors,
                symbol: '+',
                tint: colors.success,
                label: '${item.entityName}: ${item.changeSummary}',
                onTap: () => _selectEntity(item.entityId, hydrateLive: false),
              ),
            for (final item in diff.removedOwners)
              _diffRow(
                colors,
                symbol: '-',
                tint: const Color(0xFFF59E0B),
                label: '${item.entityName}: ${item.changeSummary}',
                onTap: () => _selectEntity(item.entityId, hydrateLive: false),
              ),
            for (final item in diff.addedOfficers)
              _diffRow(
                colors,
                symbol: '+',
                tint: colors.success,
                label: '${item.entityName}: ${item.changeSummary}',
                onTap: () => _selectEntity(item.entityId, hydrateLive: false),
              ),
            for (final item in diff.removedOfficers)
              _diffRow(
                colors,
                symbol: '-',
                tint: const Color(0xFFF59E0B),
                label: '${item.entityName}: ${item.changeSummary}',
                onTap: () => _selectEntity(item.entityId, hydrateLive: false),
              ),
          ],
        ],
      ),
    );
  }

  Widget _diffRow(
    ZylvaniSemanticColors colors, {
    required String symbol,
    required Color tint,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                symbol,
                style: TextStyle(
                  color: tint,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSplitSharedConnections(
    ZylvaniSemanticColors colors,
    List<SharedConnectionDto> all,
  ) {
    final people = all
        .where((sc) => sc.otherEntityKind == EntityKind.naturalPerson)
        .toList();
    final corporates = all
        .where((sc) => sc.otherEntityKind != EntityKind.naturalPerson)
        .toList();

    return [
      if (people.isNotEmpty) ...[
        const SizedBox(height: 14),
        _sectionLabel(
          colors,
          'Co-Directors & Human Connections (${people.length})',
        ),
        const SizedBox(height: 8),
        for (final sc in people)
          _graphNodeTile(
            colors,
            title: sc.otherEntityName,
            subtitle:
                '${sc.connectionLabel ?? 'Co-Director'} via: ${sc.sharedCompanyNames.join(', ')}',
            badges: [
              if (sc.privacySuppressed) 'Suppressed',
              sc.connectionLabel ?? 'Co-Director',
            ],
            onTap: () => _selectEntity(sc.otherEntityId, hydrateLive: false),
          ),
      ],
      if (corporates.isNotEmpty) ...[
        const SizedBox(height: 14),
        _sectionLabel(
          colors,
          'Shared Corporate Co-Owners (${corporates.length})',
        ),
        const SizedBox(height: 8),
        for (final sc in corporates)
          _graphNodeTile(
            colors,
            title: sc.otherEntityName,
            subtitle: 'Shared entity via: ${sc.sharedCompanyNames.join(', ')}',
            badges: const ['Corporate Co-Owner'],
            onTap: () => _selectEntity(sc.otherEntityId, hydrateLive: false),
          ),
      ],
    ];
  }

  Widget _buildConnectorsFooter(ZylvaniSemanticColors colors) {
    if (_connectors.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Official Open Registry Connectors (Zero-Cost v1 · Swappable Live / Sandbox)',
            style: TextStyle(
              color: colors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _connectors.map((c) {
              final isSandbox = c.licenseId == 'SANDBOX-MOCK';
              return Container(
                constraints: const BoxConstraints(maxWidth: 360),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.displayName,
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _provenancePill(
                          colors,
                          isSandbox: isSandbox,
                          sourceRegistry: c.statusLabel,
                          licenseId: c.licenseId,
                          overrideText: isSandbox
                              ? 'SANDBOX MOCK'
                              : '${c.statusLabel.toUpperCase()} · ${c.licenseId}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      c.notes,
                      style: TextStyle(color: colors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _modeButton(
    ZylvaniSemanticColors colors, {
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? colors.accent.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: selected ? colors.accent : colors.textMuted,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: selected ? colors.accent : colors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickChip(
    ZylvaniSemanticColors colors, {
    required String label,
    required bool isSandbox,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isSandbox
        ? (isDark ? const Color(0xFFF59E0B) : const Color(0xFFB45309))
        : colors.accent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tint.withValues(alpha: 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: colors.text,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _filterChip(
    ZylvaniSemanticColors colors,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? colors.accent.withValues(alpha: 0.16) : colors.bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? colors.accent : colors.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _graphNodeTile(
    ZylvaniSemanticColors colors, {
    required String title,
    required String subtitle,
    required List<String> badges,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: colors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final b in badges)
                    _pill(colors, b, accent: b.contains('UBO')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(ZylvaniSemanticColors colors, String text) {
    return Text(
      text,
      style: TextStyle(
        color: colors.textMuted,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _emptyBox(ZylvaniSemanticColors colors, String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        text,
        style: TextStyle(color: colors.textMuted, fontSize: 12),
      ),
    );
  }

  Widget _buildBanner(
    ZylvaniSemanticColors colors,
    String message, {
    bool isError = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isError ? Colors.redAccent : colors.border,
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: isError ? Colors.redAccent : colors.text,
          fontSize: 12,
        ),
      ),
    );
  }

  static String _formatPersonLinkSubtitle(PersonCompanyLinkDto link) {
    final role = link.roleLabel ??
        (link.isDirectorOrOfficer ? 'Director / Officer' : 'Shareholder');
    final detail = link.roleDetail?.trim();
    if (detail != null &&
        detail.isNotEmpty &&
        detail.toLowerCase() != role.toLowerCase()) {
      return '${link.jurisdiction} · $role — $detail';
    }
    return '${link.jurisdiction} · $role';
  }

  Widget _buildStructureSignalsCard(
    ZylvaniSemanticColors colors,
    EntityDossierDto dossier,
    OwnershipGraphDto graph,
  ) {
    final report = TransparencyRiskAnalyzer.analyze(
      dossier: dossier,
      graph: graph,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final positiveColor =
        isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final cautionColor =
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    final ratingColor = switch (report.rating) {
      TransparencyRating.high => positiveColor,
      TransparencyRating.moderate => colors.accent,
      TransparencyRating.limited => cautionColor,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 15,
                color: ratingColor,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Structure & Transparency Signals',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: ratingColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: ratingColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  report.ratingLabel,
                  style: TextStyle(
                    color: ratingColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            report.summary,
            style: TextStyle(
              color: colors.textMuted,
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final sig in report.signals)
                Tooltip(
                  message: sig.detail,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: switch (sig.tone) {
                        TransparencySignalTone.positive =>
                          positiveColor.withValues(alpha: 0.10),
                        TransparencySignalTone.caution =>
                          cautionColor.withValues(alpha: 0.12),
                        TransparencySignalTone.neutral => colors.surface,
                      },
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: switch (sig.tone) {
                          TransparencySignalTone.positive =>
                            positiveColor.withValues(alpha: 0.35),
                          TransparencySignalTone.caution =>
                            cautionColor.withValues(alpha: 0.45),
                          TransparencySignalTone.neutral => colors.border,
                        },
                      ),
                    ),
                    child: Text(
                      sig.label,
                      style: TextStyle(
                        color: switch (sig.tone) {
                          TransparencySignalTone.positive => positiveColor,
                          TransparencySignalTone.caution => cautionColor,
                          TransparencySignalTone.neutral => colors.text,
                        },
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSanctionsBanner(
    ZylvaniSemanticColors colors,
    UuidValue entityId,
  ) {
    final result = _sanctionsResult;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dangerTint =
        isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);

    if (_isScreeningSanctions && result == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.accent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Screening graph entities against live US OFAC SDN + UN Consolidated + UK OFSI…',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    if (_sanctionsError != null && result == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.shield_outlined, size: 15, color: colors.textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _sanctionsError!,
                style: TextStyle(color: colors.textMuted, fontSize: 11.5),
              ),
            ),
            InkWell(
              onTap: () => _screenEntitySanctions(entityId),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: colors.accent,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (result == null) return const SizedBox.shrink();

    final tint = result.isClear ? colors.success : dangerTint;
    final shortSha = result.listSha256.length >= 10
        ? result.listSha256.substring(0, 10)
        : result.listSha256;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tint.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                result.isClear
                    ? Icons.verified_user_rounded
                    : Icons.warning_amber_rounded,
                size: 15,
                color: tint,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  result.isClear
                      ? 'Sanctions Clear (OFAC + UN + UK OFSI) · ${result.screenedEntitiesCount} graph entit${result.screenedEntitiesCount == 1 ? 'y' : 'ies'} screened against ${result.totalSdnEntries} live entries'
                      : 'Sanctions Alert (OFAC + UN + UK OFSI): ${result.matches.length} potential match${result.matches.length == 1 ? '' : 'es'} across ${result.screenedEntitiesCount} graph entities',
                  style: TextStyle(
                    color: tint,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: _isScreeningSanctions
                    ? null
                    : () => _screenEntitySanctions(entityId),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.refresh_rounded,
                    size: 14,
                    color: tint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${result.sourcesSummary ?? 'US OFAC SDN + UN Consolidated + UK OFSI'} · SHA-256: $shortSha…',
            style: TextStyle(color: colors.textMuted, fontSize: 11),
          ),
          if (result.matches.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final m in result.matches.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• [${m.sourceList ?? 'US OFAC SDN'}] ${m.matchedEntityName} → ${m.sdnName} (${m.sdnUid} · ${m.program} · ${(m.confidence * 100).round()}%)',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _provenancePill(
    ZylvaniSemanticColors colors, {
    required bool isSandbox,
    String? sourceRegistry,
    String? licenseId,
    String? overrideText,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isSandbox
        ? (isDark ? const Color(0xFFF59E0B) : const Color(0xFFB45309))
        : (isDark ? const Color(0xFF34D399) : const Color(0xFF047857));

    final regLabel = _registryShortLabel(sourceRegistry);
    final text = overrideText ??
        (isSandbox
            ? 'SANDBOX MOCK · $regLabel'
            : sourceRegistry == 'us_sec_edgar'
                ? 'LIVE · SEC EDGAR'
                : 'LIVE · $regLabel${licenseId != null ? ' $licenseId' : ''}');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tint.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: tint,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _pill(
    ZylvaniSemanticColors colors,
    String text, {
    bool accent = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent
            ? colors.accent.withValues(alpha: 0.16)
            : colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accent ? colors.accent.withValues(alpha: 0.5) : colors.border,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: accent ? colors.accent : colors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static bool _isSandboxAssertion(SourceAssertion a) =>
      a.licenseId == 'SANDBOX-MOCK' || a.sourceRegistry.endsWith('_mock');

  static String _registryShortLabel(String? reg) => switch (reg) {
    'gleif' => 'GLEIF',
    'us_sec_edgar' => 'SEC EDGAR',
    'au_asic' => 'AU ASIC',
    'nz_mbie' || 'nz_mbie_mock' => 'NZ MBIE',
    'au_abr' || 'au_abr_mock' => 'AU ABR',
    'uk_companies_house' || 'uk_ch_mock' => 'UK CH',
    null || '' => 'REGISTRY',
    _ => reg.toUpperCase(),
  };

  static String _schemeLabel(IdentifierScheme scheme) => switch (scheme) {
    IdentifierScheme.gleifLei => 'LEI',
    IdentifierScheme.nzbn => 'NZBN',
    IdentifierScheme.nzCompanyNumber => 'NZCN',
    IdentifierScheme.auAbn => 'ABN',
    IdentifierScheme.auAcn => 'ACN',
    IdentifierScheme.ukCrn => 'UK CRN',
    IdentifierScheme.usCik => 'US CIK',
    IdentifierScheme.usEin => 'US EIN',
    IdentifierScheme.other => 'REG ID',
  };

  static String _fmtPct(double value) =>
      value == value.roundToDouble()
          ? '${value.toInt()}%'
          : '${value.toStringAsFixed(1)}%';

  static String _fmtRange(double min, double max) =>
      (max - min).abs() < 0.05 ? _fmtPct(max) : '${_fmtPct(min)}–${_fmtPct(max)}';
}
