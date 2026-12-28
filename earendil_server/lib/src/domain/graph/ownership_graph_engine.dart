/// Pure Dart bitemporal corporate & people transparency graph engine.
///
/// Supports both:
/// 1. Company-centric traversal: multi-path effective ownership, min/max
///    percentage interval propagation (e.g. UK PSC bands), cycle detection,
///    >=25% UBO flagging, and officer/director discovery.
/// 2. Person-centric traversal: all companies a natural person directs, owns,
///    or controls (direct & indirect), plus co-director / shared-control links,
///    respecting legal privacy suppression flags.
library;

import 'dart:math' as math;

enum GraphEntityKind { corporate, naturalPerson, trust, unknown }

enum GraphRelationshipType {
  shareholding,
  votingRights,
  controlRight,
  parentConsolidating,
  ultimateParent,
  officerDirector,
}

class GraphNode {
  const GraphNode({
    required this.id,
    required this.name,
    required this.kind,
    required this.jurisdiction,
    this.privacySuppressed = false,
  });

  final String id;
  final String name;
  final GraphEntityKind kind;
  final String jurisdiction;
  final bool privacySuppressed;

  String get displayName => privacySuppressed ? '[Suppressed]' : name;
}

class GraphEdge {
  const GraphEdge({
    required this.sourceId,
    required this.targetId,
    required this.type,
    this.sharePctMin,
    this.sharePctMax,
    this.votingPctMin,
    this.votingPctMax,
    this.controlBasis,
    this.validFrom,
    this.validTo,
    this.sourceAssertionId,
  });

  /// Owner, parent, or officer/director entity ID.
  final String sourceId;

  /// Owned, subsidiary, or governed company entity ID.
  final String targetId;
  final GraphRelationshipType type;
  final double? sharePctMin;
  final double? sharePctMax;
  final double? votingPctMin;
  final double? votingPctMax;
  final String? controlBasis;
  final DateTime? validFrom;
  final DateTime? validTo;
  final String? sourceAssertionId;

  bool isActiveAt(DateTime? asOf) {
    if (asOf == null) return validTo == null;
    if (validFrom != null && asOf.isBefore(validFrom!)) return false;
    if (validTo != null && !asOf.isBefore(validTo!)) return false;
    return true;
  }

  bool get isOwnershipEdge => switch (type) {
    GraphRelationshipType.shareholding ||
    GraphRelationshipType.votingRights ||
    GraphRelationshipType.controlRight ||
    GraphRelationshipType.parentConsolidating ||
    GraphRelationshipType.ultimateParent => true,
    GraphRelationshipType.officerDirector => false,
  };

  /// Effective lower bound percentage for ownership propagation.
  double get effectiveMinPct {
    final minVal = sharePctMin ?? votingPctMin;
    if (minVal != null) return minVal.clamp(0.0, 100.0);
    // Consolidating parent without explicit percentage implies majority control (>50%).
    if (type == GraphRelationshipType.parentConsolidating ||
        type == GraphRelationshipType.ultimateParent) {
      return 50.01;
    }
    return 0.0;
  }

  /// Effective upper bound percentage for ownership propagation.
  double get effectiveMaxPct {
    final maxVal = sharePctMax ?? sharePctMin ?? votingPctMax ?? votingPctMin;
    if (maxVal != null) return maxVal.clamp(0.0, 100.0);
    if (type == GraphRelationshipType.parentConsolidating ||
        type == GraphRelationshipType.ultimateParent) {
      return 100.0;
    }
    return 0.0;
  }
}

class EffectiveOwnershipStake {
  const EffectiveOwnershipStake({
    required this.ownerId,
    required this.ownerName,
    required this.ownerKind,
    required this.effectiveMinPct,
    required this.effectiveMaxPct,
    required this.paths,
    required this.isUbo,
    required this.isConfirmedUbo,
    required this.isTerminalOwner,
  });

  final String ownerId;
  final String ownerName;
  final GraphEntityKind ownerKind;
  final double effectiveMinPct;
  final double effectiveMaxPct;
  final List<List<String>> paths;

  /// True if the upper bound meets or exceeds the UBO threshold (default 25%).
  final bool isUbo;

  /// True if even the lower bound meets or exceeds the UBO threshold.
  final bool isConfirmedUbo;

  /// True if this owner has no further upstream ownership edges in the graph.
  final bool isTerminalOwner;
}

