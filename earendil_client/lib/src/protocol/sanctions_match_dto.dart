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

abstract class SanctionsMatchDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SanctionsMatchDto._({
    this.matchedEntityId,
    required this.matchedEntityName,
    required this.sdnUid,
    required this.sdnName,
    required this.sdnType,
    required this.program,
    this.remarks,
    required this.matchType,
    required this.confidence,
    this.sourceList,
  });

  factory SanctionsMatchDto({
    _isc.UuidValue? matchedEntityId,
    required String matchedEntityName,
    required String sdnUid,
    required String sdnName,
    required String sdnType,
    required String program,
    String? remarks,
    required String matchType,
    required double confidence,
    String? sourceList,
  }) = _SanctionsMatchDtoImpl;

  factory SanctionsMatchDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return SanctionsMatchDto(
      matchedEntityId: jsonSerialization['matchedEntityId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['matchedEntityId'],
            ),
      matchedEntityName: jsonSerialization['matchedEntityName'] as String,
      sdnUid: jsonSerialization['sdnUid'] as String,
      sdnName: jsonSerialization['sdnName'] as String,
      sdnType: jsonSerialization['sdnType'] as String,
      program: jsonSerialization['program'] as String,
      remarks: jsonSerialization['remarks'] as String?,
      matchType: jsonSerialization['matchType'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      sourceList: jsonSerialization['sourceList'] as String?,
    );
  }

  _isc.UuidValue? matchedEntityId;

  String matchedEntityName;

  String sdnUid;

  String sdnName;

  String sdnType;

  String program;

  String? remarks;

  String matchType;

  double confidence;

  String? sourceList;

  /// Returns a shallow copy of this [SanctionsMatchDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SanctionsMatchDto copyWith({
    _isc.UuidValue? matchedEntityId = const _isc.$UndefinedUuidValue(),
    String? matchedEntityName,
    String? sdnUid,
    String? sdnName,
    String? sdnType,
    String? program,
    String? remarks,
    String? matchType,
    double? confidence,
    String? sourceList,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SanctionsMatchDto',
      if (matchedEntityId != null) 'matchedEntityId': matchedEntityId?.toJson(),
      'matchedEntityName': matchedEntityName,
      'sdnUid': sdnUid,
      'sdnName': sdnName,
      'sdnType': sdnType,
      'program': program,
      if (remarks != null) 'remarks': remarks,
      'matchType': matchType,
      'confidence': confidence,
      if (sourceList != null) 'sourceList': sourceList,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SanctionsMatchDto',
      if (matchedEntityId != null) 'matchedEntityId': matchedEntityId?.toJson(),
      'matchedEntityName': matchedEntityName,
      'sdnUid': sdnUid,
      'sdnName': sdnName,
      'sdnType': sdnType,
      'program': program,
      if (remarks != null) 'remarks': remarks,
      'matchType': matchType,
      'confidence': confidence,
      if (sourceList != null) 'sourceList': sourceList,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SanctionsMatchDtoImpl extends SanctionsMatchDto {
  _SanctionsMatchDtoImpl({
    _isc.UuidValue? matchedEntityId,
    required String matchedEntityName,
    required String sdnUid,
    required String sdnName,
    required String sdnType,
    required String program,
    String? remarks,
    required String matchType,
    required double confidence,
    String? sourceList,
  }) : super._(
         matchedEntityId: matchedEntityId,
         matchedEntityName: matchedEntityName,
         sdnUid: sdnUid,
         sdnName: sdnName,
         sdnType: sdnType,
         program: program,
         remarks: remarks,
         matchType: matchType,
         confidence: confidence,
         sourceList: sourceList,
       );

  /// Returns a shallow copy of this [SanctionsMatchDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SanctionsMatchDto copyWith({
    _isc.UuidValue? matchedEntityId = const _isc.$UndefinedUuidValue(),
    String? matchedEntityName,
    String? sdnUid,
    String? sdnName,
    String? sdnType,
    String? program,
    Object? remarks = _Undefined,
    String? matchType,
    double? confidence,
    Object? sourceList = _Undefined,
  }) {
    return SanctionsMatchDto(
      matchedEntityId: matchedEntityId is _isc.UndefinedSentinel
          ? this.matchedEntityId
          : matchedEntityId,
      matchedEntityName: matchedEntityName ?? this.matchedEntityName,
      sdnUid: sdnUid ?? this.sdnUid,
      sdnName: sdnName ?? this.sdnName,
      sdnType: sdnType ?? this.sdnType,
      program: program ?? this.program,
      remarks: remarks is String? ? remarks : this.remarks,
      matchType: matchType ?? this.matchType,
      confidence: confidence ?? this.confidence,
      sourceList: sourceList is String? ? sourceList : this.sourceList,
    );
  }
}
