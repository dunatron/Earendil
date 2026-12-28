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

abstract class AsicIngestSummaryDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AsicIngestSummaryDto._({
    required this.ingestedCount,
    required this.skippedInvalidCount,
    required this.entityIds,
    required this.importedEntityNames,
    required this.payloadSha256,
    required this.licenseId,
  });

  factory AsicIngestSummaryDto({
    required int ingestedCount,
    required int skippedInvalidCount,
    required List<_isc.UuidValue> entityIds,
    required List<String> importedEntityNames,
    required String payloadSha256,
    required String licenseId,
  }) = _AsicIngestSummaryDtoImpl;

  factory AsicIngestSummaryDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AsicIngestSummaryDto(
      ingestedCount: jsonSerialization['ingestedCount'] as int,
      skippedInvalidCount: jsonSerialization['skippedInvalidCount'] as int,
      entityIds: _ipm9jxgq.Protocol().deserialize<List<_isc.UuidValue>>(
        jsonSerialization['entityIds'],
      ),
      importedEntityNames: _ipm9jxgq.Protocol().deserialize<List<String>>(
        jsonSerialization['importedEntityNames'],
      ),
      payloadSha256: jsonSerialization['payloadSha256'] as String,
      licenseId: jsonSerialization['licenseId'] as String,
    );
  }

  int ingestedCount;

  int skippedInvalidCount;

  List<_isc.UuidValue> entityIds;

  List<String> importedEntityNames;

  String payloadSha256;

  String licenseId;

  /// Returns a shallow copy of this [AsicIngestSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AsicIngestSummaryDto copyWith({
    int? ingestedCount,
    int? skippedInvalidCount,
    List<_isc.UuidValue>? entityIds,
    List<String>? importedEntityNames,
    String? payloadSha256,
    String? licenseId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AsicIngestSummaryDto',
      'ingestedCount': ingestedCount,
      'skippedInvalidCount': skippedInvalidCount,
      'entityIds': entityIds.toJson(valueToJson: (v) => v.toJson()),
      'importedEntityNames': importedEntityNames.toJson(),
      'payloadSha256': payloadSha256,
      'licenseId': licenseId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AsicIngestSummaryDto',
      'ingestedCount': ingestedCount,
      'skippedInvalidCount': skippedInvalidCount,
      'entityIds': entityIds.toJson(valueToJson: (v) => v.toJson()),
      'importedEntityNames': importedEntityNames.toJson(),
      'payloadSha256': payloadSha256,
      'licenseId': licenseId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AsicIngestSummaryDtoImpl extends AsicIngestSummaryDto {
  _AsicIngestSummaryDtoImpl({
    required int ingestedCount,
    required int skippedInvalidCount,
    required List<_isc.UuidValue> entityIds,
    required List<String> importedEntityNames,
    required String payloadSha256,
    required String licenseId,
  }) : super._(
         ingestedCount: ingestedCount,
         skippedInvalidCount: skippedInvalidCount,
         entityIds: entityIds,
         importedEntityNames: importedEntityNames,
         payloadSha256: payloadSha256,
         licenseId: licenseId,
       );

  /// Returns a shallow copy of this [AsicIngestSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AsicIngestSummaryDto copyWith({
    int? ingestedCount,
    int? skippedInvalidCount,
    List<_isc.UuidValue>? entityIds,
    List<String>? importedEntityNames,
    String? payloadSha256,
    String? licenseId,
  }) {
    return AsicIngestSummaryDto(
      ingestedCount: ingestedCount ?? this.ingestedCount,
      skippedInvalidCount: skippedInvalidCount ?? this.skippedInvalidCount,
      entityIds: entityIds ?? this.entityIds.map((e0) => e0).toList(),
      importedEntityNames:
          importedEntityNames ??
          this.importedEntityNames.map((e0) => e0).toList(),
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      licenseId: licenseId ?? this.licenseId,
    );
  }
}
