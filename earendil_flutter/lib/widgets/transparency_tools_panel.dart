import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

/// Compact 3-tab utility workspace for:
/// 1. PostgreSQL-backed Watchlist (tracked companies & people)
/// 2. Live multi-jurisdiction identifier checksum validator
/// 3. AU ASIC bulk CSV importer (CC-BY-4.0 SHA-256 provenance)
class TransparencyToolsPanel extends StatefulWidget {
  const TransparencyToolsPanel({
    super.key,
    required this.client,
    required this.watchlist,
    required this.onSelectEntity,
    required this.onToggleWatch,
    required this.onAsicIngested,
  });

  final Client client;
  final List<WatchlistItemDto> watchlist;
  final ValueChanged<UuidValue> onSelectEntity;
  final ValueChanged<UuidValue> onToggleWatch;
  final VoidCallback onAsicIngested;

  @override
  State<TransparencyToolsPanel> createState() => _TransparencyToolsPanelState();
}

class _TransparencyToolsPanelState extends State<TransparencyToolsPanel> {
  int _activeTab = 0; // 0 = Watchlist, 1 = Verify ID, 2 = Import ASIC CSV

  // Identifier validator state
  IdentifierScheme _scheme = IdentifierScheme.nzbn;
  final TextEditingController _idController = TextEditingController();
  NormalizedIdentifierDto? _validationResult;
  bool _isValidating = false;

  // ASIC CSV importer state
  final TextEditingController _csvController = TextEditingController();
  AsicIngestSummaryDto? _ingestSummary;
  String? _ingestError;
  bool _isIngesting = false;

  static const String _sampleAsicCsv =
      'Company Name,ACN,Type,Class,Status,Date of Registration\n'
      '"TASMAN RENEWABLE ENERGY PTY LTD",004085616,APTY,LMSH,REGD,14/05/2018\n'
      '"CORAL SEA MARITIME HOLDINGS PTY LTD",123123124,APUB,LMSH,REGD,03/11/2015\n'
      '"PACIFIC QUANTUM SYSTEMS PTY LTD",641208817,APTY,LMSH,REGD,22/08/2021\n'
      '"INVALID CHECKSUM TEST PTY LTD",123123125,APTY,LMSH,REGD,01/01/2023';

