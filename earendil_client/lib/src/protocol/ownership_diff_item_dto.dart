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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'entity_kind.dart' as _iuzzio6g;

abstract class OwnershipDiffItemDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OwnershipDiffItemDto._({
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

  factory OwnershipDiffItemDto({
    required _isc.UuidValue entityId,
    required String entityName,
    required _iuzzio6g.EntityKind entityKind,
    double? previousMinPct,
    double? previousMaxPct,
    double? currentMinPct,
    double? currentMaxPct,
    String? roleBasis,
    required String changeSummary,
  }) = _OwnershipDiffItemDtoImpl;

  factory OwnershipDiffItemDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OwnershipDiffItemDto(
      entityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      entityName: jsonSerialization['entityName'] as String,
      entityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['entityKind'] as String),
      ),
      previousMinPct: (jsonSerialization['previousMinPct'] as num?)?.toDouble(),
      previousMaxPct: (jsonSerialization['previousMaxPct'] as num?)?.toDouble(),
      currentMinPct: (jsonSerialization['currentMinPct'] as num?)?.toDouble(),
      currentMaxPct: (jsonSerialization['currentMaxPct'] as num?)?.toDouble(),
      roleBasis: jsonSerialization['roleBasis'] as String?,
      changeSummary: jsonSerialization['changeSummary'] as String,
    );
  }

  _isc.UuidValue entityId;

  String entityName;

  _iuzzio6g.EntityKind entityKind;

  double? previousMinPct;

  double? previousMaxPct;

  double? currentMinPct;

  double? currentMaxPct;

  String? roleBasis;

  String changeSummary;

  /// Returns a shallow copy of this [OwnershipDiffItemDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OwnershipDiffItemDto copyWith({
    _isc.UuidValue? entityId,
    String? entityName,
    _iuzzio6g.EntityKind? entityKind,
    double? previousMinPct,
    double? previousMaxPct,
    double? currentMinPct,
    double? currentMaxPct,
    String? roleBasis,
    String? changeSummary,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OwnershipDiffItemDto',
      'entityId': entityId.toJson(),
      'entityName': entityName,
      'entityKind': entityKind.toJson(),
      if (previousMinPct != null) 'previousMinPct': previousMinPct,
      if (previousMaxPct != null) 'previousMaxPct': previousMaxPct,
      if (currentMinPct != null) 'currentMinPct': currentMinPct,
      if (currentMaxPct != null) 'currentMaxPct': currentMaxPct,
      if (roleBasis != null) 'roleBasis': roleBasis,
      'changeSummary': changeSummary,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OwnershipDiffItemDto',
      'entityId': entityId.toJson(),
      'entityName': entityName,
      'entityKind': entityKind.toJson(),
      if (previousMinPct != null) 'previousMinPct': previousMinPct,
      if (previousMaxPct != null) 'previousMaxPct': previousMaxPct,
      if (currentMinPct != null) 'currentMinPct': currentMinPct,
      if (currentMaxPct != null) 'currentMaxPct': currentMaxPct,
      if (roleBasis != null) 'roleBasis': roleBasis,
      'changeSummary': changeSummary,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OwnershipDiffItemDtoImpl extends OwnershipDiffItemDto {
  _OwnershipDiffItemDtoImpl({
    required _isc.UuidValue entityId,
    required String entityName,
    required _iuzzio6g.EntityKind entityKind,
    double? previousMinPct,
    double? previousMaxPct,
    double? currentMinPct,
    double? currentMaxPct,
    String? roleBasis,
    required String changeSummary,
  }) : super._(
         entityId: entityId,
         entityName: entityName,
         entityKind: entityKind,
         previousMinPct: previousMinPct,
         previousMaxPct: previousMaxPct,
         currentMinPct: currentMinPct,
         currentMaxPct: currentMaxPct,
         roleBasis: roleBasis,
         changeSummary: changeSummary,
       );

  /// Returns a shallow copy of this [OwnershipDiffItemDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OwnershipDiffItemDto copyWith({
    _isc.UuidValue? entityId,
    String? entityName,
    _iuzzio6g.EntityKind? entityKind,
    Object? previousMinPct = _Undefined,
    Object? previousMaxPct = _Undefined,
    Object? currentMinPct = _Undefined,
    Object? currentMaxPct = _Undefined,
    Object? roleBasis = _Undefined,
    String? changeSummary,
  }) {
    return OwnershipDiffItemDto(
      entityId: entityId ?? this.entityId,
      entityName: entityName ?? this.entityName,
      entityKind: entityKind ?? this.entityKind,
      previousMinPct: previousMinPct is double?
          ? previousMinPct
          : this.previousMinPct,
      previousMaxPct: previousMaxPct is double?
          ? previousMaxPct
          : this.previousMaxPct,
      currentMinPct: currentMinPct is double?
          ? currentMinPct
          : this.currentMinPct,
      currentMaxPct: currentMaxPct is double?
          ? currentMaxPct
          : this.currentMaxPct,
      roleBasis: roleBasis is String? ? roleBasis : this.roleBasis,
      changeSummary: changeSummary ?? this.changeSummary,
    );
  }
}
