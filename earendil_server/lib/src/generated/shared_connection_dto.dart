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
import 'package:earendil_server/src/generated/protocol.dart' as _iqsyzzbi;
import 'package:serverpod/serverpod.dart' as _is;
import 'entity_kind.dart' as _iuzzio6g;

abstract class SharedConnectionDto
    implements _is.SerializableModel, _is.ProtocolSerialization {
  SharedConnectionDto._({
    required this.otherEntityId,
    required this.otherEntityName,
    required this.otherEntityKind,
    required this.privacySuppressed,
    required this.sharedCompanyIds,
    required this.sharedCompanyNames,
    this.connectionLabel,
  });

  factory SharedConnectionDto({
    required _is.UuidValue otherEntityId,
    required String otherEntityName,
    required _iuzzio6g.EntityKind otherEntityKind,
    required bool privacySuppressed,
    required List<_is.UuidValue> sharedCompanyIds,
    required List<String> sharedCompanyNames,
    String? connectionLabel,
  }) = _SharedConnectionDtoImpl;

  factory SharedConnectionDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return SharedConnectionDto(
      otherEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['otherEntityId'],
      ),
      otherEntityName: jsonSerialization['otherEntityName'] as String,
      otherEntityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['otherEntityKind'] as String),
      ),
      privacySuppressed: _is.BoolJsonExtension.fromJson(
        jsonSerialization['privacySuppressed'],
      ),
      sharedCompanyIds: _iqsyzzbi.Protocol().deserialize<List<_is.UuidValue>>(
        jsonSerialization['sharedCompanyIds'],
      ),
      sharedCompanyNames: _iqsyzzbi.Protocol().deserialize<List<String>>(
        jsonSerialization['sharedCompanyNames'],
      ),
      connectionLabel: jsonSerialization['connectionLabel'] as String?,
    );
  }

  _is.UuidValue otherEntityId;

  String otherEntityName;

  _iuzzio6g.EntityKind otherEntityKind;

  bool privacySuppressed;

  List<_is.UuidValue> sharedCompanyIds;

  List<String> sharedCompanyNames;

  String? connectionLabel;

  /// Returns a shallow copy of this [SharedConnectionDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SharedConnectionDto copyWith({
    _is.UuidValue? otherEntityId,
    String? otherEntityName,
    _iuzzio6g.EntityKind? otherEntityKind,
    bool? privacySuppressed,
    List<_is.UuidValue>? sharedCompanyIds,
    List<String>? sharedCompanyNames,
    String? connectionLabel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SharedConnectionDto',
      'otherEntityId': otherEntityId.toJson(),
      'otherEntityName': otherEntityName,
      'otherEntityKind': otherEntityKind.toJson(),
      'privacySuppressed': privacySuppressed,
      'sharedCompanyIds': sharedCompanyIds.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'sharedCompanyNames': sharedCompanyNames.toJson(),
      if (connectionLabel != null) 'connectionLabel': connectionLabel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SharedConnectionDto',
      'otherEntityId': otherEntityId.toJson(),
      'otherEntityName': otherEntityName,
      'otherEntityKind': otherEntityKind.toJson(),
      'privacySuppressed': privacySuppressed,
      'sharedCompanyIds': sharedCompanyIds.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'sharedCompanyNames': sharedCompanyNames.toJson(),
      if (connectionLabel != null) 'connectionLabel': connectionLabel,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SharedConnectionDtoImpl extends SharedConnectionDto {
  _SharedConnectionDtoImpl({
    required _is.UuidValue otherEntityId,
    required String otherEntityName,
    required _iuzzio6g.EntityKind otherEntityKind,
    required bool privacySuppressed,
    required List<_is.UuidValue> sharedCompanyIds,
    required List<String> sharedCompanyNames,
    String? connectionLabel,
  }) : super._(
         otherEntityId: otherEntityId,
         otherEntityName: otherEntityName,
         otherEntityKind: otherEntityKind,
         privacySuppressed: privacySuppressed,
         sharedCompanyIds: sharedCompanyIds,
         sharedCompanyNames: sharedCompanyNames,
         connectionLabel: connectionLabel,
       );

  /// Returns a shallow copy of this [SharedConnectionDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SharedConnectionDto copyWith({
    _is.UuidValue? otherEntityId,
    String? otherEntityName,
    _iuzzio6g.EntityKind? otherEntityKind,
    bool? privacySuppressed,
    List<_is.UuidValue>? sharedCompanyIds,
    List<String>? sharedCompanyNames,
    Object? connectionLabel = _Undefined,
  }) {
    return SharedConnectionDto(
      otherEntityId: otherEntityId ?? this.otherEntityId,
      otherEntityName: otherEntityName ?? this.otherEntityName,
      otherEntityKind: otherEntityKind ?? this.otherEntityKind,
      privacySuppressed: privacySuppressed ?? this.privacySuppressed,
      sharedCompanyIds:
          sharedCompanyIds ?? this.sharedCompanyIds.map((e0) => e0).toList(),
      sharedCompanyNames:
          sharedCompanyNames ??
          this.sharedCompanyNames.map((e0) => e0).toList(),
      connectionLabel: connectionLabel is String?
          ? connectionLabel
          : this.connectionLabel,
    );
  }
}
