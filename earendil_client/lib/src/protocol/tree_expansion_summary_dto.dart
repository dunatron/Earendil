/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:earendil_client/src/protocol/protocol.dart' as _ipm9jxgq;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class TreeExpansionSummaryDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TreeExpansionSummaryDto._({
    required this.focusEntityId,
    required this.expandedNodesCount,
    required this.newEntitiesCount,
    required this.newEdgesCount,
    required this.sourcesUsed,
    required this.note,
  });

  factory TreeExpansionSummaryDto({
    required _isc.UuidValue focusEntityId,
    required int expandedNodesCount,
    required int newEntitiesCount,
    required int newEdgesCount,
    required List<String> sourcesUsed,
    required String note,
  }) = _TreeExpansionSummaryDtoImpl;

  factory TreeExpansionSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TreeExpansionSummaryDto(
      focusEntityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['focusEntityId'],
      ),
      expandedNodesCount: jsonSerialization['expandedNodesCount'] as int,
      newEntitiesCount: jsonSerialization['newEntitiesCount'] as int,
      newEdgesCount: jsonSerialization['newEdgesCount'] as int,
      sourcesUsed: _ipm9jxgq.Protocol().deserialize<List<String>>(
        jsonSerialization['sourcesUsed'],
      ),
      note: jsonSerialization['note'] as String,
    );
  }

  _isc.UuidValue focusEntityId;

  int expandedNodesCount;

  int newEntitiesCount;

  int newEdgesCount;

  List<String> sourcesUsed;

  String note;

  /// Returns a shallow copy of this [TreeExpansionSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TreeExpansionSummaryDto copyWith({
    _isc.UuidValue? focusEntityId,
    int? expandedNodesCount,
    int? newEntitiesCount,
    int? newEdgesCount,
    List<String>? sourcesUsed,
    String? note,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TreeExpansionSummaryDto',
      'focusEntityId': focusEntityId.toJson(),
      'expandedNodesCount': expandedNodesCount,
      'newEntitiesCount': newEntitiesCount,
      'newEdgesCount': newEdgesCount,
      'sourcesUsed': sourcesUsed.toJson(),
      'note': note,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TreeExpansionSummaryDto',
      'focusEntityId': focusEntityId.toJson(),
      'expandedNodesCount': expandedNodesCount,
      'newEntitiesCount': newEntitiesCount,
      'newEdgesCount': newEdgesCount,
      'sourcesUsed': sourcesUsed.toJson(),
      'note': note,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TreeExpansionSummaryDtoImpl extends TreeExpansionSummaryDto {
  _TreeExpansionSummaryDtoImpl({
    required _isc.UuidValue focusEntityId,
    required int expandedNodesCount,
    required int newEntitiesCount,
    required int newEdgesCount,
    required List<String> sourcesUsed,
    required String note,
  }) : super._(
         focusEntityId: focusEntityId,
         expandedNodesCount: expandedNodesCount,
         newEntitiesCount: newEntitiesCount,
         newEdgesCount: newEdgesCount,
         sourcesUsed: sourcesUsed,
         note: note,
       );

  /// Returns a shallow copy of this [TreeExpansionSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TreeExpansionSummaryDto copyWith({
    _isc.UuidValue? focusEntityId,
    int? expandedNodesCount,
    int? newEntitiesCount,
    int? newEdgesCount,
    List<String>? sourcesUsed,
    String? note,
  }) {
    return TreeExpansionSummaryDto(
      focusEntityId: focusEntityId ?? this.focusEntityId,
      expandedNodesCount: expandedNodesCount ?? this.expandedNodesCount,
      newEntitiesCount: newEntitiesCount ?? this.newEntitiesCount,
      newEdgesCount: newEdgesCount ?? this.newEdgesCount,
      sourcesUsed: sourcesUsed ?? this.sourcesUsed.map((e0) => e0).toList(),
      note: note ?? this.note,
    );
  }
}
