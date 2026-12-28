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
import 'package:earendil_client/src/protocol/protocol.dart' as _ipm9jxgq;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'watchlist_screening_item_dto.dart' as _i8sgnsxd;

abstract class WatchlistScreeningResultDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WatchlistScreeningResultDto._({
    required this.totalWatched,
    required this.clearCount,
    required this.flaggedCount,
    required this.totalSanctionsEntries,
    required this.sourcesSummary,
    required this.licenseId,
    required this.checkedAt,
    required this.items,
  });

  factory WatchlistScreeningResultDto({
    required int totalWatched,
    required int clearCount,
    required int flaggedCount,
    required int totalSanctionsEntries,
    required String sourcesSummary,
    required String licenseId,
    required DateTime checkedAt,
    required List<_i8sgnsxd.WatchlistScreeningItemDto> items,
  }) = _WatchlistScreeningResultDtoImpl;

  factory WatchlistScreeningResultDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return WatchlistScreeningResultDto(
      totalWatched: jsonSerialization['totalWatched'] as int,
      clearCount: jsonSerialization['clearCount'] as int,
      flaggedCount: jsonSerialization['flaggedCount'] as int,
      totalSanctionsEntries: jsonSerialization['totalSanctionsEntries'] as int,
      sourcesSummary: jsonSerialization['sourcesSummary'] as String,
      licenseId: jsonSerialization['licenseId'] as String,
      checkedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['checkedAt'],
      ),
      items: _ipm9jxgq.Protocol()
          .deserialize<List<_i8sgnsxd.WatchlistScreeningItemDto>>(
            jsonSerialization['items'],
          ),
    );
  }

  int totalWatched;

  int clearCount;

  int flaggedCount;

  int totalSanctionsEntries;

  String sourcesSummary;

  String licenseId;

  DateTime checkedAt;

  List<_i8sgnsxd.WatchlistScreeningItemDto> items;

  /// Returns a shallow copy of this [WatchlistScreeningResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WatchlistScreeningResultDto copyWith({
    int? totalWatched,
    int? clearCount,
    int? flaggedCount,
    int? totalSanctionsEntries,
    String? sourcesSummary,
    String? licenseId,
    DateTime? checkedAt,
    List<_i8sgnsxd.WatchlistScreeningItemDto>? items,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WatchlistScreeningResultDto',
      'totalWatched': totalWatched,
      'clearCount': clearCount,
      'flaggedCount': flaggedCount,
      'totalSanctionsEntries': totalSanctionsEntries,
      'sourcesSummary': sourcesSummary,
      'licenseId': licenseId,
      'checkedAt': checkedAt.toJson(),
      'items': items.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WatchlistScreeningResultDto',
      'totalWatched': totalWatched,
      'clearCount': clearCount,
      'flaggedCount': flaggedCount,
      'totalSanctionsEntries': totalSanctionsEntries,
      'sourcesSummary': sourcesSummary,
      'licenseId': licenseId,
      'checkedAt': checkedAt.toJson(),
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _WatchlistScreeningResultDtoImpl extends WatchlistScreeningResultDto {
  _WatchlistScreeningResultDtoImpl({
    required int totalWatched,
    required int clearCount,
    required int flaggedCount,
    required int totalSanctionsEntries,
    required String sourcesSummary,
    required String licenseId,
    required DateTime checkedAt,
    required List<_i8sgnsxd.WatchlistScreeningItemDto> items,
  }) : super._(
         totalWatched: totalWatched,
         clearCount: clearCount,
         flaggedCount: flaggedCount,
         totalSanctionsEntries: totalSanctionsEntries,
         sourcesSummary: sourcesSummary,
         licenseId: licenseId,
         checkedAt: checkedAt,
         items: items,
       );

  /// Returns a shallow copy of this [WatchlistScreeningResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WatchlistScreeningResultDto copyWith({
    int? totalWatched,
    int? clearCount,
    int? flaggedCount,
    int? totalSanctionsEntries,
    String? sourcesSummary,
    String? licenseId,
    DateTime? checkedAt,
    List<_i8sgnsxd.WatchlistScreeningItemDto>? items,
  }) {
    return WatchlistScreeningResultDto(
      totalWatched: totalWatched ?? this.totalWatched,
      clearCount: clearCount ?? this.clearCount,
      flaggedCount: flaggedCount ?? this.flaggedCount,
      totalSanctionsEntries:
          totalSanctionsEntries ?? this.totalSanctionsEntries,
      sourcesSummary: sourcesSummary ?? this.sourcesSummary,
      licenseId: licenseId ?? this.licenseId,
      checkedAt: checkedAt ?? this.checkedAt,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
    );
  }
}
