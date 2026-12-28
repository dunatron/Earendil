import 'package:earendil_client/earendil_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:zylvani_ui/zylvani_ui.dart';

import '../services/browser_file_download.dart';

/// Compact 5-tab investigator workspace for:
/// 1. PostgreSQL-backed Watchlist with editable investigator notes
/// 2. Shortest-Path Connection Finder ("How are A & B connected?")
/// 3. Live US Treasury OFAC SDN Sanctions Screening (US Public Domain)
/// 4. Live multi-jurisdiction identifier checksum validator
/// 5. AU ASIC bulk CSV importer (CC-BY-4.0 SHA-256 provenance)
class TransparencyToolsPanel extends StatefulWidget {
  const TransparencyToolsPanel({
    super.key,
    required this.client,
    required this.watchlist,
    required this.onSelectEntity,
    required this.onToggleWatch,
    required this.onUpdateWatchlistNote,
    required this.onAsicIngested,
    this.asOf,
    this.knownEntities = const [],
    this.traceFromEntityId,
    this.traceRequestSeq = 0,
  });

  final Client client;
  final List<WatchlistItemDto> watchlist;
  final ValueChanged<UuidValue> onSelectEntity;
  final ValueChanged<UuidValue> onToggleWatch;
  final Future<void> Function(UuidValue entityId, String? note)
      onUpdateWatchlistNote;
  final VoidCallback onAsicIngested;
  final DateTime? asOf;
  final List<EntitySearchResultDto> knownEntities;
  final UuidValue? traceFromEntityId;
  final int traceRequestSeq;

  @override
  State<TransparencyToolsPanel> createState() => _TransparencyToolsPanelState();
}

class _TransparencyToolsPanelState extends State<TransparencyToolsPanel> {
  int _activeTab = 0; // 0 = Watchlist, 1 = Find Connection, 2 = Sanctions Check, 3 = Verify ID, 4 = Import ASIC CSV

  // Watchlist inline note editor state
  UuidValue? _editingNoteEntityId;
  final TextEditingController _noteController = TextEditingController();
  bool _isSavingNote = false;

  // Batch Watchlist 3-list sanctions screening state
  WatchlistScreeningResultDto? _watchlistScreening;
  bool _isScreeningWatchlist = false;
  String? _watchlistScreeningError;

  // Live OFAC SDN Sanctions Check state
  final TextEditingController _sanctionsController = TextEditingController();
  SanctionsScreeningResultDto? _sanctionsResult;
  String? _sanctionsError;
  bool _isScreeningSanctions = false;
  String? _sanctionsExportFeedback;

  // Connection finder state
  List<CanonicalEntity> _pickerEntities = const [];
  UuidValue? _fromEntityId;
  UuidValue? _toEntityId;
  List<ConnectionPathDto>? _connectionPaths;
  String? _connectionError;
  bool _isTracing = false;
  bool _isLoadingPicker = false;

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
  void initState() {
    super.initState();
    _loadPickerEntities();
  }