class OfficerAppointment {
  const OfficerAppointment({
    required this.officerId,
    required this.officerName,
    required this.officerKind,
    required this.companyId,
    required this.companyName,
    this.roleBasis,
  });

  final String officerId;
  final String officerName;
  final GraphEntityKind officerKind;
  final String companyId;
  final String companyName;
  final String? roleBasis;
}

class CompanyOwnershipAnalysis {
  const CompanyOwnershipAnalysis({
    required this.targetEntityId,
    required this.stakes,
    required this.ubos,
    required this.officers,
    required this.detectedCycles,
  });

  final String targetEntityId;
  final List<EffectiveOwnershipStake> stakes;
  final List<EffectiveOwnershipStake> ubos;
  final List<OfficerAppointment> officers;
  final List<List<String>> detectedCycles;
}

class PersonCompanyLink {
  const PersonCompanyLink({
    required this.companyId,
    required this.companyName,
    required this.jurisdiction,
    required this.isDirectorOrOfficer,
    required this.effectiveMinPct,
    required this.effectiveMaxPct,
    required this.isUbo,
    required this.paths,
    this.roleLabel,
    this.roleDetail,
  });

  final String companyId;
  final String companyName;
  final String jurisdiction;
  final bool isDirectorOrOfficer;
  final double effectiveMinPct;
  final double effectiveMaxPct;
  final bool isUbo;
  final List<List<String>> paths;
  final String? roleLabel;
  final String? roleDetail;
}

class SharedConnection {
  const SharedConnection({
    required this.otherEntityId,
    required this.otherEntityName,
    required this.otherEntityKind,
    required this.sharedCompanyIds,
    this.connectionLabel,
  });

  final String otherEntityId;
  final String otherEntityName;
  final GraphEntityKind otherEntityKind;
  final List<String> sharedCompanyIds;
  final String? connectionLabel;
}

class PersonNetworkAnalysis {
  const PersonNetworkAnalysis({
    required this.personEntityId,
    required this.personDisplayName,
    required this.privacySuppressed,
    required this.companies,
    required this.sharedConnections,
    required this.detectedCycles,
  });

  final String personEntityId;
  final String personDisplayName;
  final bool privacySuppressed;
  final List<PersonCompanyLink> companies;
  final List<SharedConnection> sharedConnections;
  final List<List<String>> detectedCycles;
}

class OwnershipDiffEntry {
  const OwnershipDiffEntry({
    required this.entityId,
    required this.entityName,
    required this.entityKind,
    this.previousMinPct,
    this.previousMaxPct,
    this.currentMinPct,
    this.currentMaxPct,
    this.roleBasis,
    required this.changeSummary,
  });

  final String entityId;
  final String entityName;
  final GraphEntityKind entityKind;
  final double? previousMinPct;
  final double? previousMaxPct;
  final double? currentMinPct;
  final double? currentMaxPct;
  final String? roleBasis;
  final String changeSummary;
}

class OwnershipDiffAnalysis {
  const OwnershipDiffAnalysis({
    required this.targetEntityId,
    required this.targetEntityName,
    required this.fromDate,
    required this.toDate,
    required this.addedOwners,
    required this.removedOwners,
    required this.changedStakes,
    required this.addedOfficers,
    required this.removedOfficers,
  });

  final String targetEntityId;
  final String targetEntityName;
  final DateTime fromDate;
  final DateTime toDate;
  final List<OwnershipDiffEntry> addedOwners;
  final List<OwnershipDiffEntry> removedOwners;
  final List<OwnershipDiffEntry> changedStakes;
  final List<OwnershipDiffEntry> addedOfficers;
  final List<OwnershipDiffEntry> removedOfficers;

  bool get hasChanges =>
      addedOwners.isNotEmpty ||
      removedOwners.isNotEmpty ||
      changedStakes.isNotEmpty ||
      addedOfficers.isNotEmpty ||
      removedOfficers.isNotEmpty;
}


class ConnectionHop {
  const ConnectionHop({
    required this.fromEntityId,
    required this.fromEntityName,
    required this.fromEntityKind,
    required this.toEntityId,
    required this.toEntityName,
    required this.toEntityKind,
    required this.edgeSourceId,
    required this.edgeTargetId,
    required this.isForward,
    required this.relationshipType,
    required this.relationshipLabel,
    this.sharePctMin,
    this.sharePctMax,
    this.controlBasis,
  });

