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
import 'package:serverpod/serverpod.dart' as _is;
import 'entity_kind.dart' as _iuzzio6g;
import 'relationship_type.dart' as _iawv9y9m;

abstract class ConnectionHopDto
    implements _is.SerializableModel, _is.ProtocolSerialization {
  ConnectionHopDto._({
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

  factory ConnectionHopDto({
    required _is.UuidValue fromEntityId,
    required String fromEntityName,
    required _iuzzio6g.EntityKind fromEntityKind,
    required _is.UuidValue toEntityId,
    required String toEntityName,
    required _iuzzio6g.EntityKind toEntityKind,
    required _is.UuidValue edgeSourceId,
    required _is.UuidValue edgeTargetId,
    required bool isForward,
    required _iawv9y9m.RelationshipType relationshipType,
    required String relationshipLabel,
    double? sharePctMin,
    double? sharePctMax,
    String? controlBasis,
  }) = _ConnectionHopDtoImpl;

  factory ConnectionHopDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return ConnectionHopDto(
      fromEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['fromEntityId'],
      ),
      fromEntityName: jsonSerialization['fromEntityName'] as String,
      fromEntityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['fromEntityKind'] as String),
      ),
      toEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['toEntityId'],
      ),
      toEntityName: jsonSerialization['toEntityName'] as String,
      toEntityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['toEntityKind'] as String),
      ),
      edgeSourceId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['edgeSourceId'],
      ),
      edgeTargetId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['edgeTargetId'],
      ),
      isForward: _is.BoolJsonExtension.fromJson(jsonSerialization['isForward']),
      relationshipType: _iawv9y9m.RelationshipType.fromJson(
        (jsonSerialization['relationshipType'] as String),
      ),
      relationshipLabel: jsonSerialization['relationshipLabel'] as String,
      sharePctMin: (jsonSerialization['sharePctMin'] as num?)?.toDouble(),
      sharePctMax: (jsonSerialization['sharePctMax'] as num?)?.toDouble(),
      controlBasis: jsonSerialization['controlBasis'] as String?,
    );
  }

  _is.UuidValue fromEntityId;

  String fromEntityName;

  _iuzzio6g.EntityKind fromEntityKind;

  _is.UuidValue toEntityId;

  String toEntityName;

  _iuzzio6g.EntityKind toEntityKind;

  _is.UuidValue edgeSourceId;

  _is.UuidValue edgeTargetId;

  bool isForward;

  _iawv9y9m.RelationshipType relationshipType;

  String relationshipLabel;

  double? sharePctMin;

  double? sharePctMax;

  String? controlBasis;

  /// Returns a shallow copy of this [ConnectionHopDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ConnectionHopDto copyWith({
    _is.UuidValue? fromEntityId,
    String? fromEntityName,
    _iuzzio6g.EntityKind? fromEntityKind,
    _is.UuidValue? toEntityId,
    String? toEntityName,
    _iuzzio6g.EntityKind? toEntityKind,
    _is.UuidValue? edgeSourceId,
    _is.UuidValue? edgeTargetId,
    bool? isForward,
    _iawv9y9m.RelationshipType? relationshipType,
    String? relationshipLabel,
    double? sharePctMin,
    double? sharePctMax,
    String? controlBasis,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ConnectionHopDto',
      'fromEntityId': fromEntityId.toJson(),
      'fromEntityName': fromEntityName,
      'fromEntityKind': fromEntityKind.toJson(),
      'toEntityId': toEntityId.toJson(),
      'toEntityName': toEntityName,
      'toEntityKind': toEntityKind.toJson(),
      'edgeSourceId': edgeSourceId.toJson(),
      'edgeTargetId': edgeTargetId.toJson(),
      'isForward': isForward,
      'relationshipType': relationshipType.toJson(),
      'relationshipLabel': relationshipLabel,
      if (sharePctMin != null) 'sharePctMin': sharePctMin,
      if (sharePctMax != null) 'sharePctMax': sharePctMax,
      if (controlBasis != null) 'controlBasis': controlBasis,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ConnectionHopDto',
      'fromEntityId': fromEntityId.toJson(),
      'fromEntityName': fromEntityName,
      'fromEntityKind': fromEntityKind.toJson(),
      'toEntityId': toEntityId.toJson(),
      'toEntityName': toEntityName,
      'toEntityKind': toEntityKind.toJson(),
      'edgeSourceId': edgeSourceId.toJson(),
      'edgeTargetId': edgeTargetId.toJson(),
      'isForward': isForward,
      'relationshipType': relationshipType.toJson(),
      'relationshipLabel': relationshipLabel,
      if (sharePctMin != null) 'sharePctMin': sharePctMin,
      if (sharePctMax != null) 'sharePctMax': sharePctMax,
      if (controlBasis != null) 'controlBasis': controlBasis,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ConnectionHopDtoImpl extends ConnectionHopDto {
  _ConnectionHopDtoImpl({
    required _is.UuidValue fromEntityId,
    required String fromEntityName,
    required _iuzzio6g.EntityKind fromEntityKind,
    required _is.UuidValue toEntityId,
    required String toEntityName,
    required _iuzzio6g.EntityKind toEntityKind,
    required _is.UuidValue edgeSourceId,
    required _is.UuidValue edgeTargetId,
    required bool isForward,
    required _iawv9y9m.RelationshipType relationshipType,
    required String relationshipLabel,
    double? sharePctMin,
    double? sharePctMax,
    String? controlBasis,
  }) : super._(
         fromEntityId: fromEntityId,
         fromEntityName: fromEntityName,
         fromEntityKind: fromEntityKind,
         toEntityId: toEntityId,
         toEntityName: toEntityName,
         toEntityKind: toEntityKind,
         edgeSourceId: edgeSourceId,
         edgeTargetId: edgeTargetId,
         isForward: isForward,
         relationshipType: relationshipType,
         relationshipLabel: relationshipLabel,
         sharePctMin: sharePctMin,
         sharePctMax: sharePctMax,
         controlBasis: controlBasis,
       );

  /// Returns a shallow copy of this [ConnectionHopDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ConnectionHopDto copyWith({
    _is.UuidValue? fromEntityId,
    String? fromEntityName,
    _iuzzio6g.EntityKind? fromEntityKind,
    _is.UuidValue? toEntityId,
    String? toEntityName,
    _iuzzio6g.EntityKind? toEntityKind,
    _is.UuidValue? edgeSourceId,
    _is.UuidValue? edgeTargetId,
    bool? isForward,
    _iawv9y9m.RelationshipType? relationshipType,
    String? relationshipLabel,
    Object? sharePctMin = _Undefined,
    Object? sharePctMax = _Undefined,
    Object? controlBasis = _Undefined,
  }) {
    return ConnectionHopDto(
      fromEntityId: fromEntityId ?? this.fromEntityId,
      fromEntityName: fromEntityName ?? this.fromEntityName,
      fromEntityKind: fromEntityKind ?? this.fromEntityKind,
      toEntityId: toEntityId ?? this.toEntityId,
      toEntityName: toEntityName ?? this.toEntityName,
      toEntityKind: toEntityKind ?? this.toEntityKind,
      edgeSourceId: edgeSourceId ?? this.edgeSourceId,
      edgeTargetId: edgeTargetId ?? this.edgeTargetId,
      isForward: isForward ?? this.isForward,
      relationshipType: relationshipType ?? this.relationshipType,
      relationshipLabel: relationshipLabel ?? this.relationshipLabel,
      sharePctMin: sharePctMin is double? ? sharePctMin : this.sharePctMin,
      sharePctMax: sharePctMax is double? ? sharePctMax : this.sharePctMax,
      controlBasis: controlBasis is String? ? controlBasis : this.controlBasis,
    );
  }
}