  @override
  void didUpdateWidget(covariant TransparencyToolsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.traceRequestSeq != oldWidget.traceRequestSeq &&
        widget.traceFromEntityId != null) {
      setState(() {
        _activeTab = 1;
        _fromEntityId = widget.traceFromEntityId;
        _connectionPaths = null;
        _connectionError = null;
      });
      _loadPickerEntities();
    } else if (widget.asOf != oldWidget.asOf &&
        _activeTab == 1 &&
        _fromEntityId != null &&
        _toEntityId != null) {
      _traceConnection();
    } else if (widget.knownEntities.length != oldWidget.knownEntities.length) {
      _mergeKnownEntities();
    }
  }

  void _mergeKnownEntities() {
    final map = <UuidValue, CanonicalEntity>{
      for (final e in _pickerEntities)
        if (e.id != null) e.id!: e,
      for (final r in widget.knownEntities)
        if (r.entity.id != null) r.entity.id!: r.entity,
    };
    final list = map.values.toList()
      ..sort((a, b) => a.canonicalName.compareTo(b.canonicalName));
    if (mounted) {
      setState(() => _pickerEntities = list);
    }
  }

  Future<void> _loadPickerEntities() async {
    if (_isLoadingPicker) return;
    _isLoadingPicker = true;
    try {
      final fetched = await Future.wait([
        widget.client.transparency.searchEntities(
          query: '',
          includeLiveGleif: false,
          limit: 50,
        ),
        widget.client.transparency.searchEntities(
          query: '',
          kind: EntityKind.naturalPerson,
          includeLiveGleif: false,
          limit: 50,
        ),
      ]);
      if (!mounted) return;
      final map = <UuidValue, CanonicalEntity>{
        for (final r in widget.knownEntities)
          if (r.entity.id != null) r.entity.id!: r.entity,
        for (final batch in fetched)
          for (final r in batch)
            if (r.entity.id != null) r.entity.id!: r.entity,
      };
      final list = map.values.toList()
        ..sort((a, b) => a.canonicalName.compareTo(b.canonicalName));
      setState(() {
        _pickerEntities = list;
        _isLoadingPicker = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingPicker = false);
    }
  }

  Future<void> _traceConnection() async {
    final from = _fromEntityId;
    final to = _toEntityId;
    if (from == null || to == null || _isTracing) return;
    if (from == to) {
      setState(() {
        _connectionError = 'Select two different entities to trace a connection.';
        _connectionPaths = null;
      });
      return;
    }
    setState(() {
      _isTracing = true;
      _connectionError = null;
    });
    try {
      final paths = await widget.client.transparency.findConnectionPaths(
        fromEntityId: from,
        toEntityId: to,
        asOf: widget.asOf,
      );
      if (!mounted) return;
      setState(() {
        _connectionPaths = paths;
        _isTracing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connectionError = 'Connection trace failed: $e';
        _isTracing = false;
      });
    }
  }

  Future<void> _runPresetConnection(String nameA, String nameB) async {
    if (_pickerEntities.isEmpty) {
      await _loadPickerEntities();
    }
    CanonicalEntity? findByName(String needle) {
      final lower = needle.toLowerCase();
      for (final e in _pickerEntities) {
        if (e.canonicalName.toLowerCase().contains(lower)) return e;
      }
      return null;
    }

    var a = findByName(nameA);
    var b = findByName(nameB);
    if (a?.id == null || b?.id == null) {
      try {
        final lookups = await Future.wait([
          if (a?.id == null)
            widget.client.transparency.searchEntities(
              query: nameA,
              includeLiveGleif: false,
              limit: 5,
            )
          else
            Future.value(const <EntitySearchResultDto>[]),
          if (b?.id == null)
            widget.client.transparency.searchEntities(
              query: nameB,
              includeLiveGleif: false,
              limit: 5,
            )
          else
            Future.value(const <EntitySearchResultDto>[]),
        ]);
        final merged = <UuidValue, CanonicalEntity>{
          for (final e in _pickerEntities)
            if (e.id != null) e.id!: e,
          for (final batch in lookups)
            for (final r in batch)
              if (r.entity.id != null) r.entity.id!: r.entity,
        };
        if (mounted) {
          final sorted = merged.values.toList()
            ..sort((x, y) => x.canonicalName.compareTo(y.canonicalName));
          setState(() => _pickerEntities = sorted);
        }
        a ??= findByName(nameA);
        b ??= findByName(nameB);
      } catch (_) {}
    }
    if (a?.id == null || b?.id == null) {
      if (mounted) {
        setState(() {
          _connectionError =
              'Could not locate "$nameA" or "$nameB" in loaded entities yet.';
        });
      }
      return;
    }
    setState(() {
      _fromEntityId = a!.id;
      _toEntityId = b!.id;
      _connectionError = null;
    });
    await _traceConnection();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _sanctionsController.dispose();
    _idController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  String _countryForScheme(IdentifierScheme scheme) => switch (scheme) {
        IdentifierScheme.nzbn || IdentifierScheme.nzCompanyNumber => 'NZ',
        IdentifierScheme.auAbn || IdentifierScheme.auAcn => 'AU',
        IdentifierScheme.ukCrn => 'GB',
        IdentifierScheme.usCik || IdentifierScheme.usEin => 'US',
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
        IdentifierScheme.usCik => 'US SEC CIK (10-digit)',
        IdentifierScheme.usEin => 'US IRS EIN (XX-XXXXXXX)',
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
                    icon: Icons.route_rounded,
                    label: 'Find Connection',
                  ),
                  _tabChip(
                    colors,
                    index: 2,
                    icon: Icons.gpp_good_outlined,
                    label: 'Sanctions Check',
                  ),
                  _tabChip(
                    colors,
                    index: 3,
                    icon: Icons.verified_outlined,
                    label: 'Verify ID',
                  ),
                  _tabChip(
                    colors,
                    index: 4,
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
            _buildFindConnectionTab(colors)
          else if (_activeTab == 2)
            _buildSanctionsCheckTab(colors)
          else if (_activeTab == 3)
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

  Future<void> _screenAllWatchlist() async {
    if (_isScreeningWatchlist) return;
    setState(() {
      _isScreeningWatchlist = true;
      _watchlistScreeningError = null;
    });
    try {
      final res = await widget.client.transparency.screenWatchlist();
      if (!mounted) return;
      setState(() {
        _watchlistScreening = res;
        _isScreeningWatchlist = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _watchlistScreeningError = 'Watchlist screening failed: $e';
        _isScreeningWatchlist = false;
      });
    }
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

    final screeningByEntity = <UuidValue, WatchlistScreeningItemDto>{
      if (_watchlistScreening != null)
        for (final s in _watchlistScreening!.items) s.entityId: s,
    };
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clearColor = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final alertColor = isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${widget.watchlist.length} watched entit${widget.watchlist.length == 1 ? 'y' : 'ies'} · PostgreSQL synced',
                style: TextStyle(
                  color: colors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            InkWell(
              onTap: _isScreeningWatchlist ? null : _screenAllWatchlist,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isScreeningWatchlist)
                      SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: colors.accent,
                        ),
                      )
                    else
                      Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: colors.accent,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      _isScreeningWatchlist
                          ? 'Screening Watchlist…'
                          : 'Screen All Watched',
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
          ],
        ),
        if (_watchlistScreeningError != null) ...[
          const SizedBox(height: 8),
          Text(
            _watchlistScreeningError!,
            style: TextStyle(color: alertColor, fontSize: 12),
          ),
        ],
        if (_watchlistScreening != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: (_watchlistScreening!.flaggedCount == 0
                      ? clearColor
                      : alertColor)
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: (_watchlistScreening!.flaggedCount == 0
                        ? clearColor
                        : alertColor)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _watchlistScreening!.flaggedCount == 0
                      ? Icons.verified_user_rounded
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: _watchlistScreening!.flaggedCount == 0
                      ? clearColor
                      : alertColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _watchlistScreening!.flaggedCount == 0
                        ? '${_watchlistScreening!.clearCount}/${_watchlistScreening!.totalWatched} watched entities Clear across ${_watchlistScreening!.totalSanctionsEntries} live OFAC + UN + UK OFSI entries'
                        : '${_watchlistScreening!.flaggedCount} of ${_watchlistScreening!.totalWatched} watched entities flagged across ${_watchlistScreening!.totalSanctionsEntries} live OFAC + UN + UK OFSI entries',
                    style: TextStyle(
                      color: _watchlistScreening!.flaggedCount == 0
                          ? clearColor
                          : alertColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in widget.watchlist)
          Container(
            width: 356,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _editingNoteEntityId == item.entityId
                    ? colors.accent
                    : colors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                    if (screeningByEntity.containsKey(item.entityId)) ...[
                      Builder(
                        builder: (_) {
                          final scr = screeningByEntity[item.entityId]!;
                          final pillColor = scr.isClear ? clearColor : alertColor;
                          return Container(
                            margin: const EdgeInsets.only(right: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: pillColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: pillColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              scr.isClear
                                  ? 'Clear'
                                  : '${scr.matchCount} Match${scr.matchCount == 1 ? '' : 'es'}',
                              style: TextStyle(
                                color: pillColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    IconButton(
                      tooltip: 'Edit investigator note',
                      icon: Icon(
                        Icons.edit_note_rounded,
                        size: 18,
                        color: item.note != null && item.note!.isNotEmpty
                            ? colors.accent
                            : colors.textMuted,
                      ),
                      onPressed: () {
                        setState(() {
                          if (_editingNoteEntityId == item.entityId) {
                            _editingNoteEntityId = null;
                          } else {
                            _editingNoteEntityId = item.entityId;
                            _noteController.text = item.note ?? '';
                          }
                        });
                      },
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
                if (_editingNoteEntityId == item.entityId) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _noteController,
                          autofocus: true,
                          style: TextStyle(color: colors.text, fontSize: 12),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Add investigator note…',
                            hintStyle: TextStyle(
                              color: colors.textMuted,
                              fontSize: 12,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: colors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: colors.border),
                            ),
                          ),
                          onSubmitted: (_) => _saveWatchlistNote(item.entityId),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _isSavingNote
                            ? null
                            : () => _saveWatchlistNote(item.entityId),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _isSavingNote ? 'Saving…' : 'Save',
                            style: TextStyle(
                              color: (Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else if (item.note != null && item.note!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 13,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.note!,
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          ],
        ),
      ],
    );
  }

  Future<void> _saveWatchlistNote(UuidValue entityId) async {
    setState(() => _isSavingNote = true);
    try {
      await widget.onUpdateWatchlistNote(entityId, _noteController.text);
      if (mounted) {
        setState(() {
          _editingNoteEntityId = null;
          _isSavingNote = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isSavingNote = false);
    }
  }

  Future<void> _runAdHocSanctionsCheck([String? preset]) async {
    final query = (preset ?? _sanctionsController.text).trim();
    if (preset != null) {
      _sanctionsController.text = preset;
    }
    if (query.length < 3) {
      setState(() {
        _sanctionsError = 'Enter at least 3 characters to screen against OFAC SDN.';
      });
      return;
    }
    setState(() {
      _isScreeningSanctions = true;
      _sanctionsError = null;
    });
    try {
      final result = await widget.client.transparency.screenAdHocName(
        queryName: query,
      );
      if (!mounted) return;
      setState(() {
        _sanctionsResult = result;
        _isScreeningSanctions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sanctionsError = 'OFAC SDN screening failed: $e';
        _isScreeningSanctions = false;
      });
    }
  }

  void _exportSanctionsReportJson(SanctionsScreeningResultDto result) {
    final payload = const JsonEncoder.withIndent('  ').convert({
      'query': result.queryLabel,
      'checkedAt': result.checkedAt.toUtc().toIso8601String(),
      'isClear': result.isClear,
      'screenedEntitiesCount': result.screenedEntitiesCount,
      'totalListEntries': result.totalSdnEntries,
      'sourcesSummary': result.sourcesSummary,
      'listSha256': result.listSha256,
      'licenseId': result.licenseId,
      'matchCount': result.matches.length,
      'matches': [
        for (final m in result.matches)
          {
            'sourceList': m.sourceList ?? 'US OFAC SDN',
            'uid': m.sdnUid,
            'name': m.sdnName,
            'type': m.sdnType,
            'program': m.program,
            'matchType': m.matchType,
            'confidence': m.confidence,
            'matchedEntityName': m.matchedEntityName,
            if (m.remarks != null) 'remarks': m.remarks,
          },
      ],
    });
    final slug = result.queryLabel
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final filename = 'sanctions-report-${slug.isEmpty ? 'query' : slug}.json';
    final downloaded = downloadTextFile(
      filename: filename,
      content: payload,
      mimeType: 'application/json;charset=utf-8',
    );
    setState(() {
      _sanctionsExportFeedback = downloaded ? 'Report saved' : 'Exported';
    });
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _sanctionsExportFeedback = null);
    });
  }

  Widget _buildSanctionsCheckTab(ZylvaniSemanticColors colors) {
    final result = _sanctionsResult;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dangerTint = isDark ? const Color(0xFFF87171) : const Color(0xFFB91C1C);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Screen any company or natural-person name live against three official sanctions lists in one pass: US Treasury OFAC SDN, UN Security Council Consolidated, and UK HM Treasury OFSI / FCDO (SHA-256 verified, 24h in-memory indexes).',
          style: TextStyle(color: colors.textMuted, fontSize: 12.5, height: 1.4),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Try live examples:',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            for (final sample in const [
              ('Apple Inc. (Clear)', 'Apple Inc.'),
              ('SBERBANK (OFAC + UK)', 'SBERBANK'),
              ('Butembo Airlines (UN + OFAC)', 'Butembo Airlines'),
              ('PDVSA (OFAC)', 'PDVSA'),
            ])
              InkWell(
                onTap: _isScreeningSanctions
                    ? null
                    : () => _runAdHocSanctionsCheck(sample.$2),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    sample.$1,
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
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _sanctionsController,
                style: TextStyle(color: colors.text, fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Enter company or person name (e.g. SBERBANK, Butembo Airlines, Apple Inc.)',
                  hintStyle: TextStyle(color: colors.textMuted, fontSize: 12.5),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  filled: true,
                  fillColor: colors.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
                onSubmitted: (_) => _runAdHocSanctionsCheck(),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: _isScreeningSanctions ? null : () => _runAdHocSanctionsCheck(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isScreeningSanctions)
                      SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: (Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white),
                        ),
                      )
                    else
                      Icon(
                        Icons.gpp_good_outlined,
                        size: 15,
                        color: (Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white),
                      ),
                    const SizedBox(width: 6),
                    Text(
                      _isScreeningSanctions ? 'Screening…' : 'Screen OFAC + UN + UK OFSI',
                      style: TextStyle(
                        color: (Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_sanctionsError != null) ...[
          const SizedBox(height: 10),
          Text(
            _sanctionsError!,
            style: TextStyle(color: dangerTint, fontSize: 12),
          ),
        ],
        if (result != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (result.isClear ? colors.success : dangerTint)
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: (result.isClear ? colors.success : dangerTint)
                    .withValues(alpha: 0.50),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          result.isClear
                              ? Icons.verified_user_rounded
                              : Icons.warning_amber_rounded,
                          size: 17,
                          color: result.isClear ? colors.success : dangerTint,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            result.isClear
                                ? 'OFAC + UN + UK OFSI: Clear for "${result.queryLabel}"'
                                : 'OFAC + UN + UK OFSI: ${result.matches.length} match${result.matches.length == 1 ? '' : 'es'} for "${result.queryLabel}"',
                            style: TextStyle(
                              color: result.isClear ? colors.success : dangerTint,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => _exportSanctionsReportJson(result),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _sanctionsExportFeedback != null
                                ? colors.success
                                : colors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _sanctionsExportFeedback != null
                                  ? Icons.check_rounded
                                  : Icons.download_rounded,
                              size: 13,
                              color: _sanctionsExportFeedback != null
                                  ? colors.success
                                  : colors.text,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _sanctionsExportFeedback ?? 'Export Report (JSON)',
                              style: TextStyle(
                                color: _sanctionsExportFeedback != null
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
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.sourcesSummary ?? 'Screened against ${result.totalSdnEntries} live entries'} · ${result.licenseId} · SHA-256: ${result.listSha256.length > 22 ? result.listSha256.substring(0, 22) : result.listSha256}…',
                  style: TextStyle(color: colors.textMuted, fontSize: 11.5),
                ),
                if (result.matches.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  for (final m in result.matches.take(9))
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                m.sdnName,
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: (m.sourceList == 'UN Consolidated'
                                          ? colors.accent
                                          : (m.sourceList == 'UK OFSI'
                                              ? (Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF59E0B) : const Color(0xFFB45309))
                                              : dangerTint))
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  m.sourceList ?? 'US OFAC SDN',
                                  style: TextStyle(
                                    color: m.sourceList == 'UN Consolidated'
                                        ? colors.accent
                                        : (m.sourceList == 'UK OFSI'
                                            ? (Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF59E0B) : const Color(0xFFB45309))
                                            : dangerTint),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: dangerTint.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'UID ${m.sdnUid} · ${m.sdnType.toUpperCase()} · ${(m.confidence * 100).round()}%',
                                  style: TextStyle(
                                    color: dangerTint,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Program: ${m.program} · Match: ${m.matchType}',
                            style: TextStyle(
                              color: colors.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (m.remarks != null && m.remarks!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              m.remarks!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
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
                foregroundColor: colors.bg,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
              icon: _isValidating
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.bg,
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
                foregroundColor: colors.bg,
              ),
              icon: _isIngesting
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.bg,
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
                            i < summary.importedEntityNames.length
                                ? summary.importedEntityNames[i]
                                : 'Open Imported Entity #${i + 1}',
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

  Widget _buildFindConnectionTab(ZylvaniSemanticColors colors) {
    final entities = _pickerEntities;
    final fromValue = entities.any((e) => e.id == _fromEntityId)
        ? _fromEntityId
        : null;
    final toValue =
        entities.any((e) => e.id == _toEntityId) ? _toEntityId : null;
    final asOfLabel = widget.asOf == null
        ? 'Current (Active)'
        : '${widget.asOf!.year}-${widget.asOf!.month.toString().padLeft(2, '0')}-${widget.asOf!.day.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Trace shortest corporate & people ownership/directorship paths between any two entities.',
              style: TextStyle(color: colors.textMuted, fontSize: 12),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.accent.withValues(alpha: 0.45)),
              ),
              child: Text(
                'As-of: $asOfLabel',
                style: TextStyle(
                  color: colors.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Presets:',
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            ActionChip(
              label: Text(
                'Claire Bennett ↔ Marcus Reid',
                style: TextStyle(color: colors.text, fontSize: 11),
              ),
              backgroundColor: colors.bg,
              side: BorderSide(color: colors.border),
              onPressed: () =>
                  _runPresetConnection('Claire Bennett', 'Marcus Reid'),
            ),
            ActionChip(
              label: Text(
                'Arthur Vance ↔ Southern Cross Infrastructure Holdings plc',
                style: TextStyle(color: colors.text, fontSize: 11),
              ),
              backgroundColor: colors.bg,
              side: BorderSide(color: colors.border),
              onPressed: () => _runPresetConnection(
                'Arthur Vance',
                'Southern Cross Infrastructure Holdings plc',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final pickerA = _entityPickerDropdown(
              colors,
              label: 'Entity A (Start)',
              value: fromValue,
              entities: entities,
              onChanged: (v) => setState(() => _fromEntityId = v),
            );
            final pickerB = _entityPickerDropdown(
              colors,
              label: 'Entity B (Target)',
              value: toValue,
              entities: entities,
              onChanged: (v) => setState(() => _toEntityId = v),
            );
            final traceBtn = ElevatedButton.icon(
              onPressed: (_isTracing || fromValue == null || toValue == null)
                  ? null
                  : _traceConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.bg,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: _isTracing
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.bg,
                      ),
                    )
                  : const Icon(Icons.route_rounded, size: 16),
              label: const Text(
                'Trace Path',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: pickerA),
                  const SizedBox(width: 10),
                  Expanded(child: pickerB),
                  const SizedBox(width: 10),
                  traceBtn,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                pickerA,
                const SizedBox(height: 8),
                pickerB,
                const SizedBox(height: 8),
                traceBtn,
              ],
            );
          },
        ),
        if (_connectionError != null) ...[
          const SizedBox(height: 10),
          Text(
            _connectionError!,
            style: TextStyle(color: colors.error, fontSize: 12),
          ),
        ],
        if (_connectionPaths != null) ...[
          const SizedBox(height: 14),
          if (_connectionPaths!.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                'No active connection path found within 6 hops as of $asOfLabel.',
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var pIdx = 0; pIdx < _connectionPaths!.length; pIdx++)
                  _buildConnectionPathCard(
                    colors,
                    index: pIdx,
                    path: _connectionPaths![pIdx],
                  ),
              ],
            ),
        ],
      ],
    );
  }

  Widget _entityPickerDropdown(
    ZylvaniSemanticColors colors, {
    required String label,
    required UuidValue? value,
    required List<CanonicalEntity> entities,
    required ValueChanged<UuidValue?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<UuidValue>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: colors.surface,
          style: TextStyle(color: colors.text, fontSize: 12.5),
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.bg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
          hint: Text(
            'Select company or person…',
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
          items: entities
              .where((e) => e.id != null)
              .map(
                (e) => DropdownMenuItem<UuidValue>(
                  value: e.id,
                  child: Text(
                    '${e.entityKind == EntityKind.naturalPerson ? '👤 ' : '🏢 '}${e.canonicalName} (${e.primaryJurisdiction})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildConnectionPathCard(
    ZylvaniSemanticColors colors, {
    required int index,
    required ConnectionPathDto path,
  }) {
    return Container(
      margin: EdgeInsets.only(top: index == 0 ? 0 : 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: index == 0
              ? colors.accent.withValues(alpha: 0.55)
              : colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  index == 0
                      ? 'SHORTEST PATH · ${path.hopCount} ${path.hopCount == 1 ? 'HOP' : 'HOPS'}'
                      : 'ALT PATH #${index + 1} · ${path.hopCount} HOPS',
                  style: TextStyle(
                    color: colors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Click any node to open its dossier',
                style: TextStyle(color: colors.textMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < path.hops.length; i++) ...[
                if (i == 0)
                  _hopNodeChip(
                    colors,
                    entityId: path.hops[i].fromEntityId,
                    name: path.hops[i].fromEntityName,
                    kind: path.hops[i].fromEntityKind,
                  ),
                _hopArrowPill(colors, path.hops[i]),
                _hopNodeChip(
                  colors,
                  entityId: path.hops[i].toEntityId,
                  name: path.hops[i].toEntityName,
                  kind: path.hops[i].toEntityKind,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _hopNodeChip(
    ZylvaniSemanticColors colors, {
    required UuidValue entityId,
    required String name,
    required EntityKind kind,
  }) {
    final isPerson = kind == EntityKind.naturalPerson;
    return InkWell(
      onTap: () => widget.onSelectEntity(entityId),
      borderRadius: BorderRadius.circular(isPerson ? 999 : 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(isPerson ? 999 : 8),
          border: Border.all(
            color: isPerson ? colors.accent.withValues(alpha: 0.6) : colors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPerson ? Icons.person_outline_rounded : Icons.apartment_rounded,
              size: 14,
              color: isPerson ? colors.accent : colors.textMuted,
            ),
            const SizedBox(width: 5),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hopArrowPill(ZylvaniSemanticColors colors, ConnectionHopDto hop) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hop.isForward
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            size: 13,
            color: colors.accent,
          ),
          const SizedBox(width: 4),
          Text(
            hop.relationshipLabel,
            style: TextStyle(
              color: colors.accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
