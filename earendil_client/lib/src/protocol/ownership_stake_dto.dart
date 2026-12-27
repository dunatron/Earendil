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

abstract class OwnershipStakeDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OwnershipStakeDto._({
    required this.ownerId,
    required this.ownerName,
    required this.ownerKind,
    required this.effectiveMinPct,
    required this.effectiveMaxPct,
    required this.isUbo,
    required this.isConfirmedUbo,
    required this.isTerminalOwner,
    required this.pathCount,
  });

  factory OwnershipStakeDto({
    required _isc.UuidValue ownerId,
    required String ownerName,
    required _iuzzio6g.EntityKind ownerKind,
    required double effectiveMinPct,
    required double effectiveMaxPct,
    required bool isUbo,
    required bool isConfirmedUbo,
    required bool isTerminalOwner,
    required int pathCount,
  }) = _OwnershipStakeDtoImpl;

  factory OwnershipStakeDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return OwnershipStakeDto(
      ownerId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['ownerId'],
      ),
      ownerName: jsonSerialization['ownerName'] as String,
      ownerKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['ownerKind'] as String),
      ),
      effectiveMinPct: (jsonSerialization['effectiveMinPct'] as num).toDouble(),
      effectiveMaxPct: (jsonSerialization['effectiveMaxPct'] as num).toDouble(),
      isUbo: _isc.BoolJsonExtension.fromJson(jsonSerialization['isUbo']),
      isConfirmedUbo: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isConfirmedUbo'],
      ),
      isTerminalOwner: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isTerminalOwner'],
      ),
      pathCount: jsonSerialization['pathCount'] as int,
    );
  }

  _isc.UuidValue ownerId;

  String ownerName;

  _iuzzio6g.EntityKind ownerKind;

  double effectiveMinPct;

  double effectiveMaxPct;

  bool isUbo;

  bool isConfirmedUbo;

  bool isTerminalOwner;

  int pathCount;

  /// Returns a shallow copy of this [OwnershipStakeDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OwnershipStakeDto copyWith({
    _isc.UuidValue? ownerId,
    String? ownerName,
    _iuzzio6g.EntityKind? ownerKind,
    double? effectiveMinPct,
    double? effectiveMaxPct,
    bool? isUbo,
    bool? isConfirmedUbo,
    bool? isTerminalOwner,
    int? pathCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OwnershipStakeDto',
      'ownerId': ownerId.toJson(),
      'ownerName': ownerName,
      'ownerKind': ownerKind.toJson(),
      'effectiveMinPct': effectiveMinPct,
      'effectiveMaxPct': effectiveMaxPct,
      'isUbo': isUbo,
      'isConfirmedUbo': isConfirmedUbo,
      'isTerminalOwner': isTerminalOwner,
      'pathCount': pathCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OwnershipStakeDto',
      'ownerId': ownerId.toJson(),
      'ownerName': ownerName,
      'ownerKind': ownerKind.toJson(),
      'effectiveMinPct': effectiveMinPct,
      'effectiveMaxPct': effectiveMaxPct,
      'isUbo': isUbo,
      'isConfirmedUbo': isConfirmedUbo,
      'isTerminalOwner': isTerminalOwner,
      'pathCount': pathCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _OwnershipStakeDtoImpl extends OwnershipStakeDto {
  _OwnershipStakeDtoImpl({
    required _isc.UuidValue ownerId,
    required String ownerName,
    required _iuzzio6g.EntityKind ownerKind,
    required double effectiveMinPct,
    required double effectiveMaxPct,
    required bool isUbo,
    required bool isConfirmedUbo,
    required bool isTerminalOwner,
    required int pathCount,
  }) : super._(
         ownerId: ownerId,
         ownerName: ownerName,
         ownerKind: ownerKind,
         effectiveMinPct: effectiveMinPct,
         effectiveMaxPct: effectiveMaxPct,
         isUbo: isUbo,
         isConfirmedUbo: isConfirmedUbo,
         isTerminalOwner: isTerminalOwner,
         pathCount: pathCount,
       );

  /// Returns a shallow copy of this [OwnershipStakeDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OwnershipStakeDto copyWith({
    _isc.UuidValue? ownerId,
    String? ownerName,
    _iuzzio6g.EntityKind? ownerKind,
    double? effectiveMinPct,
    double? effectiveMaxPct,
    bool? isUbo,
    bool? isConfirmedUbo,
    bool? isTerminalOwner,
    int? pathCount,
  }) {
    return OwnershipStakeDto(
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerKind: ownerKind ?? this.ownerKind,
      effectiveMinPct: effectiveMinPct ?? this.effectiveMinPct,
      effectiveMaxPct: effectiveMaxPct ?? this.effectiveMaxPct,
      isUbo: isUbo ?? this.isUbo,
      isConfirmedUbo: isConfirmedUbo ?? this.isConfirmedUbo,
      isTerminalOwner: isTerminalOwner ?? this.isTerminalOwner,
      pathCount: pathCount ?? this.pathCount,
    );
  }
}
