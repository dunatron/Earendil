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

abstract class WatchlistItemDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WatchlistItemDto._({
    required this.id,
    required this.entityId,
    required this.canonicalName,
    required this.entityKind,
    required this.primaryJurisdiction,
    this.primaryIdentifier,
    this.note,
    required this.lastObservedAssertionCount,
    required this.currentAssertionCount,
    required this.createdAt,
  });

  factory WatchlistItemDto({
    required _isc.UuidValue id,
    required _isc.UuidValue entityId,
    required String canonicalName,
    required _iuzzio6g.EntityKind entityKind,
    required String primaryJurisdiction,
    String? primaryIdentifier,
    String? note,
    required int lastObservedAssertionCount,
    required int currentAssertionCount,
    required DateTime createdAt,
  }) = _WatchlistItemDtoImpl;

  factory WatchlistItemDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return WatchlistItemDto(
      id: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      entityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      canonicalName: jsonSerialization['canonicalName'] as String,
      entityKind: _iuzzio6g.EntityKind.fromJson(
        (jsonSerialization['entityKind'] as String),
      ),
      primaryJurisdiction: jsonSerialization['primaryJurisdiction'] as String,
      primaryIdentifier: jsonSerialization['primaryIdentifier'] as String?,
      note: jsonSerialization['note'] as String?,
      lastObservedAssertionCount:
          jsonSerialization['lastObservedAssertionCount'] as int,
      currentAssertionCount: jsonSerialization['currentAssertionCount'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  _isc.UuidValue id;

  _isc.UuidValue entityId;

  String canonicalName;

  _iuzzio6g.EntityKind entityKind;

  String primaryJurisdiction;

  String? primaryIdentifier;

  String? note;

  int lastObservedAssertionCount;

  int currentAssertionCount;

  DateTime createdAt;

  /// Returns a shallow copy of this [WatchlistItemDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WatchlistItemDto copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? entityId,
    String? canonicalName,
    _iuzzio6g.EntityKind? entityKind,
    String? primaryJurisdiction,
    String? primaryIdentifier,
    String? note,
    int? lastObservedAssertionCount,
    int? currentAssertionCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WatchlistItemDto',
      'id': id.toJson(),
      'entityId': entityId.toJson(),
      'canonicalName': canonicalName,
      'entityKind': entityKind.toJson(),
      'primaryJurisdiction': primaryJurisdiction,
      if (primaryIdentifier != null) 'primaryIdentifier': primaryIdentifier,
      if (note != null) 'note': note,
      'lastObservedAssertionCount': lastObservedAssertionCount,
      'currentAssertionCount': currentAssertionCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WatchlistItemDto',
      'id': id.toJson(),
      'entityId': entityId.toJson(),
      'canonicalName': canonicalName,
      'entityKind': entityKind.toJson(),
      'primaryJurisdiction': primaryJurisdiction,
      if (primaryIdentifier != null) 'primaryIdentifier': primaryIdentifier,
      if (note != null) 'note': note,
      'lastObservedAssertionCount': lastObservedAssertionCount,
      'currentAssertionCount': currentAssertionCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WatchlistItemDtoImpl extends WatchlistItemDto {
  _WatchlistItemDtoImpl({
    required _isc.UuidValue id,
    required _isc.UuidValue entityId,
    required String canonicalName,
    required _iuzzio6g.EntityKind entityKind,
    required String primaryJurisdiction,
    String? primaryIdentifier,
    String? note,
    required int lastObservedAssertionCount,
    required int currentAssertionCount,
    required DateTime createdAt,
  }) : super._(
         id: id,
         entityId: entityId,
         canonicalName: canonicalName,
         entityKind: entityKind,
         primaryJurisdiction: primaryJurisdiction,
         primaryIdentifier: primaryIdentifier,
         note: note,
         lastObservedAssertionCount: lastObservedAssertionCount,
         currentAssertionCount: currentAssertionCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [WatchlistItemDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WatchlistItemDto copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? entityId,
    String? canonicalName,
    _iuzzio6g.EntityKind? entityKind,
    String? primaryJurisdiction,
    Object? primaryIdentifier = _Undefined,
    Object? note = _Undefined,
    int? lastObservedAssertionCount,
    int? currentAssertionCount,
    DateTime? createdAt,
  }) {
    return WatchlistItemDto(
      id: id ?? this.id,
      entityId: entityId ?? this.entityId,
      canonicalName: canonicalName ?? this.canonicalName,
      entityKind: entityKind ?? this.entityKind,
      primaryJurisdiction: primaryJurisdiction ?? this.primaryJurisdiction,
      primaryIdentifier: primaryIdentifier is String?
          ? primaryIdentifier
          : this.primaryIdentifier,
      note: note is String? ? note : this.note,
      lastObservedAssertionCount:
          lastObservedAssertionCount ?? this.lastObservedAssertionCount,
      currentAssertionCount:
          currentAssertionCount ?? this.currentAssertionCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
