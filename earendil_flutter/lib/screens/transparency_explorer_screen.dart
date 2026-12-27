import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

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

  bool _isBootstrapping = false;
  bool _isSearching = false;
  bool _isLoadingDetail = false;
  String? _errorMessage;

  List<EntitySearchResultDto> _results = const [];
  List<ConnectorStatusDto> _connectors = const [];
  TransparencyStatsDto? _stats;
  EntityDossierDto? _dossier;
  OwnershipGraphDto? _graph;
  UuidValue? _selectedEntityId;

  static const _countries = ['ALL', 'NZ', 'AU', 'GB', 'US', 'DE'];
  static const _exampleQueries = [
    'Fonterra',
    'Air New Zealand',
    'ANZ',
    'Unilever',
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
      final showcaseFuture = widget.client.transparency.ensureShowcaseSeeded();
      final connectorsFuture = widget.client.transparency
          .listConnectorStatuses();
      final statsFuture = widget.client.transparency.getStats();

      final showcase = await showcaseFuture;
      final connectors = await connectorsFuture;
      final stats = await statsFuture;

      if (!mounted) return;
      setState(() {
        _results = showcase;
        _connectors = connectors;
        _stats = stats;
        _isBootstrapping = false;
      });

      if (showcase.isNotEmpty) {
        // Prefer an entity with existing children/parents for an immediately rich graph.
        final featured = showcase.firstWhere(
          (r) => r.childCount > 0 || r.parentCount > 0,
          orElse: () => showcase.first,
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

  Future<void> _runSearch([String? overrideQuery]) async {
    if (overrideQuery != null) {
      _searchController.text = overrideQuery;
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

      if (hits.isNotEmpty && hits.first.entity.id != null) {
        await _selectEntity(hits.first.entity.id!, hydrateLive: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _errorMessage = 'Live lookup failed: $e';
      });
    }
  }

  Future<void> _selectEntity(
    UuidValue entityId, {
    bool hydrateLive = true,
  }) async {
    setState(() {
      _selectedEntityId = entityId;
      _isLoadingDetail = true;
      _errorMessage = null;
    });
    try {
      final dossier = await widget.client.transparency.getEntityDossier(
        entityId: entityId,
        hydrateLive: hydrateLive,
      );
      final graph = await widget.client.transparency.getOwnershipGraph(
        entityId: entityId,
        hydrateLive: false,
      );
      final stats = await widget.client.transparency.getStats();

      if (!mounted) return;
      setState(() {
        _dossier = dossier;
        _graph = graph;
        _stats = stats;
        _isLoadingDetail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _errorMessage = 'Could not load entity graph: $e';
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
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(colors),
                  const SizedBox(height: 16),
                  _buildSearchSection(colors),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _buildBanner(colors, _errorMessage!, isError: true),
                  ],
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      final dossierCard = _buildDossierPanel(colors);
                      final graphCard = _buildGraphPanel(colors);
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: dossierCard),
                            const SizedBox(width: 16),
                            Expanded(flex: 6, child: graphCard),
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
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(
                  Icons.hub_outlined,
                  color: colors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Earendil',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Global Company & People Transparency Graph',
                    style: TextStyle(
                      color: colors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (stats != null)
                _pill(
                  colors,
                  '${stats.canonicalEntities} entities · ${stats.ownershipEdges} edges · ${stats.activeConnectors}/${stats.totalConnectors} live',
                  accent: true,
                )
              else if (_isBootstrapping)
                _pill(colors, 'Connecting to live registries…', accent: true),
              OutlinedButton.icon(
                onPressed: widget.onToggleTheme,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.text,
                  side: BorderSide(color: colors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                icon: Icon(
                  widget.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 16,
                ),
                label: Text(
                  widget.isDarkMode ? 'Light' : 'Dark',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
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
                  style: TextStyle(color: colors.text, fontSize: 14),
                  onSubmitted: (_) => _runSearch(),
                  decoration: InputDecoration(
                    hintText:
                        'Search company, LEI, NZBN/NZCN, ABN/ACN, UK CRN, or person…',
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
              FilledButton.icon(
                onPressed: _isSearching ? null : () => _runSearch(),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.bg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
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
                label: Text(_isSearching ? 'Searching…' : 'Search'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Live GLEIF examples:',
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              for (final q in _exampleQueries)
                ActionChip(
                  label: Text(
                    q,
                    style: TextStyle(color: colors.text, fontSize: 12),
                  ),
                  backgroundColor: colors.bg,
                  side: BorderSide(color: colors.border),
                  onPressed: _isSearching ? null : () => _runSearch(q),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final filter in const [
                ('ALL', 'All Entities'),
                ('CORPORATE', 'Companies'),
                ('PERSON', 'People'),
              ])
                ChoiceChip(
                  label: Text(
                    filter.$2,
                    style: TextStyle(
                      color: _entityFilter == filter.$1
                          ? colors.bg
                          : colors.text,
                      fontSize: 12,
                    ),
                  ),
                  selected: _entityFilter == filter.$1,
                  selectedColor: colors.accent,
                  backgroundColor: colors.bg,
                  side: BorderSide(color: colors.border),
                  onSelected: (_) {
                    setState(() => _entityFilter = filter.$1);
                    _runSearch();
                  },
                ),
              const SizedBox(width: 4),
              for (final c in _countries)
                ChoiceChip(
                  label: Text(
                    c,
                    style: TextStyle(
                      color: _selectedCountry == c ? colors.bg : colors.text,
                      fontSize: 12,
                    ),
                  ),
                  selected: _selectedCountry == c,
                  selectedColor: colors.accent,
                  backgroundColor: colors.bg,
                  side: BorderSide(color: colors.border),
                  onSelected: (_) {
                    setState(() => _selectedCountry = c);
                    _runSearch();
                  },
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
                return InkWell(
                  onTap: id == null
                      ? null
                      : () => _selectEntity(id, hydrateLive: true),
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
                        Text(
                          item.entity.canonicalName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            item.entity.primaryJurisdiction,
                            if (primaryId != null)
                              '${_schemeLabel(primaryId.scheme)}: ${primaryId.value}',
                            if (item.parentCount > 0)
                              '${item.parentCount} parent${item.parentCount == 1 ? '' : 's'}',
                            if (item.childCount > 0)
                              '${item.childCount} child${item.childCount == 1 ? '' : 'ren'}',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 11,
                          ),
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
              Icon(Icons.badge_outlined, color: colors.accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Entity Dossier & Provenance',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_isLoadingDetail)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (dossier == null)
            Text(
              _isBootstrapping
                  ? 'Hydrating live GLEIF corporate records…'
                  : 'Select an entity or search above to inspect verified multi-jurisdiction identifiers and source assertions.',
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
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _pill(
                  colors,
                  dossier.entity.entityKind == EntityKind.naturalPerson
                      ? 'Natural Person'
                      : 'Corporate Entity',
                  accent: true,
                ),
                _pill(colors, 'Jurisdiction: ${dossier.entity.primaryJurisdiction}'),
                _pill(colors, 'Status: ${dossier.entity.status.toUpperCase()}'),
                if (dossier.entity.legalForm != null &&
                    dossier.entity.legalForm!.isNotEmpty)
                  _pill(colors, 'Form: ${dossier.entity.legalForm}'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Verified Registry Identifiers (${dossier.identifiers.length})',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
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
                          fontSize: 13,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Text(
              'Immutable Source Assertions (${dossier.assertions.length})',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            for (final a in dossier.assertions)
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
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _pill(colors, a.sourceRegistry.toUpperCase(), accent: true),
                        _pill(colors, a.licenseId),
                        _pill(
                          colors,
                          'Observed ${a.observedAt.toUtc().toIso8601String().substring(0, 10)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'sha256: ${a.payloadSha256.length > 16 ? a.payloadSha256.substring(0, 16) : a.payloadSha256}…',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 11,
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

  Widget _buildGraphPanel(ZylvaniSemanticColors colors) {
    final graph = _graph;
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
              Icon(Icons.account_tree_outlined, color: colors.accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ownership & People Transparency Graph',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (graph != null)
                _pill(
                  colors,
                  '${graph.nodes.length} nodes · ${graph.edges.length} edges',
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (graph == null)
            Text(
              _isBootstrapping
                  ? 'Resolving Level 2 parent-child ownership chains…'
                  : 'Select an entity to trace upstream parents, UBOs, direct subsidiaries, and linked people.',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            )
          else
            _buildHierarchyView(colors, graph),
        ],
      ),
    );
  }

  Widget _buildHierarchyView(ZylvaniSemanticColors colors, OwnershipGraphDto graph) {
    final focus = graph.focusEntity;
    final focusId = focus.id;
    final nodeById = <UuidValue, CanonicalEntity>{
      for (final n in graph.nodes)
        if (n.id != null) n.id!: n,
    };

    final parentEdges = graph.edges
        .where((e) => e.targetEntityId == focusId)
        .toList();
    final childEdges = graph.edges
        .where((e) => e.sourceEntityId == focusId)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Upstream Parents & UBOs
        _sectionLabel(
          colors,
          'Upstream Parents & Ultimate Beneficial Owners (${graph.stakes.length})',
        ),
        const SizedBox(height: 6),
        if (parentEdges.isEmpty && graph.stakes.isEmpty)
          _emptyHint(
            colors,
            'No upstream consolidating parent reported in currently hydrated registries (terminal/independent parent).',
          )
        else ...[
          for (final stake in graph.stakes)
            _graphNodeTile(
              colors,
              title: stake.ownerName,
              subtitle:
                  'Effective control: ${_fmtPct(stake.effectiveMinPct)}–${_fmtPct(stake.effectiveMaxPct)} · ${stake.pathCount} path${stake.pathCount == 1 ? '' : 's'}',
              badges: [
                if (stake.isUbo) 'UBO',
                if (stake.isTerminalOwner) 'Ultimate Parent',
              ],
              onTap: () => _selectEntity(stake.ownerId, hydrateLive: true),
            ),
        ],

        const SizedBox(height: 12),
        Center(
          child: Icon(Icons.arrow_downward, size: 16, color: colors.textMuted),
        ),
        const SizedBox(height: 8),

        // Focus Entity Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.accent, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _pill(colors, 'FOCUS ENTITY', accent: true),
                  const SizedBox(width: 8),
                  _pill(colors, focus.primaryJurisdiction),
                  if (graph.detectedCyclesCount > 0) ...[
                    const SizedBox(width: 8),
                    _pill(colors, '${graph.detectedCyclesCount} cycle(s)'),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                focus.canonicalName,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),
        Center(
          child: Icon(Icons.arrow_downward, size: 16, color: colors.textMuted),
        ),
        const SizedBox(height: 10),

        // Downstream Subsidiaries
        _sectionLabel(
          colors,
          'Direct Subsidiaries & Controlled Entities (${childEdges.length})',
        ),
        const SizedBox(height: 6),
        if (childEdges.isEmpty)
          _emptyHint(
            colors,
            'No direct Level 2 subsidiaries reported for this entity in GLEIF.',
          )
        else
          for (final edge in childEdges.take(15))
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
                  '${_fmtPct(edge.sharePctMin!)}–${_fmtPct(edge.sharePctMax!)}',
              ],
              onTap: () =>
                  _selectEntity(edge.targetEntityId, hydrateLive: true),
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
              badges: const ['Person'],
              onTap: () => _selectEntity(o.officerId, hydrateLive: false),
            ),
        ],
      ],
    );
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
            'Official Open Registry Connectors (Zero-Cost v1)',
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
              return Container(
                width: 260,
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _pill(colors, c.statusLabel, accent: c.isConfigured),
                        _pill(colors, c.licenseId),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.notes,
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 11,
                      ),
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
          padding: const EdgeInsets.all(10),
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
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(width: 8),
                Wrap(
                  spacing: 4,
                  children: [
                    for (final b in badges) _pill(colors, b, accent: b == 'UBO'),
                  ],
                ),
              ],
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 16, color: colors.textMuted),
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

  Widget _emptyHint(ZylvaniSemanticColors colors, String text) {
    return Container(
      padding: const EdgeInsets.all(10),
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

  Widget _pill(ZylvaniSemanticColors colors, String text, {bool accent = false}) {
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

  static String _schemeLabel(IdentifierScheme scheme) => switch (scheme) {
    IdentifierScheme.gleifLei => 'LEI',
    IdentifierScheme.nzbn => 'NZBN',
    IdentifierScheme.nzCompanyNumber => 'NZCN',
    IdentifierScheme.auAbn => 'ABN',
    IdentifierScheme.auAcn => 'ACN',
    IdentifierScheme.ukCrn => 'UK CRN',
    IdentifierScheme.other => 'REG ID',
  };

  static String _fmtPct(double value) =>
      value == value.roundToDouble()
          ? '${value.toInt()}%'
          : '${value.toStringAsFixed(1)}%';
}