  final String fromEntityId;
  final String fromEntityName;
  final GraphEntityKind fromEntityKind;
  final String toEntityId;
  final String toEntityName;
  final GraphEntityKind toEntityKind;
  final String edgeSourceId;
  final String edgeTargetId;

  /// True when the traversal walks along `edge.sourceId -> edge.targetId`,
  /// false when walking in reverse (`edge.targetId -> edge.sourceId`).
  final bool isForward;
  final GraphRelationshipType relationshipType;
  final String relationshipLabel;
  final double? sharePctMin;
  final double? sharePctMax;
  final String? controlBasis;
}

class ConnectionPath {
  const ConnectionPath({
    required this.fromEntityId,
    required this.toEntityId,
    required this.hops,
  });

  final String fromEntityId;
  final String toEntityId;
  final List<ConnectionHop> hops;

  int get hopCount => hops.length;
}

abstract final class OwnershipGraphEngine {
  /// Traces upstream owners, UBOs (>= [uboThresholdPct]), officers/directors,
  /// and cycles for a target company.
  static CompanyOwnershipAnalysis analyzeCompanyOwnership({
    required String targetEntityId,
    required Map<String, GraphNode> nodes,
    required List<GraphEdge> edges,
    DateTime? asOf,
    double uboThresholdPct = 25.0,
    int maxDepth = 12,
  }) {
    final activeEdges = edges.where((e) => e.isActiveAt(asOf)).toList();
    final incomingOwnership = <String, List<GraphEdge>>{};
    final officers = <OfficerAppointment>[];

    for (final edge in activeEdges) {
      if (edge.isOwnershipEdge) {
        (incomingOwnership[edge.targetId] ??= []).add(edge);
      } else if (edge.type == GraphRelationshipType.officerDirector &&
          edge.targetId == targetEntityId) {
        final officerNode = nodes[edge.sourceId];
        final companyNode = nodes[edge.targetId];
        officers.add(
          OfficerAppointment(
            officerId: edge.sourceId,
            officerName: officerNode?.displayName ?? edge.sourceId,
            officerKind: officerNode?.kind ?? GraphEntityKind.unknown,
            companyId: edge.targetId,
            companyName: companyNode?.displayName ?? edge.targetId,
            roleBasis: edge.controlBasis,
          ),
        );
      }
    }

    final minAccum = <String, double>{};
    final maxAccum = <String, double>{};
    final pathsByOwner = <String, List<List<String>>>{};
    final detectedCycles = <List<String>>[];

    void dfs(
      String currentId,
      double pathMinRatio,
      double pathMaxRatio,
      List<String> path,
      Set<String> visited,
    ) {
      if (path.length > maxDepth) return;
      final parents = incomingOwnership[currentId];
      if (parents == null || parents.isEmpty) return;

      for (final edge in parents) {
        final ownerId = edge.sourceId;
        if (visited.contains(ownerId)) {
          detectedCycles.add([...path, ownerId]);
          continue;
        }

        final nextMin = pathMinRatio * (edge.effectiveMinPct / 100.0);
        final nextMax = pathMaxRatio * (edge.effectiveMaxPct / 100.0);
        final nextPath = [...path, ownerId];

        minAccum[ownerId] = math.min(100.0, (minAccum[ownerId] ?? 0.0) + nextMin * 100.0);
        maxAccum[ownerId] = math.min(100.0, (maxAccum[ownerId] ?? 0.0) + nextMax * 100.0);
        (pathsByOwner[ownerId] ??= []).add(nextPath);

        visited.add(ownerId);
        dfs(ownerId, nextMin, nextMax, nextPath, visited);
        visited.remove(ownerId);
      }
    }

    dfs(targetEntityId, 1.0, 1.0, [targetEntityId], {targetEntityId});

    final stakes = <EffectiveOwnershipStake>[];
    for (final ownerId in maxAccum.keys) {
      final node = nodes[ownerId];
      final minPct = _round2(minAccum[ownerId] ?? 0.0);
      final maxPct = _round2(maxAccum[ownerId] ?? 0.0);
      final isTerminal = (incomingOwnership[ownerId] ?? const []).isEmpty;
      final isUbo = maxPct >= uboThresholdPct;
      final isConfirmedUbo = minPct >= uboThresholdPct;

      stakes.add(
        EffectiveOwnershipStake(
          ownerId: ownerId,
          ownerName: node?.displayName ?? ownerId,
          ownerKind: node?.kind ?? GraphEntityKind.unknown,
          effectiveMinPct: minPct,
          effectiveMaxPct: maxPct,
          paths: pathsByOwner[ownerId] ?? const [],
          isUbo: isUbo,
          isConfirmedUbo: isConfirmedUbo,
          isTerminalOwner: isTerminal,
        ),
      );
    }

    stakes.sort((a, b) => b.effectiveMaxPct.compareTo(a.effectiveMaxPct));

    final ubos = stakes
        .where(
          (s) =>
              s.isUbo &&
              (s.ownerKind == GraphEntityKind.naturalPerson ||
                  s.isTerminalOwner),
        )
        .toList();

    return CompanyOwnershipAnalysis(
      targetEntityId: targetEntityId,
      stakes: stakes,
      ubos: ubos,
      officers: officers,
      detectedCycles: detectedCycles,
    );
  }

