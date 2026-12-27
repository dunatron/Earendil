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
import 'canonical_entity.dart' as _ifnwi8y5;
import 'entity_identifier.dart' as _i1yrclxh;

abstract class EntitySearchResultDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EntitySearchResultDto._({
    required this.entity,
    required this.identifiers,
    required this.parentCount,
    required this.childCount,
    this.sourceRegistry,
    this.licenseId,
    bool? isSandbox,
  }) : isSandbox = isSandbox ?? false;

  factory EntitySearchResultDto({
    required _ifnwi8y5.CanonicalEntity entity,
    required List<_i1yrclxh.EntityIdentifier> identifiers,
    required int parentCount,
    required int childCount,
    String? sourceRegistry,
    String? licenseId,
    bool? isSandbox,
  }) = _EntitySearchResultDtoImpl;

  factory EntitySearchResultDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return EntitySearchResultDto(
      entity: _ipm9jxgq.Protocol().deserialize<_ifnwi8y5.CanonicalEntity>(
        jsonSerialization['entity'],
      ),
      identifiers: _ipm9jxgq.Protocol()
          .deserialize<List<_i1yrclxh.EntityIdentifier>>(
            jsonSerialization['identifiers'],
          ),
      parentCount: jsonSerialization['parentCount'] as int,
      childCount: jsonSerialization['childCount'] as int,
      sourceRegistry: jsonSerialization['sourceRegistry'] as String?,
      licenseId: jsonSerialization['licenseId'] as String?,
      isSandbox: jsonSerialization['isSandbox'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isSandbox']),
    );
  }

  _ifnwi8y5.CanonicalEntity entity;

  List<_i1yrclxh.EntityIdentifier> identifiers;

  int parentCount;

  int childCount;

  String? sourceRegistry;

  String? licenseId;

  bool isSandbox;

  /// Returns a shallow copy of this [EntitySearchResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EntitySearchResultDto copyWith({
    _ifnwi8y5.CanonicalEntity? entity,
    List<_i1yrclxh.EntityIdentifier>? identifiers,
    int? parentCount,
    int? childCount,
    String? sourceRegistry,
    String? licenseId,
    bool? isSandbox,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EntitySearchResultDto',
      'entity': entity.toJson(),
      'identifiers': identifiers.toJson(valueToJson: (v) => v.toJson()),
      'parentCount': parentCount,
      'childCount': childCount,
      if (sourceRegistry != null) 'sourceRegistry': sourceRegistry,
      if (licenseId != null) 'licenseId': licenseId,
      'isSandbox': isSandbox,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EntitySearchResultDto',
      'entity': entity.toJsonForProtocol(),
      'identifiers': identifiers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'parentCount': parentCount,
      'childCount': childCount,
      if (sourceRegistry != null) 'sourceRegistry': sourceRegistry,
      if (licenseId != null) 'licenseId': licenseId,
      'isSandbox': isSandbox,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EntitySearchResultDtoImpl extends EntitySearchResultDto {
  _EntitySearchResultDtoImpl({
    required _ifnwi8y5.CanonicalEntity entity,
    required List<_i1yrclxh.EntityIdentifier> identifiers,
    required int parentCount,
    required int childCount,
    String? sourceRegistry,
    String? licenseId,
    bool? isSandbox,
  }) : super._(
         entity: entity,
         identifiers: identifiers,
         parentCount: parentCount,
         childCount: childCount,
         sourceRegistry: sourceRegistry,
         licenseId: licenseId,
         isSandbox: isSandbox,
       );

  /// Returns a shallow copy of this [EntitySearchResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EntitySearchResultDto copyWith({
    _ifnwi8y5.CanonicalEntity? entity,
    List<_i1yrclxh.EntityIdentifier>? identifiers,
    int? parentCount,
    int? childCount,
    Object? sourceRegistry = _Undefined,
    Object? licenseId = _Undefined,
    bool? isSandbox,
  }) {
    return EntitySearchResultDto(
      entity: entity ?? this.entity.copyWith(),
      identifiers:
          identifiers ?? this.identifiers.map((e0) => e0.copyWith()).toList(),
      parentCount: parentCount ?? this.parentCount,
      childCount: childCount ?? this.childCount,
      sourceRegistry: sourceRegistry is String?
          ? sourceRegistry
          : this.sourceRegistry,
      licenseId: licenseId is String? ? licenseId : this.licenseId,
      isSandbox: isSandbox ?? this.isSandbox,
    );
  }
}
