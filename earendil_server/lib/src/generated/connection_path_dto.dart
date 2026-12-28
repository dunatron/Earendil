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
import 'connection_hop_dto.dart' as _igwm4gxz;

abstract class ConnectionPathDto
    implements _is.SerializableModel, _is.ProtocolSerialization {
  ConnectionPathDto._({
    required this.fromEntityId,
    required this.toEntityId,
    required this.hopCount,
    required this.hops,
  });

  factory ConnectionPathDto({
    required _is.UuidValue fromEntityId,
    required _is.UuidValue toEntityId,
    required int hopCount,
    required List<_igwm4gxz.ConnectionHopDto> hops,
  }) = _ConnectionPathDtoImpl;

  factory ConnectionPathDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return ConnectionPathDto(
      fromEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['fromEntityId'],
      ),
      toEntityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['toEntityId'],
      ),
      hopCount: jsonSerialization['hopCount'] as int,
      hops: _iqsyzzbi.Protocol().deserialize<List<_igwm4gxz.ConnectionHopDto>>(
        jsonSerialization['hops'],
      ),
    );
  }

  _is.UuidValue fromEntityId;

  _is.UuidValue toEntityId;

  int hopCount;

  List<_igwm4gxz.ConnectionHopDto> hops;

  /// Returns a shallow copy of this [ConnectionPathDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ConnectionPathDto copyWith({
    _is.UuidValue? fromEntityId,
    _is.UuidValue? toEntityId,
    int? hopCount,
    List<_igwm4gxz.ConnectionHopDto>? hops,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ConnectionPathDto',
      'fromEntityId': fromEntityId.toJson(),
      'toEntityId': toEntityId.toJson(),
      'hopCount': hopCount,
      'hops': hops.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ConnectionPathDto',
      'fromEntityId': fromEntityId.toJson(),
      'toEntityId': toEntityId.toJson(),
      'hopCount': hopCount,
      'hops': hops.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _ConnectionPathDtoImpl extends ConnectionPathDto {
  _ConnectionPathDtoImpl({
    required _is.UuidValue fromEntityId,
    required _is.UuidValue toEntityId,
    required int hopCount,
    required List<_igwm4gxz.ConnectionHopDto> hops,
  }) : super._(
         fromEntityId: fromEntityId,
         toEntityId: toEntityId,
         hopCount: hopCount,
         hops: hops,
       );

  /// Returns a shallow copy of this [ConnectionPathDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ConnectionPathDto copyWith({
    _is.UuidValue? fromEntityId,
    _is.UuidValue? toEntityId,
    int? hopCount,
    List<_igwm4gxz.ConnectionHopDto>? hops,
  }) {
    return ConnectionPathDto(
      fromEntityId: fromEntityId ?? this.fromEntityId,
      toEntityId: toEntityId ?? this.toEntityId,
      hopCount: hopCount ?? this.hopCount,
      hops: hops ?? this.hops.map((e0) => e0.copyWith()).toList(),
    );
  }
}
