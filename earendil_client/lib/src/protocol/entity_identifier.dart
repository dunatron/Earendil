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

abstract class EntityIdentifier
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EntityIdentifier._({
    this.id,
    required this.entityId,
    required this.country,
    required this.scheme,
    required this.value,
    required this.status,
    bool? isPrimary,
    this.validFrom,
    this.validTo,
    required this.sourceAssertionId,
  }) : isPrimary = isPrimary ?? false;

  factory EntityIdentifier({
    _isc.UuidValue? id,
    required _isc.UuidValue entityId,
    required String country,
    required _ij72z7n9.IdentifierScheme scheme,
    required String value,
    required String status,
    bool? isPrimary,
    DateTime? validFrom,
    DateTime? validTo,
    required _isc.UuidValue sourceAssertionId,
  }) = _EntityIdentifierImpl;

  factory EntityIdentifier.fromJson(Map<String, dynamic> jsonSerialization) {
    return EntityIdentifier(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      entityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      country: jsonSerialization['country'] as String,
      scheme: _ij72z7n9.IdentifierScheme.fromJson(
        (jsonSerialization['scheme'] as String),
      ),
      value: jsonSerialization['value'] as String,
      status: jsonSerialization['status'] as String,
      isPrimary: jsonSerialization['isPrimary'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isPrimary']),
      validFrom: jsonSerialization['validFrom'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['validFrom']),
      validTo: jsonSerialization['validTo'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['validTo']),
      sourceAssertionId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['sourceAssertionId'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue entityId;

  String country;

  _ij72z7n9.IdentifierScheme scheme;

  String value;

  String status;

  bool isPrimary;

  DateTime? validFrom;

  DateTime? validTo;

  _isc.UuidValue sourceAssertionId;

  /// Returns a shallow copy of this [EntityIdentifier]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EntityIdentifier copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? entityId,
    String? country,
    _ij72z7n9.IdentifierScheme? scheme,
    String? value,
    String? status,
    bool? isPrimary,
    DateTime? validFrom = const _isc.$UndefinedDateTime(),
    DateTime? validTo = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? sourceAssertionId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EntityIdentifier',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      'country': country,
      'scheme': scheme.toJson(),
      'value': value,
      'status': status,
      'isPrimary': isPrimary,
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EntityIdentifier',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      'country': country,
      'scheme': scheme.toJson(),
      'value': value,
      'status': status,
      'isPrimary': isPrimary,
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _EntityIdentifierImpl extends EntityIdentifier {
  _EntityIdentifierImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue entityId,
    required String country,
    required _ij72z7n9.IdentifierScheme scheme,
    required String value,
    required String status,
    bool? isPrimary,
    DateTime? validFrom,
    DateTime? validTo,
    required _isc.UuidValue sourceAssertionId,
  }) : super._(
         id: id,
         entityId: entityId,
         country: country,
         scheme: scheme,
         value: value,
         status: status,
         isPrimary: isPrimary,
         validFrom: validFrom,
         validTo: validTo,
         sourceAssertionId: sourceAssertionId,
       );

  /// Returns a shallow copy of this [EntityIdentifier]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EntityIdentifier copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? entityId,
    String? country,
    _ij72z7n9.IdentifierScheme? scheme,
    String? value,
    String? status,
    bool? isPrimary,
    DateTime? validFrom = const _isc.$UndefinedDateTime(),
    DateTime? validTo = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? sourceAssertionId,
  }) {
    return EntityIdentifier(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      entityId: entityId ?? this.entityId,
      country: country ?? this.country,
      scheme: scheme ?? this.scheme,
      value: value ?? this.value,
      status: status ?? this.status,
      isPrimary: isPrimary ?? this.isPrimary,
      validFrom: validFrom is _isc.UndefinedSentinel
          ? this.validFrom
          : validFrom,
      validTo: validTo is _isc.UndefinedSentinel ? this.validTo : validTo,
      sourceAssertionId: sourceAssertionId ?? this.sourceAssertionId,
    );
  }
}
