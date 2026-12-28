import 'package:earendil_client/earendil_client.dart';

/// Pure-Dart RFC-4180 CSV exporter for the currently visible Earendil
/// corporate ownership & officer graph.
abstract final class GraphCsvExporter {
  static const List<String> headers = [
    'edge_type',
    'source_name',
    'source_country',
    'source_identifier',
    'target_name',
    'target_country',
    'target_identifier',
    'ownership_pct',
    'role',
    'effective_from',
    'effective_to',
    'source_license',
  ];

  /// Builds an RFC-4180 CSV document for [visibleEdges] using [graph]'s nodes
  /// and verified identifiers.
  static String exportCsv({
    required OwnershipGraphDto graph,
    required List<OwnershipEdge> visibleEdges,
  }) {
    final nodeById = <UuidValue, CanonicalEntity>{
      for (final n in graph.nodes)
        if (n.id != null) n.id!: n,
    };
    final focusId = graph.focusEntity.id;
    if (focusId != null && !nodeById.containsKey(focusId)) {
      nodeById[focusId] = graph.focusEntity;
    }

    final primaryIdByEntity = <UuidValue, String>{};
    for (final id in graph.identifiers) {
      primaryIdByEntity.putIfAbsent(
        id.entityId,
        () => '${id.scheme.name.toUpperCase()}:${id.value}',
      );
    }

    final licenseLabel = graph.isSandboxData
        ? 'SANDBOX-MOCK'
        : (graph.provenanceRegistries.isNotEmpty
            ? graph.provenanceRegistries.join(' | ')
            : 'PUBLIC-OPEN-DATA');

    final buf = StringBuffer();
    buf.writeln(headers.join(','));

    if (visibleEdges.isEmpty) {
      // Emit focus node row so empty/isolated graphs still produce a valid CSV.
      final focus = graph.focusEntity;
      buf.writeln(
        _encodeRow([
          'focus_node',
          focus.canonicalName,
          focus.primaryJurisdiction,
          focus.id != null ? (primaryIdByEntity[focus.id!] ?? '') : '',
          '',
          '',
          '',
          '',
          focus.legalForm ?? '',
          '',
          '',
          licenseLabel,
        ]),
      );
      return buf.toString();
    }

    for (final edge in visibleEdges) {
      final src = nodeById[edge.sourceEntityId];
      final dst = nodeById[edge.targetEntityId];
      buf.writeln(
        _encodeRow([
          edge.relationshipType.name,
          src?.canonicalName ?? edge.sourceEntityId.toString(),
          src?.primaryJurisdiction ?? '',
          primaryIdByEntity[edge.sourceEntityId] ?? '',
          dst?.canonicalName ?? edge.targetEntityId.toString(),
          dst?.primaryJurisdiction ?? '',
          primaryIdByEntity[edge.targetEntityId] ?? '',
          _formatOwnershipPct(edge),
          edge.controlBasis ?? '',
          _formatDate(edge.validFrom),
          _formatDate(edge.validTo),
          licenseLabel,
        ]),
      );
    }

    return buf.toString();
  }

  /// Generates a clean, filesystem-safe CSV filename for the focused entity.
  static String suggestedFilename(String entityName) {
    final slug = entityName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final safe = slug.isEmpty ? 'earendil-graph' : slug;
    return '$safe-ownership-graph.csv';
  }

  static String _formatOwnershipPct(OwnershipEdge edge) {
    final min = edge.sharePctMin ?? edge.votingPctMin;
    final max = edge.sharePctMax ?? edge.votingPctMax;
    if (min == null && max == null) return '';
    if (min != null && max != null && (min - max).abs() > 0.01) {
      return '${_fmtNum(min)}%-${_fmtNum(max)}%';
    }
    final v = max ?? min!;
    return '${_fmtNum(v)}%';
  }

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  static String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final utc = dt.toUtc();
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '${utc.year}-$m-$d';
  }

  static String _encodeRow(List<String> fields) =>
      fields.map(_escapeCsvField).join(',');

  static String _escapeCsvField(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
