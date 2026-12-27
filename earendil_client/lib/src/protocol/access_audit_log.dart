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

abstract class AccessAuditLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AccessAuditLog._({
    this.id,
    required this.actorRef,
    required this.action,
    this.targetEntityId,
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) : containsNaturalPersonPii = containsNaturalPersonPii ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory AccessAuditLog({
    _isc.UuidValue? id,
    required String actorRef,
    required String action,
    _isc.UuidValue? targetEntityId,
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) = _AccessAuditLogImpl;

  factory AccessAuditLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return AccessAuditLog(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      actorRef: jsonSerialization['actorRef'] as String,
      action: jsonSerialization['action'] as String,
      targetEntityId: jsonSerialization['targetEntityId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['targetEntityId'],
            ),
      containsNaturalPersonPii:
          jsonSerialization['containsNaturalPersonPii'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['containsNaturalPersonPii'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  String actorRef;

  String action;

  _isc.UuidValue? targetEntityId;

  bool containsNaturalPersonPii;

  DateTime createdAt;

  /// Returns a shallow copy of this [AccessAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AccessAuditLog copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    String? actorRef,
    String? action,
    _isc.UuidValue? targetEntityId = const _isc.$UndefinedUuidValue(),
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AccessAuditLog',
      if (id != null) 'id': id?.toJson(),
      'actorRef': actorRef,
      'action': action,
      if (targetEntityId != null) 'targetEntityId': targetEntityId?.toJson(),
      'containsNaturalPersonPii': containsNaturalPersonPii,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AccessAuditLog',
      if (id != null) 'id': id?.toJson(),
      'actorRef': actorRef,
      'action': action,
      if (targetEntityId != null) 'targetEntityId': targetEntityId?.toJson(),
      'containsNaturalPersonPii': containsNaturalPersonPii,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AccessAuditLogImpl extends AccessAuditLog {
  _AccessAuditLogImpl({
    _isc.UuidValue? id,
    required String actorRef,
    required String action,
    _isc.UuidValue? targetEntityId,
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) : super._(
         id: id,
         actorRef: actorRef,
         action: action,
         targetEntityId: targetEntityId,
         containsNaturalPersonPii: containsNaturalPersonPii,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AccessAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AccessAuditLog copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    String? actorRef,
    String? action,
    _isc.UuidValue? targetEntityId = const _isc.$UndefinedUuidValue(),
    bool? containsNaturalPersonPii,
    DateTime? createdAt,
  }) {
    return AccessAuditLog(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      actorRef: actorRef ?? this.actorRef,
      action: action ?? this.action,
      targetEntityId: targetEntityId is _isc.UndefinedSentinel
          ? this.targetEntityId
          : targetEntityId,
      containsNaturalPersonPii:
          containsNaturalPersonPii ?? this.containsNaturalPersonPii,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
