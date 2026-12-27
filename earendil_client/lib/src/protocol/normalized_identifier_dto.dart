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
import 'identifier_scheme.dart' as _ij72z7n9;

abstract class NormalizedIdentifierDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  NormalizedIdentifierDto._({
    required this.country,
    required this.scheme,
    required this.rawValue,
    required this.normalizedValue,
    required this.isValid,
    this.validationMessage,
  });

  factory NormalizedIdentifierDto({
    required String country,
    required _ij72z7n9.IdentifierScheme scheme,
    required String rawValue,
    required String normalizedValue,
    required bool isValid,
    String? validationMessage,
  }) = _NormalizedIdentifierDtoImpl;

  factory NormalizedIdentifierDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return NormalizedIdentifierDto(
      country: jsonSerialization['country'] as String,
      scheme: _ij72z7n9.IdentifierScheme.fromJson(
        (jsonSerialization['scheme'] as String),
      ),
      rawValue: jsonSerialization['rawValue'] as String,
      normalizedValue: jsonSerialization['normalizedValue'] as String,
      isValid: _isc.BoolJsonExtension.fromJson(jsonSerialization['isValid']),
      validationMessage: jsonSerialization['validationMessage'] as String?,
    );
  }

  String country;

  _ij72z7n9.IdentifierScheme scheme;

  String rawValue;

  String normalizedValue;

  bool isValid;

  String? validationMessage;

  /// Returns a shallow copy of this [NormalizedIdentifierDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  NormalizedIdentifierDto copyWith({
    String? country,
    _ij72z7n9.IdentifierScheme? scheme,
    String? rawValue,
    String? normalizedValue,
    bool? isValid,
    String? validationMessage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NormalizedIdentifierDto',
      'country': country,
      'scheme': scheme.toJson(),
      'rawValue': rawValue,
      'normalizedValue': normalizedValue,
      'isValid': isValid,
      if (validationMessage != null) 'validationMessage': validationMessage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NormalizedIdentifierDto',
      'country': country,
      'scheme': scheme.toJson(),
      'rawValue': rawValue,
      'normalizedValue': normalizedValue,
      'isValid': isValid,
      if (validationMessage != null) 'validationMessage': validationMessage,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NormalizedIdentifierDtoImpl extends NormalizedIdentifierDto {
  _NormalizedIdentifierDtoImpl({
    required String country,
    required _ij72z7n9.IdentifierScheme scheme,
    required String rawValue,
    required String normalizedValue,
    required bool isValid,
    String? validationMessage,
  }) : super._(
         country: country,
         scheme: scheme,
         rawValue: rawValue,
         normalizedValue: normalizedValue,
         isValid: isValid,
         validationMessage: validationMessage,
       );

  /// Returns a shallow copy of this [NormalizedIdentifierDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  NormalizedIdentifierDto copyWith({
    String? country,
    _ij72z7n9.IdentifierScheme? scheme,
    String? rawValue,
    String? normalizedValue,
    bool? isValid,
    Object? validationMessage = _Undefined,
  }) {
    return NormalizedIdentifierDto(
      country: country ?? this.country,
      scheme: scheme ?? this.scheme,
      rawValue: rawValue ?? this.rawValue,
      normalizedValue: normalizedValue ?? this.normalizedValue,
      isValid: isValid ?? this.isValid,
      validationMessage: validationMessage is String?
          ? validationMessage
          : this.validationMessage,
    );
  }
}
