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

abstract class CanonicalEntity
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CanonicalEntity._({
    this.id,
    required this.canonicalName,
    this.legalForm,
    required this.primaryJurisdiction,
    required this.status,
    required this.entityKind,
    this.incorporatedAt,
    this.dissolvedAt,
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : privacySuppressed = privacySuppressed ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory CanonicalEntity({
    _isc.UuidValue? id,
    required String canonicalName,
    String? legalForm,
    required String primaryJurisdiction,
    required String status,
    required _iuzzio6g.EntityKind entityKind,
    DateTime? incorporatedAt,
    DateTime? dissolvedAt,
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _CanonicalEntityImpl;

  factory CanonicalEntity.fromJson(Map<String, dynamic> jsonSerialization) {
    return CanonicalEntity(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      canonicalName: jsonSerialization['canonicalName'] as String,
      legalForm: jsonSerialization['legalForm'] as String?,
      primaryJurisdiction: jsonSerialization['primaryJurisdiction'] as String,
      status: jsonSerialization['status'] as String,
      entityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['entityKind'] as String),
      ),
      incorporatedAt: jsonSerialization['incorporatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['incorporatedAt'],
            ),
      dissolvedAt: jsonSerialization['dissolvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['dissolvedAt'],
            ),
      privacySuppressed: jsonSerialization['privacySuppressed'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['privacySuppressed'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  String canonicalName;

  String? legalForm;

  String primaryJurisdiction;

  String status;

  _iuzzio6g.EntityKind entityKind;

  DateTime? incorporatedAt;

  DateTime? dissolvedAt;

  bool privacySuppressed;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [CanonicalEntity]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CanonicalEntity copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    String? canonicalName,
    String? legalForm,
    String? primaryJurisdiction,
    String? status,
    _iuzzio6g.EntityKind? entityKind,
    DateTime? incorporatedAt = const _isc.$UndefinedDateTime(),
    DateTime? dissolvedAt = const _isc.$UndefinedDateTime(),
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CanonicalEntity',
      if (id != null) 'id': id?.toJson(),
      'canonicalName': canonicalName,
      if (legalForm != null) 'legalForm': legalForm,
      'primaryJurisdiction': primaryJurisdiction,
      'status': status,
      'entityKind': entityKind.toJson(),
      if (incorporatedAt != null) 'incorporatedAt': incorporatedAt?.toJson(),
      if (dissolvedAt != null) 'dissolvedAt': dissolvedAt?.toJson(),
      'privacySuppressed': privacySuppressed,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CanonicalEntity',
      if (id != null) 'id': id?.toJson(),
      'canonicalName': canonicalName,
      if (legalForm != null) 'legalForm': legalForm,
      'primaryJurisdiction': primaryJurisdiction,
      'status': status,
      'entityKind': entityKind.toJson(),
      if (incorporatedAt != null) 'incorporatedAt': incorporatedAt?.toJson(),
      if (dissolvedAt != null) 'dissolvedAt': dissolvedAt?.toJson(),
      'privacySuppressed': privacySuppressed,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CanonicalEntityImpl extends CanonicalEntity {
  _CanonicalEntityImpl({
    _isc.UuidValue? id,
    required String canonicalName,
    String? legalForm,
    required String primaryJurisdiction,
    required String status,
    required _iuzzio6g.EntityKind entityKind,
    DateTime? incorporatedAt,
    DateTime? dissolvedAt,
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         canonicalName: canonicalName,
         legalForm: legalForm,
         primaryJurisdiction: primaryJurisdiction,
         status: status,
         entityKind: entityKind,
         incorporatedAt: incorporatedAt,
         dissolvedAt: dissolvedAt,
         privacySuppressed: privacySuppressed,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CanonicalEntity]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CanonicalEntity copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    String? canonicalName,
    Object? legalForm = _Undefined,
    String? primaryJurisdiction,
    String? status,
    _iuzzio6g.EntityKind? entityKind,
    DateTime? incorporatedAt = const _isc.$UndefinedDateTime(),
    DateTime? dissolvedAt = const _isc.$UndefinedDateTime(),
    bool? privacySuppressed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CanonicalEntity(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      canonicalName: canonicalName ?? this.canonicalName,
      legalForm: legalForm is String? ? legalForm : this.legalForm,
      primaryJurisdiction: primaryJurisdiction ?? this.primaryJurisdiction,
      status: status ?? this.status,
      entityKind: entityKind ?? this.entityKind,
      incorporatedAt: incorporatedAt is _isc.UndefinedSentinel
          ? this.incorporatedAt
          : incorporatedAt,
      dissolvedAt: dissolvedAt is _isc.UndefinedSentinel
          ? this.dissolvedAt
          : dissolvedAt,
      privacySuppressed: privacySuppressed ?? this.privacySuppressed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
