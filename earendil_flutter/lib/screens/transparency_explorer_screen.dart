// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

import '../data/sample_transparency_graph.dart';

class TransparencyExplorerScreen extends StatefulWidget {
  const TransparencyExplorerScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<TransparencyExplorerScreen> createState() =>
      _TransparencyExplorerScreenState();
}

class _TransparencyExplorerScreenState
    extends State<TransparencyExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCountry = 'ALL';
  String _selectedScheme = 'ALL';
  String _entityFilter = 'ALL'; // ALL | CORPORATE | PERSON
  String _selectedEntityId = 'co-aotearoa';

  static const _countries = ['ALL', 'NZ', 'AU', 'GB', 'GLOBAL'];
  static const _schemes = ['ALL', 'NZBN', 'NZCN', 'ABN', 'ACN', 'LEI', 'UK CRN'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PreviewEntity> get _filteredEntities {
    final q = _searchController.text.trim().toLowerCase();
    return samplePreviewEntities.where((entity) {
      if (_entityFilter == 'CORPORATE' &&
          entity.kind != PreviewEntityKind.corporate) {
        return false;
      }
      if (_entityFilter == 'PERSON' &&
          entity.kind != PreviewEntityKind.naturalPerson) {
        return false;
      }
      if (_selectedCountry != 'ALL' &&
          entity.jurisdiction != _selectedCountry &&
          !entity.identifiers.any((id) => id.country == _selectedCountry)) {
        return false;
      }
      if (_selectedScheme != 'ALL' &&
          !entity.identifiers.any((id) => id.scheme == _selectedScheme)) {
        return false;
      }
      if (q.isEmpty) return true;
      final nameMatch = entity.displayName.toLowerCase().contains(q);
      final idMatch = entity.identifiers.any(
        (id) =>
            id.value.toLowerCase().contains(q) ||
            id.scheme.toLowerCase().contains(q),
      );
      return nameMatch || idMatch;
    }).toList();
  }

  PreviewEntity get _selectedEntity => samplePreviewEntities.firstWhere(
    (e) => e.id == _selectedEntityId,
    orElse: () => samplePreviewEntities.first,
  );

  PreviewEntity _entityById(String id) => samplePreviewEntities.firstWhere(
    (e) => e.id == id,
    orElse: () => samplePreviewEntities.first,
  );

  @override
  Widget build(BuildContext context) {
    final zTheme = ZylvaniTheme.of(context);
    final colors = zTheme.colors;
    final entity = _selectedEntity;
    final filtered = _filteredEntities;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(colors),
                  const SizedBox(height: 16),
                  _buildSearchBar(colors, filtered),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 860;
                      final dossier = _buildDossierCard(colors, entity);
                      final graph = _buildGraphExplorerCard(colors, entity);
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: dossier),
                            const SizedBox(width: 16),
                            Expanded(flex: 6, child: graph),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          dossier,
                          const SizedBox(height: 16),
                          graph,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ZylvaniSemanticColors colors) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Earendil',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(width: 10),
                const AppBadge(label: 'Sample Preview Data'),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Global company & people transparency and ownership graph — ANZ, UK & GLEIF',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
          ],
        ),
        AppButton(
          label: widget.isDarkMode ? 'Switch to Light' : 'Switch to Dark',
          variant: AppButtonVariant.secondary,
          onPressed: widget.onToggleTheme,
        ),
      ],
    );
  }

  Widget _buildSearchBar(
    ZylvaniSemanticColors colors,
    List<PreviewEntity> filtered,
  ) {
    return AppSurfaceCard(
      variant: AppSurfaceCardVariant.outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Multi-Identifier & Person Search',
            style: TextStyle(
              color: colors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(color: colors.text, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search company, person, NZBN, ABN, LEI, UK CRN…',
                    hintStyle: TextStyle(color: colors.textSubtle),
                    isDense: true,
                    filled: true,
                    fillColor: colors.raised,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: colors.border),
                    ),
                  ),
                ),
              ),
              _buildDropdown(
                colors: colors,
                label: 'Country',
                value: _selectedCountry,
                items: _countries,
                onChanged: (v) => setState(() => _selectedCountry = v),
              ),
              _buildDropdown(
                colors: colors,
                label: 'Scheme',
                value: _selectedScheme,
                items: _schemes,
                onChanged: (v) => setState(() => _selectedScheme = v),
              ),
              _buildFilterChip(colors, 'All', 'ALL'),
              _buildFilterChip(colors, 'Companies', 'CORPORATE'),
              _buildFilterChip(colors, 'People', 'PERSON'),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filtered.isEmpty
                ? [
                    Text(
                      'No preview entities match that filter.',
                      style: TextStyle(color: colors.textMuted, fontSize: 13),
                    ),
                  ]
                : filtered.map((e) {
                    final selected = e.id == _selectedEntityId;
                    return AppBadge(
                      label:
                          '${e.kind == PreviewEntityKind.naturalPerson ? "Person" : e.jurisdiction} · ${e.displayName}',
                      quiet: !selected,
                      onTap: () => setState(() => _selectedEntityId = e.id),
                    );
                  }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required ZylvaniSemanticColors colors,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: colors.surface,
          style: TextStyle(color: colors.text, fontSize: 13),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text('$label: $item'),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    ZylvaniSemanticColors colors,
    String label,
    String value,
  ) {
    final active = _entityFilter == value;
    return AppButton(
      label: label,
      size: AppButtonSize.sm,
      variant: active ? AppButtonVariant.primary : AppButtonVariant.ghost,
      onPressed: () => setState(() => _entityFilter = value),
    );
  }

  Widget _buildDossierCard(
    ZylvaniSemanticColors colors,
    PreviewEntity entity,
  ) {
    final isPerson = entity.kind == PreviewEntityKind.naturalPerson;
    return AppSurfaceCard(
      variant: AppSurfaceCardVariant.outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppBadge(
                label: isPerson ? 'Natural Person' : 'Corporate Entity',
              ),
              AppBadge(label: entity.jurisdiction, mono: true, quiet: true),
              AppBadge(label: entity.status, quiet: true),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            entity.displayName,
            style: TextStyle(
              color: colors.text,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (entity.legalForm != null) ...[
            const SizedBox(height: 4),
            Text(
              entity.legalForm!,
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
          ],
          if (isPerson) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.raised,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                entity.privacySuppressed
                    ? 'Privacy Guardrail Active: Identity is legally suppressed (privacySuppressed=true) and every view is recorded in AccessAuditLog.'
                    : 'Privacy Guardrail Active: Public official registry role only (PII minimized, suppression hook ready, AccessAuditLog enabled).',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Official Identifiers & Source Provenance',
            style: TextStyle(
              color: colors.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ...entity.identifiers.map(
            (id) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.raised,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        AppBadge(
                          label: '${id.scheme} ${id.value}',
                          mono: true,
                        ),
                        AppBadge(label: id.licenseId, quiet: true, mono: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Source: ${id.registry} · SHA-256 ${id.assertionSha256Prefix}…',
                      style: TextStyle(color: colors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraphExplorerCard(
    ZylvaniSemanticColors colors,
    PreviewEntity entity,
  ) {
    final isPerson = entity.kind == PreviewEntityKind.naturalPerson;
    final incoming = samplePreviewEdges
        .where((e) => e.targetId == entity.id)
        .toList();
    final outgoing = samplePreviewEdges
        .where((e) => e.sourceId == entity.id)
        .toList();

    // Co-directors / shared-control entities for person-centric traversal.
    final relatedCompanyIds = outgoing.map((e) => e.targetId).toSet();
    final coConnections = <String, Set<String>>{};
    if (isPerson) {
      for (final edge in samplePreviewEdges) {
        if (relatedCompanyIds.contains(edge.targetId) &&
            edge.sourceId != entity.id) {
          (coConnections[edge.sourceId] ??= <String>{}).add(edge.targetId);
        }
      }
    }

    return AppSurfaceCard(
      variant: AppSurfaceCardVariant.outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isPerson
                    ? 'Person-Centric Transparency Graph'
                    : 'Ownership, UBO & Directorship Graph',
                style: TextStyle(
                  color: colors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const AppBadge(label: 'Interactive Preview', quiet: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap any company or person node below to traverse relationships.',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          if (!isPerson) ...[
            _buildEdgeSection(
              colors: colors,
              heading: 'Upstream Owners, Parents & UBOs (>=25%)',
              edges: incoming.where((e) => !e.isDirectorRole).toList(),
              isSourceTarget: true,
            ),
            const SizedBox(height: 14),
            _buildEdgeSection(
              colors: colors,
              heading: 'Officers & Directors (People)',
              edges: incoming.where((e) => e.isDirectorRole).toList(),
              isSourceTarget: true,
            ),
            const SizedBox(height: 14),
            _buildEdgeSection(
              colors: colors,
              heading: 'Downstream Subsidiaries & Holdings',
              edges: outgoing,
              isSourceTarget: false,
            ),
          ] else ...[
            _buildEdgeSection(
              colors: colors,
              heading: 'Companies Directed, Owned, or Controlled',
              edges: outgoing,
              isSourceTarget: false,
            ),
            const SizedBox(height: 14),
            Text(
              'Co-Directors & Shared-Control Connections',
              style: TextStyle(
                color: colors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (coConnections.isEmpty)
              Text(
                'No shared company connections in sample graph.',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              )
            else
              ...coConnections.entries.map((entry) {
                final other = _entityById(entry.key);
                final sharedNames = entry.value
                    .map((cid) => _entityById(cid).displayName)
                    .join(', ');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildNodeRow(
                    colors: colors,
                    target: other,
                    subtitle: 'Connected via: $sharedNames',
                    badgeLabel: other.kind == PreviewEntityKind.naturalPerson
                        ? 'Co-Director'
                        : 'Shared Entity',
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  Widget _buildEdgeSection({
    required ZylvaniSemanticColors colors,
    required String heading,
    required List<PreviewEdge> edges,
    required bool isSourceTarget,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: TextStyle(
            color: colors.text,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (edges.isEmpty)
          Text(
            'None recorded in sample dataset.',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          )
        else
          ...edges.map((edge) {
            final related = _entityById(
              isSourceTarget ? edge.sourceId : edge.targetId,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildNodeRow(
                colors: colors,
                target: related,
                subtitle: '${edge.stakeLabel} · Source: ${edge.sourceRegistry}',
                badgeLabel: edge.isUbo ? 'UBO >=25%' : related.jurisdiction,
              ),
            );
          }),
      ],
    );
  }

  Widget _buildNodeRow({
    required ZylvaniSemanticColors colors,
    required PreviewEntity target,
    required String subtitle,
    required String badgeLabel,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() => _selectedEntityId = target.id),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.raised,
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
                    target.displayName,
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: colors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AppBadge(label: badgeLabel, quiet: true),
          ],
        ),
      ),
    );
  }
}
