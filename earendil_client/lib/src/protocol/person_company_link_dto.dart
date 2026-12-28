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

abstract class PersonCompanyLinkDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PersonCompanyLinkDto._({
    required this.companyId,
    required this.companyName,
    required this.jurisdiction,
    required this.isDirectorOrOfficer,
    required this.effectiveMinPct,
    required this.effectiveMaxPct,
    required this.isUbo,
    this.roleLabel,
    this.roleDetail,
  });

  factory PersonCompanyLinkDto({
    required _isc.UuidValue companyId,
    required String companyName,
    required String jurisdiction,
    required bool isDirectorOrOfficer,
    required double effectiveMinPct,
    required double effectiveMaxPct,
    required bool isUbo,
    String? roleLabel,
    String? roleDetail,
  }) = _PersonCompanyLinkDtoImpl;

  factory PersonCompanyLinkDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PersonCompanyLinkDto(
      companyId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['companyId'],
      ),
      companyName: jsonSerialization['companyName'] as String,
      jurisdiction: jsonSerialization['jurisdiction'] as String,
      isDirectorOrOfficer: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isDirectorOrOfficer'],
      ),
      effectiveMinPct: (jsonSerialization['effectiveMinPct'] as num).toDouble(),
      effectiveMaxPct: (jsonSerialization['effectiveMaxPct'] as num).toDouble(),
      isUbo: _isc.BoolJsonExtension.fromJson(jsonSerialization['isUbo']),
      roleLabel: jsonSerialization['roleLabel'] as String?,
      roleDetail: jsonSerialization['roleDetail'] as String?,
    );
  }

  _isc.UuidValue companyId;

  String companyName;

  String jurisdiction;

  bool isDirectorOrOfficer;

  double effectiveMinPct;

  double effectiveMaxPct;

  bool isUbo;

  String? roleLabel;

  String? roleDetail;

  /// Returns a shallow copy of this [PersonCompanyLinkDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PersonCompanyLinkDto copyWith({
    _isc.UuidValue? companyId,
    String? companyName,
    String? jurisdiction,
    bool? isDirectorOrOfficer,
    double? effectiveMinPct,
    double? effectiveMaxPct,
    bool? isUbo,
    String? roleLabel,
    String? roleDetail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PersonCompanyLinkDto',
      'companyId': companyId.toJson(),
      'companyName': companyName,
      'jurisdiction': jurisdiction,
      'isDirectorOrOfficer': isDirectorOrOfficer,
      'effectiveMinPct': effectiveMinPct,
      'effectiveMaxPct': effectiveMaxPct,
      'isUbo': isUbo,
      if (roleLabel != null) 'roleLabel': roleLabel,
      if (roleDetail != null) 'roleDetail': roleDetail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PersonCompanyLinkDto',
      'companyId': companyId.toJson(),
      'companyName': companyName,
      'jurisdiction': jurisdiction,
      'isDirectorOrOfficer': isDirectorOrOfficer,
      'effectiveMinPct': effectiveMinPct,
      'effectiveMaxPct': effectiveMaxPct,
      'isUbo': isUbo,
      if (roleLabel != null) 'roleLabel': roleLabel,
      if (roleDetail != null) 'roleDetail': roleDetail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PersonCompanyLinkDtoImpl extends PersonCompanyLinkDto {
  _PersonCompanyLinkDtoImpl({
    required _isc.UuidValue companyId,
    required String companyName,
    required String jurisdiction,
    required bool isDirectorOrOfficer,
    required double effectiveMinPct,
    required double effectiveMaxPct,
    required bool isUbo,
    String? roleLabel,
    String? roleDetail,
  }) : super._(
         companyId: companyId,
         companyName: companyName,
         jurisdiction: jurisdiction,
         isDirectorOrOfficer: isDirectorOrOfficer,
         effectiveMinPct: effectiveMinPct,
         effectiveMaxPct: effectiveMaxPct,
         isUbo: isUbo,
         roleLabel: roleLabel,
         roleDetail: roleDetail,
       );

  /// Returns a shallow copy of this [PersonCompanyLinkDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PersonCompanyLinkDto copyWith({
    _isc.UuidValue? companyId,
    String? companyName,
    String? jurisdiction,
    bool? isDirectorOrOfficer,
    double? effectiveMinPct,
    double? effectiveMaxPct,
    bool? isUbo,
    Object? roleLabel = _Undefined,
    Object? roleDetail = _Undefined,
  }) {
    return PersonCompanyLinkDto(
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      jurisdiction: jurisdiction ?? this.jurisdiction,
      isDirectorOrOfficer: isDirectorOrOfficer ?? this.isDirectorOrOfficer,
      effectiveMinPct: effectiveMinPct ?? this.effectiveMinPct,
      effectiveMaxPct: effectiveMaxPct ?? this.effectiveMaxPct,
      isUbo: isUbo ?? this.isUbo,
      roleLabel: roleLabel is String? ? roleLabel : this.roleLabel,
      roleDetail: roleDetail is String? ? roleDetail : this.roleDetail,
    );
  }
}