  /// Person-centric transparency traversal: discovers every company a natural
  /// person directs, owns, or controls (directly or indirectly), plus
  /// co-director and co-owner connections via shared companies.
  static PersonNetworkAnalysis analyzePersonNetwork({
    required String personEntityId,
    required Map<String, GraphNode> nodes,
    required List<GraphEdge> edges,
    DateTime? asOf,
    double uboThresholdPct = 25.0,
    int maxDepth = 8,
  }) {
    final personNode = nodes[personEntityId];
    final activeEdges = edges.where((e) => e.isActiveAt(asOf)).toList();

    final outgoingOwnership = <String, List<GraphEdge>>{};
    final directCompanies = <String>{};
    final directRoleBasesByCompany = <String, List<String>>{};
    final incomingAllByCompany = <String, List<GraphEdge>>{};

    for (final edge in activeEdges) {
      (incomingAllByCompany[edge.targetId] ??= []).add(edge);
      if (edge.isOwnershipEdge) {
        (outgoingOwnership[edge.sourceId] ??= []).add(edge);
      } else if (edge.type == GraphRelationshipType.officerDirector &&
          edge.sourceId == personEntityId) {
        directCompanies.add(edge.targetId);
        final basis = edge.controlBasis?.trim();
        if (basis != null && basis.isNotEmpty) {
          (directRoleBasesByCompany[edge.targetId] ??= <String>[]).add(basis);
        }
      }
    }

    final minAccum = <String, double>{};
    final maxAccum = <String, double>{};
    final pathsByCompany = <String, List<List<String>>>{};
    final detectedCycles = <List<String>>[];

    void dfsDownstream(
      String currentId,
      double pathMinRatio,
      double pathMaxRatio,
      List<String> path,
      Set<String> visited,
    ) {
      if (path.length > maxDepth) return;
      final children = outgoingOwnership[currentId];
      if (children == null || children.isEmpty) return;

      for (final edge in children) {
        final companyId = edge.targetId;
        if (visited.contains(companyId)) {
          detectedCycles.add([...path, companyId]);
          continue;
        }

        final nextMin = pathMinRatio * (edge.effectiveMinPct / 100.0);
        final nextMax = pathMaxRatio * (edge.effectiveMaxPct / 100.0);
        final nextPath = [...path, companyId];

        minAccum[companyId] =
            math.min(100.0, (minAccum[companyId] ?? 0.0) + nextMin * 100.0);
        maxAccum[companyId] =
            math.min(100.0, (maxAccum[companyId] ?? 0.0) + nextMax * 100.0);
        (pathsByCompany[companyId] ??= []).add(nextPath);

        visited.add(companyId);
        dfsDownstream(companyId, nextMin, nextMax, nextPath, visited);
        visited.remove(companyId);
      }
    }

    dfsDownstream(personEntityId, 1.0, 1.0, [personEntityId], {personEntityId});

    final allCompanyIds = <String>{...directCompanies, ...maxAccum.keys};
    final companies = <PersonCompanyLink>[];
    for (final companyId in allCompanyIds) {
      final node = nodes[companyId];
      final minPct = _round2(minAccum[companyId] ?? 0.0);
      final maxPct = _round2(maxAccum[companyId] ?? 0.0);
      final isDirOrOff = directCompanies.contains(companyId);
      final roleInfo = _classifyPersonRole(
        isDirectorOrOfficer: isDirOrOff,
        roleBases: directRoleBasesByCompany[companyId] ?? const <String>[],
        effectiveMinPct: minPct,
        effectiveMaxPct: maxPct,
      );
      companies.add(
        PersonCompanyLink(
          companyId: companyId,
          companyName: node?.displayName ?? companyId,
          jurisdiction: node?.jurisdiction ?? 'UNKNOWN',
          isDirectorOrOfficer: isDirOrOff,
          effectiveMinPct: minPct,
          effectiveMaxPct: maxPct,
          isUbo: maxPct >= uboThresholdPct,
          roleLabel: roleInfo.label,
          roleDetail: roleInfo.detail,
          paths: pathsByCompany[companyId] ??
              (isDirOrOff
                  ? [
                      [personEntityId, companyId],
                    ]
                  : const []),
        ),
      );
    }

    companies.sort((a, b) {
      final cmp = b.effectiveMaxPct.compareTo(a.effectiveMaxPct);
      if (cmp != 0) return cmp;
      return a.companyName.compareTo(b.companyName);
    });

    // Discover co-directors & co-owners connected via any of these companies.
    final sharedByOther = <String, Set<String>>{};
    for (final companyId in allCompanyIds) {
      for (final edge in incomingAllByCompany[companyId] ?? const <GraphEdge>[]) {
        if (edge.sourceId == personEntityId) continue;
        (sharedByOther[edge.sourceId] ??= <String>{}).add(companyId);
      }
    }

    final sharedConnections = sharedByOther.entries.map((entry) {
      final otherNode = nodes[entry.key];
      final otherKind = otherNode?.kind ?? GraphEntityKind.unknown;
      final sharedList = entry.value.toList()..sort();

      String connectionLabel;
      if (otherKind != GraphEntityKind.naturalPerson) {
        connectionLabel = 'Corporate Co-Owner';
      } else {
        final focusBases = <String>[];
        final otherBases = <String>[];
        var focusHasOfficerEdge = false;
        var otherHasOfficerEdge = false;
        for (final cid in sharedList) {
          for (final e in incomingAllByCompany[cid] ?? const <GraphEdge>[]) {
            if (e.type == GraphRelationshipType.officerDirector) {
              if (e.sourceId == personEntityId) {
                focusHasOfficerEdge = true;
                if (e.controlBasis != null && e.controlBasis!.trim().isNotEmpty) {
                  focusBases.add(e.controlBasis!.trim());
                }
              } else if (e.sourceId == entry.key) {
                otherHasOfficerEdge = true;
                if (e.controlBasis != null && e.controlBasis!.trim().isNotEmpty) {
                  otherBases.add(e.controlBasis!.trim());
                }
              }
            }
          }
        }
        if (focusHasOfficerEdge && otherHasOfficerEdge) {
          final fRole = _classifyPersonRole(
            isDirectorOrOfficer: true,
            roleBases: focusBases,
            effectiveMinPct: 0,
            effectiveMaxPct: 0,
          ).label;
          final oRole = _classifyPersonRole(
            isDirectorOrOfficer: true,
            roleBases: otherBases,
            effectiveMinPct: 0,
            effectiveMaxPct: 0,
          ).label;
          if (fRole == 'Officer' && oRole == 'Officer') {
            connectionLabel = 'Co-Officer';
          } else if (fRole == 'Director' && oRole == 'Director') {
            connectionLabel = 'Co-Director';
          } else {
            connectionLabel = 'Co-Director / Officer';
          }
        } else if (focusHasOfficerEdge || otherHasOfficerEdge) {
          connectionLabel = 'Co-Director / Officer';
        } else {
          connectionLabel = 'Co-Owner';
        }
      }

      return SharedConnection(
        otherEntityId: entry.key,
        otherEntityName: otherNode?.displayName ?? entry.key,
        otherEntityKind: otherKind,
        sharedCompanyIds: sharedList,
        connectionLabel: connectionLabel,
      );
    }).toList()
      ..sort((a, b) => b.sharedCompanyIds.length.compareTo(a.sharedCompanyIds.length));

    return PersonNetworkAnalysis(
      personEntityId: personEntityId,
      personDisplayName: personNode?.displayName ?? personEntityId,
      privacySuppressed: personNode?.privacySuppressed ?? false,
      companies: companies,
      sharedConnections: sharedConnections,
      detectedCycles: detectedCycles,
    );
  }


