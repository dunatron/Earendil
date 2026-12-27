import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

import '../widgets/dossier_export_dialog.dart';
import '../widgets/interactive_ownership_graph.dart';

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

  bool _isBootstrapping = false;
  bool _isSearching = false;
  bool _isLoadingDetail = false;
  bool _isExporting = false;
  String? _errorMessage;

  List<EntitySearchResultDto> _results = const [];
  List<ConnectorStatusDto> _connectors = const [];
  TransparencyStatsDto? _stats;
  EntityDossierDto? _dossier;
  OwnershipGraphDto? _graph;
  UuidValue? _selectedEntityId;

  static const _countries = ['ALL', 'NZ', 'AU', 'GB', 'US', 'DE'];
  static const _liveExampleQueries = [
    'Fonterra',
    'Air New Zealand',
    'Unilever',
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
                                if (primaryId != null)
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
          Row(
            children: [
              Icon(
                isPerson
                    ? Icons.person_search_outlined
                    : Icons.badge_outlined,
                color: colors.accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isPerson
                      ? 'Person Dossier & Transparency'
                      : 'Entity Dossier & Provenance',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (dossier != null)
                TextButton.icon(
                  onPressed: _isExporting ? null : _exportCurrentDossier,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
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
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              if (_isLoadingDetail)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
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
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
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
            ),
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
                  subtitle:
                      '${link.jurisdiction} · ${link.isDirectorOrOfficer ? 'Director / Officer' : 'Shareholder'}',
                  badges: [
                    if (link.effectiveMaxPct > 0)
                      _fmtRange(link.effectiveMinPct, link.effectiveMaxPct),
                    if (link.isUbo) 'UBO ≥25%',
                    if (link.isDirectorOrOfficer) 'Director',
                  ],
                  onTap: () => _selectEntity(link.companyId, hydrateLive: false),
                ),
            ],
            if (isPerson &&
                graph != null &&
                graph.sharedConnections.isNotEmpty) ...[
              const SizedBox(height: 14),
              _sectionLabel(
                colors,
                'Co-Directors & Shared Connections (${graph.sharedConnections.length})',
              ),
              const SizedBox(height: 8),
              for (final sc in graph.sharedConnections)
                _graphNodeTile(
                  colors,
                  title: sc.otherEntityName,
                  subtitle: 'Shared via: ${sc.sharedCompanyNames.join(', ')}',
                  badges: [
                    if (sc.privacySuppressed) 'Suppressed',
                    sc.otherEntityKind == EntityKind.naturalPerson
                        ? 'Co-Director'
                        : 'Co-Owner',
                  ],
                  onTap: () =>
                      _selectEntity(sc.otherEntityId, hydrateLive: false),
                ),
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
            _sectionLabel(
              colors,
              'Immutable Source Assertions (${dossier.assertions.length})',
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
          if (graph != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _provenancePill(
                  colors,
                  isSandbox: graph.isSandboxData,
                  sourceRegistry: graph.provenanceRegistries.isNotEmpty
                      ? graph.provenanceRegistries.first
                      : null,
                  licenseId: graph.isSandboxData ? 'SANDBOX-MOCK' : 'CC0-1.0',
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
                  '${link.companyName} · ${link.effectiveMaxPct > 0 ? _fmtRange(link.effectiveMinPct, link.effectiveMaxPct) : 'Director'}${link.isUbo ? ' (UBO)' : ''}',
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
              subtitle:
                  '${link.jurisdiction} · ${link.isDirectorOrOfficer ? 'Director / Officer' : 'Shareholder'}',
              badges: [
                if (link.effectiveMaxPct > 0)
                  _fmtRange(link.effectiveMinPct, link.effectiveMaxPct),
                if (link.isUbo) 'UBO ≥25%',
              ],
              onTap: () => _selectEntity(link.companyId, hydrateLive: false),
            ),
          if (graph.sharedConnections.isNotEmpty) ...[
            const SizedBox(height: 14),
            _sectionLabel(
              colors,
              'Co-Directors & Shared Connections (${graph.sharedConnections.length})',
            ),
            const SizedBox(height: 6),
            for (final sc in graph.sharedConnections)
              _graphNodeTile(
                colors,
                title: sc.otherEntityName,
                subtitle: 'Via: ${sc.sharedCompanyNames.join(', ')}',
                badges: [
                  if (sc.privacySuppressed) 'Suppressed',
                  sc.otherEntityKind == EntityKind.naturalPerson
                      ? 'Person'
                      : 'Corporate',
                ],
                onTap: () =>
                    _selectEntity(sc.otherEntityId, hydrateLive: false),
              ),
          ],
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
                          overrideText: '${c.statusLabel.toUpperCase()} · ${c.licenseId}',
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
    IdentifierScheme.other => 'REG ID',
  };

  static String _fmtPct(double value) =>
      value == value.roundToDouble()
          ? '${value.toInt()}%'
          : '${value.toStringAsFixed(1)}%';

  static String _fmtRange(double min, double max) =>
      (max - min).abs() < 0.05 ? _fmtPct(max) : '${_fmtPct(min)}–${_fmtPct(max)}';
}
