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
import 'package:serverpod/serverpod.dart' as _is;

abstract class WatchlistScreeningItemDto
    implements _is.SerializableModel, _is.ProtocolSerialization {
  WatchlistScreeningItemDto._({
    required this.entityId,
    required this.canonicalName,
    required this.isClear,
    required this.matchCount,
    this.topMatchSummary,
    this.topConfidence,
  });

  factory WatchlistScreeningItemDto({
    required _is.UuidValue entityId,
    required String canonicalName,
    required bool isClear,
    required int matchCount,
    String? topMatchSummary,
    double? topConfidence,
  }) = _WatchlistScreeningItemDtoImpl;

  factory WatchlistScreeningItemDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return WatchlistScreeningItemDto(
      entityId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['entityId'],
      ),
      canonicalName: jsonSerialization['canonicalName'] as String,
      isClear: _is.BoolJsonExtension.fromJson(jsonSerialization['isClear']),
      matchCount: jsonSerialization['matchCount'] as int,
      topMatchSummary: jsonSerialization['topMatchSummary'] as String?,
      topConfidence: (jsonSerialization['topConfidence'] as num?)?.toDouble(),
    );
  }

  _is.UuidValue entityId;

  String canonicalName;

  bool isClear;

  int matchCount;

  String? topMatchSummary;

  double? topConfidence;

  /// Returns a shallow copy of this [WatchlistScreeningItemDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WatchlistScreeningItemDto copyWith({
    _is.UuidValue? entityId,
    String? canonicalName,
    bool? isClear,
    int? matchCount,
    String? topMatchSummary,
    double? topConfidence,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WatchlistScreeningItemDto',
      'entityId': entityId.toJson(),
      'canonicalName': canonicalName,
      'isClear': isClear,
      'matchCount': matchCount,
      if (topMatchSummary != null) 'topMatchSummary': topMatchSummary,
      if (topConfidence != null) 'topConfidence': topConfidence,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WatchlistScreeningItemDto',
      'entityId': entityId.toJson(),
      'canonicalName': canonicalName,
      'isClear': isClear,
      'matchCount': matchCount,
      if (topMatchSummary != null) 'topMatchSummary': topMatchSummary,
      if (topConfidence != null) 'topConfidence': topConfidence,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WatchlistScreeningItemDtoImpl extends WatchlistScreeningItemDto {
  _WatchlistScreeningItemDtoImpl({
    required _is.UuidValue entityId,
    required String canonicalName,
    required bool isClear,
    required int matchCount,
    String? topMatchSummary,
    double? topConfidence,
  }) : super._(
         entityId: entityId,
         canonicalName: canonicalName,
         isClear: isClear,
         matchCount: matchCount,
         topMatchSummary: topMatchSummary,
         topConfidence: topConfidence,
       );

  /// Returns a shallow copy of this [WatchlistScreeningItemDto]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WatchlistScreeningItemDto copyWith({
    _is.UuidValue? entityId,
    String? canonicalName,
    bool? isClear,
    int? matchCount,
    Object? topMatchSummary = _Undefined,
    Object? topConfidence = _Undefined,
  }) {
    return WatchlistScreeningItemDto(
      entityId: entityId ?? this.entityId,
      canonicalName: canonicalName ?? this.canonicalName,
      isClear: isClear ?? this.isClear,
      matchCount: matchCount ?? this.matchCount,
      topMatchSummary: topMatchSummary is String?
          ? topMatchSummary
          : this.topMatchSummary,
      topConfidence: topConfidence is double?
          ? topConfidence
          : this.topConfidence,
    );
  }
}