  /// Compares effective ownership stakes and officer appointments for a target
  /// company between two points in time (`fromDate` -> `toDate`).
  static OwnershipDiffAnalysis compareCompanyOwnership({
    required String targetEntityId,
    required Map<String, GraphNode> nodes,
    required List<GraphEdge> edges,
    required DateTime fromDate,
    required DateTime toDate,
    double uboThresholdPct = 25.0,
    int maxDepth = 12,
  }) {
    final before = analyzeCompanyOwnership(
      targetEntityId: targetEntityId,
      nodes: nodes,
      edges: edges,
      asOf: fromDate,
      uboThresholdPct: uboThresholdPct,
      maxDepth: maxDepth,
    );
    final after = analyzeCompanyOwnership(
      targetEntityId: targetEntityId,
      nodes: nodes,
      edges: edges,
      asOf: toDate,
      uboThresholdPct: uboThresholdPct,
      maxDepth: maxDepth,
    );

    final beforeStakes = {for (final s in before.stakes) s.ownerId: s};
    final afterStakes = {for (final s in after.stakes) s.ownerId: s};

    final addedOwners = <OwnershipDiffEntry>[];
    final removedOwners = <OwnershipDiffEntry>[];
    final changedStakes = <OwnershipDiffEntry>[];

    for (final s in after.stakes) {
      final prev = beforeStakes[s.ownerId];
      if (prev == null) {
        addedOwners.add(
          OwnershipDiffEntry(
            entityId: s.ownerId,
            entityName: s.ownerName,
            entityKind: s.ownerKind,
            currentMinPct: s.effectiveMinPct,
            currentMaxPct: s.effectiveMaxPct,
            changeSummary:
                'Entered at ${_fmtPctRange(s.effectiveMinPct, s.effectiveMaxPct)}',
          ),
        );
      } else if ((prev.effectiveMinPct - s.effectiveMinPct).abs() > 0.01 ||
          (prev.effectiveMaxPct - s.effectiveMaxPct).abs() > 0.01) {
        final deltaMax = _round2(s.effectiveMaxPct - prev.effectiveMaxPct);
        final sign = deltaMax >= 0 ? '+' : '';
        changedStakes.add(
          OwnershipDiffEntry(
            entityId: s.ownerId,
            entityName: s.ownerName,
            entityKind: s.ownerKind,
            previousMinPct: prev.effectiveMinPct,
            previousMaxPct: prev.effectiveMaxPct,
            currentMinPct: s.effectiveMinPct,
            currentMaxPct: s.effectiveMaxPct,
            changeSummary:
                '${_fmtPctRange(prev.effectiveMinPct, prev.effectiveMaxPct)} -> ${_fmtPctRange(s.effectiveMinPct, s.effectiveMaxPct)} ($sign${deltaMax.toStringAsFixed(deltaMax % 1 == 0 ? 0 : 1)}%)',
          ),
        );
      }
    }

    for (final s in before.stakes) {
      if (!afterStakes.containsKey(s.ownerId)) {
        removedOwners.add(
          OwnershipDiffEntry(
            entityId: s.ownerId,
            entityName: s.ownerName,
            entityKind: s.ownerKind,
            previousMinPct: s.effectiveMinPct,
            previousMaxPct: s.effectiveMaxPct,
            changeSummary:
                'Exited (previously ${_fmtPctRange(s.effectiveMinPct, s.effectiveMaxPct)})',
          ),
        );
      }
    }

    final beforeOfficers = {for (final o in before.officers) o.officerId: o};
    final afterOfficers = {for (final o in after.officers) o.officerId: o};

    final addedOfficers = <OwnershipDiffEntry>[];
    final removedOfficers = <OwnershipDiffEntry>[];

    for (final o in after.officers) {
      if (!beforeOfficers.containsKey(o.officerId)) {
        addedOfficers.add(
          OwnershipDiffEntry(
            entityId: o.officerId,
            entityName: o.officerName,
            entityKind: o.officerKind,
            roleBasis: o.roleBasis,
            changeSummary: 'Appointed ${o.roleBasis ?? "Officer/Director"}',
          ),
        );
      }
    }

    for (final o in before.officers) {
      if (!afterOfficers.containsKey(o.officerId)) {
        removedOfficers.add(
          OwnershipDiffEntry(
            entityId: o.officerId,
            entityName: o.officerName,
            entityKind: o.officerKind,
            roleBasis: o.roleBasis,
            changeSummary: 'Stepped down (${o.roleBasis ?? "Officer/Director"})',
          ),
        );
      }
    }

    return OwnershipDiffAnalysis(
      targetEntityId: targetEntityId,
      targetEntityName: nodes[targetEntityId]?.displayName ?? targetEntityId,
      fromDate: fromDate,
      toDate: toDate,
      addedOwners: addedOwners,
      removedOwners: removedOwners,
      changedStakes: changedStakes,
      addedOfficers: addedOfficers,
      removedOfficers: removedOfficers,
    );
  }

