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

abstract class SourceAssertion
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SourceAssertion._({
    this.id,
    required this.sourceRegistry,
    required this.sourceUrl,
    required this.payloadSha256,
    required this.rawPayloadJson,
    required this.licenseId,
    required this.observedAt,
    DateTime? ingestedAt,
  }) : ingestedAt = ingestedAt ?? DateTime.now();

  factory SourceAssertion({
    _isc.UuidValue? id,
    required String sourceRegistry,
    required String sourceUrl,
    required String payloadSha256,
    required String rawPayloadJson,
    required String licenseId,
    required DateTime observedAt,
    DateTime? ingestedAt,
  }) = _SourceAssertionImpl;

  factory SourceAssertion.fromJson(Map<String, dynamic> jsonSerialization) {
    return SourceAssertion(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      sourceRegistry: jsonSerialization['sourceRegistry'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      payloadSha256: jsonSerialization['payloadSha256'] as String,
      rawPayloadJson: jsonSerialization['rawPayloadJson'] as String,
      licenseId: jsonSerialization['licenseId'] as String,
      observedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['observedAt'],
      ),
      ingestedAt: jsonSerialization['ingestedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['ingestedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  String sourceRegistry;

  String sourceUrl;

  String payloadSha256;

  String rawPayloadJson;

  String licenseId;

  DateTime observedAt;

  DateTime ingestedAt;

  /// Returns a shallow copy of this [SourceAssertion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SourceAssertion copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    String? sourceRegistry,
    String? sourceUrl,
    String? payloadSha256,
    String? rawPayloadJson,
    String? licenseId,
    DateTime? observedAt,
    DateTime? ingestedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SourceAssertion',
      if (id != null) 'id': id?.toJson(),
      'sourceRegistry': sourceRegistry,
      'sourceUrl': sourceUrl,
      'payloadSha256': payloadSha256,
      'rawPayloadJson': rawPayloadJson,
      'licenseId': licenseId,
      'observedAt': observedAt.toJson(),
      'ingestedAt': ingestedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SourceAssertion',
      if (id != null) 'id': id?.toJson(),
      'sourceRegistry': sourceRegistry,
      'sourceUrl': sourceUrl,
      'payloadSha256': payloadSha256,
      'rawPayloadJson': rawPayloadJson,
      'licenseId': licenseId,
      'observedAt': observedAt.toJson(),
      'ingestedAt': ingestedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SourceAssertionImpl extends SourceAssertion {
  _SourceAssertionImpl({
    _isc.UuidValue? id,
    required String sourceRegistry,
    required String sourceUrl,
    required String payloadSha256,
    required String rawPayloadJson,
    required String licenseId,
    required DateTime observedAt,
    DateTime? ingestedAt,
  }) : super._(
         id: id,
         sourceRegistry: sourceRegistry,
         sourceUrl: sourceUrl,
         payloadSha256: payloadSha256,
         rawPayloadJson: rawPayloadJson,
         licenseId: licenseId,
         observedAt: observedAt,
         ingestedAt: ingestedAt,
       );

  /// Returns a shallow copy of this [SourceAssertion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SourceAssertion copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    String? sourceRegistry,
    String? sourceUrl,
    String? payloadSha256,
    String? rawPayloadJson,
    String? licenseId,
    DateTime? observedAt,
    DateTime? ingestedAt,
  }) {
    return SourceAssertion(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      sourceRegistry: sourceRegistry ?? this.sourceRegistry,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      rawPayloadJson: rawPayloadJson ?? this.rawPayloadJson,
      licenseId: licenseId ?? this.licenseId,
      observedAt: observedAt ?? this.observedAt,
      ingestedAt: ingestedAt ?? this.ingestedAt,
    );
  }
}
