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

abstract class WatchlistEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WatchlistEntry._({
    this.id,
    required this.entityId,
    this.note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) : lastObservedAssertionCount = lastObservedAssertionCount ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory WatchlistEntry({
    _isc.UuidValue? id,
    required _isc.UuidValue entityId,
    String? note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) = _WatchlistEntryImpl;

  factory WatchlistEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return WatchlistEntry(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      entityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      note: jsonSerialization['note'] as String?,
      lastObservedAssertionCount:
          jsonSerialization['lastObservedAssertionCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue entityId;

  String? note;

  int lastObservedAssertionCount;

  DateTime createdAt;

  /// Returns a shallow copy of this [WatchlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WatchlistEntry copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? entityId,
    String? note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WatchlistEntry',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      if (note != null) 'note': note,
      'lastObservedAssertionCount': lastObservedAssertionCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WatchlistEntry',
      if (id != null) 'id': id?.toJson(),
      'entityId': entityId.toJson(),
      if (note != null) 'note': note,
      'lastObservedAssertionCount': lastObservedAssertionCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WatchlistEntryImpl extends WatchlistEntry {
  _WatchlistEntryImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue entityId,
    String? note,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) : super._(
         id: id,
         entityId: entityId,
         note: note,
         lastObservedAssertionCount: lastObservedAssertionCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [WatchlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WatchlistEntry copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? entityId,
    Object? note = _Undefined,
    int? lastObservedAssertionCount,
    DateTime? createdAt,
  }) {
    return WatchlistEntry(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      entityId: entityId ?? this.entityId,
      note: note is String? ? note : this.note,
      lastObservedAssertionCount:
          lastObservedAssertionCount ?? this.lastObservedAssertionCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