  static String _fmtPctRange(double minPct, double maxPct) {
    String fmt(double v) =>
        (v - v.roundToDouble()).abs() < 0.05 ? '${v.round()}%' : '${v.toStringAsFixed(1)}%';
    if ((minPct - maxPct).abs() < 0.05) return fmt(maxPct);
    return '${fmt(minPct)}–${fmt(maxPct)}';
  }


  /// Finds up to [maxPaths] shortest connection paths between [fromEntityId]
  /// and [toEntityId] using BFS over the undirected projection of active edges,
  /// preserving each hop's true direction, relationship type, and stake band.
  static List<ConnectionPath> findConnectionPaths({
    required String fromEntityId,
    required String toEntityId,
    required Map<String, GraphNode> nodes,
    required List<GraphEdge> edges,
    DateTime? asOf,
    int maxHops = 6,
    int maxPaths = 3,
  }) {
    if (fromEntityId == toEntityId || maxHops <= 0 || maxPaths <= 0) {
      return const [];
    }
    if (!nodes.containsKey(fromEntityId) || !nodes.containsKey(toEntityId)) {
      return const [];
    }

    final activeEdges = edges.where((e) => e.isActiveAt(asOf)).toList();
    if (activeEdges.isEmpty) return const [];

    // Build undirected adjacency preserving true edge direction.
    final adjacency = <String, List<({String neighborId, GraphEdge edge, bool isForward})>>{};
    for (final e in activeEdges) {
      if (e.sourceId == e.targetId) continue;
      adjacency
          .putIfAbsent(e.sourceId, () => [])
          .add((neighborId: e.targetId, edge: e, isForward: true));
      adjacency
          .putIfAbsent(e.targetId, () => [])
          .add((neighborId: e.sourceId, edge: e, isForward: false));
    }

    // Prefer ownership edges over officer edges when exploring ties so paths
    // highlight equity/control chains deterministically.
    for (final list in adjacency.values) {
      list.sort((a, b) {
        final aScore = a.edge.isOwnershipEdge ? 0 : 1;
        final bScore = b.edge.isOwnershipEdge ? 0 : 1;
        if (aScore != bScore) return aScore.compareTo(bScore);
        return a.neighborId.compareTo(b.neighborId);
      });
    }

    final results = <ConnectionPath>[];
    final seenNodeSequences = <String>{};
    final queue = <({List<String> nodeIds, List<ConnectionHop> hops})>[
      (nodeIds: [fromEntityId], hops: const []),
    ];

    var head = 0;
    while (head < queue.length && results.length < maxPaths) {
      final current = queue[head++];
      final lastId = current.nodeIds.last;
      if (current.hops.length >= maxHops) continue;

      final neighbors = adjacency[lastId];
      if (neighbors == null) continue;

      final visitedEdgeTargetsThisStep = <String>{};
      for (final step in neighbors) {
        final nextId = step.neighborId;
        if (current.nodeIds.contains(nextId)) continue;
        // Pick the highest-priority edge per (lastId -> nextId) in BFS expansion
        // so parallel Shareholder + Director edges don't duplicate the same node path.
        if (!visitedEdgeTargetsThisStep.add(nextId)) continue;

        final fromNode = nodes[lastId];
        final toNode = nodes[nextId];
        final hop = ConnectionHop(
          fromEntityId: lastId,
          fromEntityName: fromNode?.displayName ?? lastId,
          fromEntityKind: fromNode?.kind ?? GraphEntityKind.unknown,
          toEntityId: nextId,
          toEntityName: toNode?.displayName ?? nextId,
          toEntityKind: toNode?.kind ?? GraphEntityKind.unknown,
          edgeSourceId: step.edge.sourceId,
          edgeTargetId: step.edge.targetId,
          isForward: step.isForward,
          relationshipType: step.edge.type,
          relationshipLabel: _formatHopLabel(step.edge),
          sharePctMin: step.edge.sharePctMin ?? step.edge.votingPctMin,
          sharePctMax: step.edge.sharePctMax ?? step.edge.votingPctMax,
          controlBasis: step.edge.controlBasis,
        );

        final nextNodeIds = [...current.nodeIds, nextId];
        final nextHops = [...current.hops, hop];

        if (nextId == toEntityId) {
          final seqKey = nextNodeIds.join('>');
          if (seenNodeSequences.add(seqKey)) {
            results.add(
              ConnectionPath(
                fromEntityId: fromEntityId,
                toEntityId: toEntityId,
                hops: nextHops,
              ),
            );
            if (results.length >= maxPaths) break;
          }
        } else if (nextHops.length < maxHops) {
          queue.add((nodeIds: nextNodeIds, hops: nextHops));
        }
      }
    }

    return results;
  }

