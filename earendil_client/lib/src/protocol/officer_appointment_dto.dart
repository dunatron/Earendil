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

abstract class OfficerAppointmentDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OfficerAppointmentDto._({
    required this.officerId,
    required this.officerName,
    required this.officerKind,
    required this.companyId,
    required this.companyName,
    this.roleBasis,
  });

  factory OfficerAppointmentDto({
    required _isc.UuidValue officerId,
    required String officerName,
    required _iuzzio6g.EntityKind officerKind,
    required _isc.UuidValue companyId,
    required String companyName,
    String? roleBasis,
  }) = _OfficerAppointmentDtoImpl;

  factory OfficerAppointmentDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return OfficerAppointmentDto(
      officerId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['officerId'],
      ),
      officerName: jsonSerialization['officerName'] as String,
      officerKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['officerKind'] as String),
      ),
      companyId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['companyId'],
      ),
      companyName: jsonSerialization['companyName'] as String,
      roleBasis: jsonSerialization['roleBasis'] as String?,
    );
  }

  _isc.UuidValue officerId;

  String officerName;

  _iuzzio6g.EntityKind officerKind;

  _isc.UuidValue companyId;

  String companyName;

  String? roleBasis;

  /// Returns a shallow copy of this [OfficerAppointmentDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OfficerAppointmentDto copyWith({
    _isc.UuidValue? officerId,
    String? officerName,
    _iuzzio6g.EntityKind? officerKind,
    _isc.UuidValue? companyId,
    String? companyName,
    String? roleBasis,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OfficerAppointmentDto',
      'officerId': officerId.toJson(),
      'officerName': officerName,
      'officerKind': officerKind.toJson(),
      'companyId': companyId.toJson(),
      'companyName': companyName,
      if (roleBasis != null) 'roleBasis': roleBasis,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OfficerAppointmentDto',
      'officerId': officerId.toJson(),
      'officerName': officerName,
      'officerKind': officerKind.toJson(),
      'companyId': companyId.toJson(),
      'companyName': companyName,
      if (roleBasis != null) 'roleBasis': roleBasis,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OfficerAppointmentDtoImpl extends OfficerAppointmentDto {
  _OfficerAppointmentDtoImpl({
    required _isc.UuidValue officerId,
    required String officerName,
    required _iuzzio6g.EntityKind officerKind,
    required _isc.UuidValue companyId,
    required String companyName,
    String? roleBasis,
  }) : super._(
         officerId: officerId,
         officerName: officerName,
         officerKind: officerKind,
         companyId: companyId,
         companyName: companyName,
         roleBasis: roleBasis,
       );

  /// Returns a shallow copy of this [OfficerAppointmentDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OfficerAppointmentDto copyWith({
    _isc.UuidValue? officerId,
    String? officerName,
    _iuzzio6g.EntityKind? officerKind,
    _isc.UuidValue? companyId,
    String? companyName,
    Object? roleBasis = _Undefined,
  }) {
    return OfficerAppointmentDto(
      officerId: officerId ?? this.officerId,
      officerName: officerName ?? this.officerName,
      officerKind: officerKind ?? this.officerKind,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      roleBasis: roleBasis is String? ? roleBasis : this.roleBasis,
    );
  }
}