  @override
  void dispose() {
    _idController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  String _countryForScheme(IdentifierScheme scheme) => switch (scheme) {
        IdentifierScheme.nzbn || IdentifierScheme.nzCompanyNumber => 'NZ',
        IdentifierScheme.auAbn || IdentifierScheme.auAcn => 'AU',
        IdentifierScheme.ukCrn => 'GB',
        IdentifierScheme.gleifLei => 'GLOBAL',
        IdentifierScheme.other => 'GLOBAL',
      };

  String _schemeLabel(IdentifierScheme s) => switch (s) {
        IdentifierScheme.nzbn => 'NZBN (13-digit GS1)',
        IdentifierScheme.nzCompanyNumber => 'NZ Company Number',
        IdentifierScheme.auAbn => 'AU ABN (ATO mod-89)',
        IdentifierScheme.auAcn => 'AU ACN (ASIC mod-10)',
        IdentifierScheme.gleifLei => 'GLEIF LEI (ISO 17442)',
        IdentifierScheme.ukCrn => 'UK CRN (8-char)',
        IdentifierScheme.other => 'Other',
      };

  Future<void> _validateIdentifier([
    IdentifierScheme? overrideScheme,
    String? overrideValue,
  ]) async {
    final scheme = overrideScheme ?? _scheme;
    final value = (overrideValue ?? _idController.text).trim();
    if (overrideScheme != null) {
      setState(() => _scheme = overrideScheme);
    }
    if (overrideValue != null) {
      _idController.text = overrideValue;
    }
    if (value.isEmpty) return;

    setState(() => _isValidating = true);
    try {
      final res = await widget.client.transparency.normalizeIdentifier(
        country: _countryForScheme(scheme),
        scheme: scheme,
        value: value,
      );
      if (!mounted) return;
      setState(() {
        _validationResult = res;
        _isValidating = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isValidating = false);
    }
  }

  Future<void> _ingestCsv() async {
    final text = _csvController.text.trim();
    if (text.isEmpty || _isIngesting) return;
    setState(() {
      _isIngesting = true;
      _ingestError = null;
      _ingestSummary = null;
    });
    try {
      final summary = await widget.client.transparency.ingestAuAsicCsv(
        csvContent: text,
      );
      if (!mounted) return;
      setState(() {
        _ingestSummary = summary;
        _isIngesting = false;
      });
      widget.onAsicIngested();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ingestError = 'ASIC CSV ingest failed: $e';
        _isIngesting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ZylvaniTheme.of(context).colors;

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
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.handyman_outlined, size: 17, color: colors.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Investigator Tools',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _tabChip(
                    colors,
                    index: 0,
                    icon: Icons.bookmark_outline_rounded,
                    label: 'Watchlist (${widget.watchlist.length})',
                  ),
                  _tabChip(
                    colors,
                    index: 1,
                    icon: Icons.verified_outlined,
                    label: 'Verify ID',
                  ),
                  _tabChip(
                    colors,
                    index: 2,
                    icon: Icons.upload_file_outlined,
                    label: 'Import AU ASIC CSV',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_activeTab == 0)
            _buildWatchlistTab(colors)
          else if (_activeTab == 1)
            _buildVerifyIdTab(colors)
          else
            _buildAsicCsvTab(colors),
        ],
      ),
    );
  }

  Widget _tabChip(
    ZylvaniSemanticColors colors, {
    required int index,
    required IconData icon,
    required String label,
  }) {
    final selected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.accent.withValues(alpha: 0.16) : colors.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? colors.accent : colors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? colors.accent : colors.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWatchlistTab(ZylvaniSemanticColors colors) {
    if (widget.watchlist.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.border),
        ),
        child: Text(
          'No companies or people on your watchlist yet. Click "Watch" on any dossier header to track registry assertions and jump back in one click.',
          style: TextStyle(color: colors.textMuted, fontSize: 12.5, height: 1.4),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final item in widget.watchlist)
          Container(
            width: 340,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  item.entityKind == EntityKind.naturalPerson
                      ? Icons.person_outline_rounded
                      : Icons.apartment_rounded,
                  size: 18,
                  color: colors.accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => widget.onSelectEntity(item.entityId),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.canonicalName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.primaryJurisdiction}'
                          '${item.primaryIdentifier != null ? " · ${item.primaryIdentifier}" : ""}'
                          ' · ${item.currentAssertionCount} assertion${item.currentAssertionCount == 1 ? "" : "s"}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove from watchlist',
                  icon: Icon(
                    Icons.bookmark_remove_outlined,
                    size: 17,
                    color: colors.textMuted,
                  ),
                  onPressed: () => widget.onToggleWatch(item.entityId),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildVerifyIdTab(ZylvaniSemanticColors colors) {
    final res = _validationResult;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<IdentifierScheme>(
                initialValue: _scheme,
                dropdownColor: colors.surface,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
                style: TextStyle(color: colors.text, fontSize: 12.5),
                items: [
                  IdentifierScheme.nzbn,
                  IdentifierScheme.nzCompanyNumber,
                  IdentifierScheme.auAbn,
                  IdentifierScheme.auAcn,
                  IdentifierScheme.gleifLei,
                  IdentifierScheme.ukCrn,
                ]
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(_schemeLabel(s)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _scheme = v);
                },
              ),
            ),
            SizedBox(
              width: 280,
              child: TextField(
                controller: _idController,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 13,
                  fontFamily: 'monospace',
                ),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Enter registry identifier…',
                  hintStyle: TextStyle(color: colors.textMuted, fontSize: 12.5),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
                onSubmitted: (_) => _validateIdentifier(),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _isValidating ? null : () => _validateIdentifier(),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
              icon: _isValidating
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.verified_outlined, size: 15),
              label: const Text(
                'Verify Checksum',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _quickTestChip(
              colors,
              'Valid NZBN',
              () => _validateIdentifier(IdentifierScheme.nzbn, '9429050112340'),
            ),
            _quickTestChip(
              colors,
              'Valid AU ABN',
              () => _validateIdentifier(IdentifierScheme.auAbn, '18 641 208 817'),
            ),
            _quickTestChip(
              colors,
              'Valid GLEIF LEI',
              () => _validateIdentifier(
                IdentifierScheme.gleifLei,
                '549300NCQQ9E4O5JX172',
              ),
            ),
            _quickTestChip(
              colors,
              'Invalid AU ACN',
              () => _validateIdentifier(IdentifierScheme.auAcn, '123 123 125'),
            ),
          ],
        ),
        if (res != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (res.isValid ? colors.success : colors.error)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: (res.isValid ? colors.success : colors.error)
                    .withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  res.isValid
                      ? Icons.check_circle_outline_rounded
                      : Icons.error_outline_rounded,
                  size: 16,
                  color: res.isValid ? colors.success : colors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    res.isValid
                        ? 'VALID · Normalized: ${res.country}:${res.normalizedValue}'
                        : 'INVALID · ${res.validationMessage ?? "Checksum failed"}',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _quickTestChip(
    ZylvaniSemanticColors colors,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: colors.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildAsicCsvTab(ZylvaniSemanticColors colors) {
    final summary = _ingestSummary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Paste rows from the official Australian Securities & Investments Commission (ASIC) Company Dataset CSV (CC-BY-4.0). Each ACN is checksum-verified and persisted with a SHA-256 source assertion.',
          style: TextStyle(color: colors.textMuted, fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _csvController,
          maxLines: 5,
          style: TextStyle(
            color: colors.text,
            fontSize: 12,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            hintText:
                'Company Name,ACN,Type,Class,Status,Date of Registration\n"EXAMPLE PTY LTD",004085616,APTY,LMSH,REGD,14/05/2018',
            hintStyle: TextStyle(color: colors.textMuted, fontSize: 11.5),
            filled: true,
            fillColor: colors.bg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _csvController.text = _sampleAsicCsv;
                  _ingestError = null;
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.text,
                side: BorderSide(color: colors.border),
              ),
              icon: const Icon(Icons.auto_fix_high_outlined, size: 15),
              label: const Text(
                'Load Sample ASIC Rows',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _isIngesting ? null : _ingestCsv,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: Colors.white,
              ),
              icon: _isIngesting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.cloud_upload_outlined, size: 15),
              label: const Text(
                'Ingest CSV',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        if (_ingestError != null) ...[
          const SizedBox(height: 10),
          Text(
            _ingestError!,
            style: TextStyle(color: colors.error, fontSize: 12),
          ),
        ],
        if (summary != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.success.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ingested ${summary.ingestedCount} valid AU ASIC companies (${summary.skippedInvalidCount} invalid ACN skipped) · License: ${summary.licenseId} · SHA-256: ${summary.payloadSha256.substring(0, 14)}…',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (summary.entityIds.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < summary.entityIds.length; i++)
                        ActionChip(
                          label: Text(
                            'Open Imported Entity #${i + 1}',
                            style: TextStyle(color: colors.accent, fontSize: 11),
                          ),
                          backgroundColor: colors.bg,
                          side: BorderSide(color: colors.border),
                          onPressed: () =>
                              widget.onSelectEntity(summary.entityIds[i]),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