  static String _formatHopLabel(GraphEdge edge) {
    final minPct = edge.sharePctMin ?? edge.votingPctMin;
    final maxPct = edge.sharePctMax ?? edge.sharePctMin ?? edge.votingPctMax ?? edge.votingPctMin;
    final pct = (minPct != null && maxPct != null && maxPct > 0)
        ? _fmtPctRange(minPct, maxPct)
        : null;
    return switch (edge.type) {
      GraphRelationshipType.shareholding =>
        pct != null ? '$pct shareholder' : 'Shareholder',
      GraphRelationshipType.votingRights =>
        pct != null ? '$pct voting rights' : 'Voting rights',
      GraphRelationshipType.controlRight =>
        pct != null ? '$pct PSC / control' : (edge.controlBasis ?? 'Control right'),
      GraphRelationshipType.parentConsolidating =>
        pct != null ? '$pct parent' : 'Consolidating parent',
      GraphRelationshipType.ultimateParent =>
        pct != null ? '$pct ultimate parent' : 'Ultimate parent',
      GraphRelationshipType.officerDirector =>
        (edge.controlBasis != null && edge.controlBasis!.trim().isNotEmpty)
            ? edge.controlBasis!
            : 'Director / Officer',
    };
  }

  static ({String label, String? detail}) _classifyPersonRole({
    required bool isDirectorOrOfficer,
    required List<String> roleBases,
    required double effectiveMinPct,
    required double effectiveMaxPct,
  }) {
    if (!isDirectorOrOfficer) {
      if (effectiveMinPct >= 10.0 && effectiveMaxPct >= 99.9) {
        return (label: '10%+ Owner', detail: '10%+ Beneficial Owner');
      }
      return (label: 'Shareholder', detail: null);
    }

    if (roleBases.isEmpty) {
      return (label: 'Director / Officer', detail: null);
    }

    // Strip trailing source provenance tags like "(SEC Form 4)" or "(UK Companies House)"
    final cleanedBases = roleBases
        .map(
          (b) => b
              .replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '')
              .trim(),
        )
        .where((b) => b.isNotEmpty)
        .toList();
    final combined = cleanedBases.join(' · ');
    final lower = combined.toLowerCase();

    final mentionsDirector = lower.contains('director');
    final mentionsOfficerTitle = lower.contains('officer') ||
        lower.contains('ceo') ||
        lower.contains('cfo') ||
        lower.contains('coo') ||
        lower.contains('svp') ||
        lower.contains('evp') ||
        lower.contains('vp') ||
        lower.contains('vice president') ||
        lower.contains('president') ||
        lower.contains('chief') ||
        lower.contains('counsel') ||
        lower.contains('secretary') ||
        lower.contains('treasurer') ||
        lower.contains('controller') ||
        lower.contains('&');

    if (mentionsDirector && mentionsOfficerTitle) {
      return (label: 'Director & Officer', detail: combined);
    }
    if (mentionsDirector) {
      return (
        label: 'Director',
        detail: lower == 'director' ? null : combined,
      );
    }
    return (
      label: 'Officer',
      detail: lower == 'officer' ? null : combined,
    );
  }


  static double _round2(double value) => (value * 100.0).roundToDouble() / 100.0;
}
