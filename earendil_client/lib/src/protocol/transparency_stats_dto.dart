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

abstract class TransparencyStatsDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TransparencyStatsDto._({
    required this.canonicalEntities,
    required this.corporateEntities,
    required this.naturalPersons,
    required this.identifiers,
    required this.sourceAssertions,
    required this.ownershipEdges,
    required this.activeConnectors,
    required this.totalConnectors,
  });

  factory TransparencyStatsDto({
    required int canonicalEntities,
    required int corporateEntities,
    required int naturalPersons,
    required int identifiers,
    required int sourceAssertions,
    required int ownershipEdges,
    required int activeConnectors,
    required int totalConnectors,
  }) = _TransparencyStatsDtoImpl;

  factory TransparencyStatsDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TransparencyStatsDto(
      canonicalEntities: jsonSerialization['canonicalEntities'] as int,
      corporateEntities: jsonSerialization['corporateEntities'] as int,
      naturalPersons: jsonSerialization['naturalPersons'] as int,
      identifiers: jsonSerialization['identifiers'] as int,
      sourceAssertions: jsonSerialization['sourceAssertions'] as int,
      ownershipEdges: jsonSerialization['ownershipEdges'] as int,
      activeConnectors: jsonSerialization['activeConnectors'] as int,
      totalConnectors: jsonSerialization['totalConnectors'] as int,
    );
  }

  int canonicalEntities;

  int corporateEntities;

  int naturalPersons;

  int identifiers;

  int sourceAssertions;

  int ownershipEdges;

  int activeConnectors;

  int totalConnectors;

  /// Returns a shallow copy of this [TransparencyStatsDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TransparencyStatsDto copyWith({
    int? canonicalEntities,
    int? corporateEntities,
    int? naturalPersons,
    int? identifiers,
    int? sourceAssertions,
    int? ownershipEdges,
    int? activeConnectors,
    int? totalConnectors,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TransparencyStatsDto',
      'canonicalEntities': canonicalEntities,
      'corporateEntities': corporateEntities,
      'naturalPersons': naturalPersons,
      'identifiers': identifiers,
      'sourceAssertions': sourceAssertions,
      'ownershipEdges': ownershipEdges,
      'activeConnectors': activeConnectors,
      'totalConnectors': totalConnectors,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TransparencyStatsDto',
      'canonicalEntities': canonicalEntities,
      'corporateEntities': corporateEntities,
      'naturalPersons': naturalPersons,
      'identifiers': identifiers,
      'sourceAssertions': sourceAssertions,
      'ownershipEdges': ownershipEdges,
      'activeConnectors': activeConnectors,
      'totalConnectors': totalConnectors,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TransparencyStatsDtoImpl extends TransparencyStatsDto {
  _TransparencyStatsDtoImpl({
    required int canonicalEntities,
    required int corporateEntities,
    required int naturalPersons,
    required int identifiers,
    required int sourceAssertions,
    required int ownershipEdges,
    required int activeConnectors,
    required int totalConnectors,
  }) : super._(
         canonicalEntities: canonicalEntities,
         corporateEntities: corporateEntities,
         naturalPersons: naturalPersons,
         identifiers: identifiers,
         sourceAssertions: sourceAssertions,
         ownershipEdges: ownershipEdges,
         activeConnectors: activeConnectors,
         totalConnectors: totalConnectors,
       );

  /// Returns a shallow copy of this [TransparencyStatsDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TransparencyStatsDto copyWith({
    int? canonicalEntities,
    int? corporateEntities,
    int? naturalPersons,
    int? identifiers,
    int? sourceAssertions,
    int? ownershipEdges,
    int? activeConnectors,
    int? totalConnectors,
  }) {
    return TransparencyStatsDto(
      canonicalEntities: canonicalEntities ?? this.canonicalEntities,
      corporateEntities: corporateEntities ?? this.corporateEntities,
      naturalPersons: naturalPersons ?? this.naturalPersons,
      identifiers: identifiers ?? this.identifiers,
      sourceAssertions: sourceAssertions ?? this.sourceAssertions,
      ownershipEdges: ownershipEdges ?? this.ownershipEdges,
      activeConnectors: activeConnectors ?? this.activeConnectors,
      totalConnectors: totalConnectors ?? this.totalConnectors,
    );
  }
}
