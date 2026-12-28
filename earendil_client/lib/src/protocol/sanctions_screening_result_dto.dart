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
import 'sanctions_match_dto.dart' as _ifj5fb5b;

abstract class SanctionsScreeningResultDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SanctionsScreeningResultDto._({
    required this.queryLabel,
    required this.screenedEntitiesCount,
    required this.totalSdnEntries,
    required this.listSha256,
    required this.licenseId,
    required this.sourceUrl,
    required this.checkedAt,
    required this.isClear,
    required this.matches,
    this.sourcesSummary,
  });

  factory SanctionsScreeningResultDto({
    required String queryLabel,
    required int screenedEntitiesCount,
    required int totalSdnEntries,
    required String listSha256,
    required String licenseId,
    required String sourceUrl,
    required DateTime checkedAt,
    required bool isClear,
    required List<_ifj5fb5b.SanctionsMatchDto> matches,
    String? sourcesSummary,
  }) = _SanctionsScreeningResultDtoImpl;

  factory SanctionsScreeningResultDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return SanctionsScreeningResultDto(
      queryLabel: jsonSerialization['queryLabel'] as String,
      screenedEntitiesCount: jsonSerialization['screenedEntitiesCount'] as int,
      totalSdnEntries: jsonSerialization['totalSdnEntries'] as int,
      listSha256: jsonSerialization['listSha256'] as String,
      licenseId: jsonSerialization['licenseId'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      checkedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['checkedAt'],
      ),
      isClear: _isc.BoolJsonExtension.fromJson(jsonSerialization['isClear']),
      matches: _ipm9jxgq.Protocol()
          .deserialize<List<_ifj5fb5b.SanctionsMatchDto>>(
            jsonSerialization['matches'],
          ),
      sourcesSummary: jsonSerialization['sourcesSummary'] as String?,
    );
  }

  String queryLabel;

  int screenedEntitiesCount;

  int totalSdnEntries;

  String listSha256;

  String licenseId;

  String sourceUrl;

  DateTime checkedAt;

  bool isClear;

  List<_ifj5fb5b.SanctionsMatchDto> matches;

  String? sourcesSummary;

  /// Returns a shallow copy of this [SanctionsScreeningResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SanctionsScreeningResultDto copyWith({
    String? queryLabel,
    int? screenedEntitiesCount,
    int? totalSdnEntries,
    String? listSha256,
    String? licenseId,
    String? sourceUrl,
    DateTime? checkedAt,
    bool? isClear,
    List<_ifj5fb5b.SanctionsMatchDto>? matches,
    String? sourcesSummary,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SanctionsScreeningResultDto',
      'queryLabel': queryLabel,
      'screenedEntitiesCount': screenedEntitiesCount,
      'totalSdnEntries': totalSdnEntries,
      'listSha256': listSha256,
      'licenseId': licenseId,
      'sourceUrl': sourceUrl,
      'checkedAt': checkedAt.toJson(),
      'isClear': isClear,
      'matches': matches.toJson(valueToJson: (v) => v.toJson()),
      if (sourcesSummary != null) 'sourcesSummary': sourcesSummary,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SanctionsScreeningResultDto',
      'queryLabel': queryLabel,
      'screenedEntitiesCount': screenedEntitiesCount,
      'totalSdnEntries': totalSdnEntries,
      'listSha256': listSha256,
      'licenseId': licenseId,
      'sourceUrl': sourceUrl,
      'checkedAt': checkedAt.toJson(),
      'isClear': isClear,
      'matches': matches.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (sourcesSummary != null) 'sourcesSummary': sourcesSummary,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SanctionsScreeningResultDtoImpl extends SanctionsScreeningResultDto {
  _SanctionsScreeningResultDtoImpl({
    required String queryLabel,
    required int screenedEntitiesCount,
    required int totalSdnEntries,
    required String listSha256,
    required String licenseId,
    required String sourceUrl,
    required DateTime checkedAt,
    required bool isClear,
    required List<_ifj5fb5b.SanctionsMatchDto> matches,
    String? sourcesSummary,
  }) : super._(
         queryLabel: queryLabel,
         screenedEntitiesCount: screenedEntitiesCount,
         totalSdnEntries: totalSdnEntries,
         listSha256: listSha256,
         licenseId: licenseId,
         sourceUrl: sourceUrl,
         checkedAt: checkedAt,
         isClear: isClear,
         matches: matches,
         sourcesSummary: sourcesSummary,
       );

  /// Returns a shallow copy of this [SanctionsScreeningResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SanctionsScreeningResultDto copyWith({
    String? queryLabel,
    int? screenedEntitiesCount,
    int? totalSdnEntries,
    String? listSha256,
    String? licenseId,
    String? sourceUrl,
    DateTime? checkedAt,
    bool? isClear,
    List<_ifj5fb5b.SanctionsMatchDto>? matches,
    Object? sourcesSummary = _Undefined,
  }) {
    return SanctionsScreeningResultDto(
      queryLabel: queryLabel ?? this.queryLabel,
      screenedEntitiesCount:
          screenedEntitiesCount ?? this.screenedEntitiesCount,
      totalSdnEntries: totalSdnEntries ?? this.totalSdnEntries,
      listSha256: listSha256 ?? this.listSha256,
      licenseId: licenseId ?? this.licenseId,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      checkedAt: checkedAt ?? this.checkedAt,
      isClear: isClear ?? this.isClear,
      matches: matches ?? this.matches.map((e0) => e0.copyWith()).toList(),
      sourcesSummary: sourcesSummary is String?
          ? sourcesSummary
          : this.sourcesSummary,
    );
  }
}
