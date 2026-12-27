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
import 'canonical_entity.dart' as _ifnwi8y5;
import 'entity_identifier.dart' as _i1yrclxh;
import 'officer_appointment_dto.dart' as _ixd3sbra;
import 'ownership_edge.dart' as _i9kglnfz;
import 'ownership_stake_dto.dart' as _ie0mmp60;
import 'person_company_link_dto.dart' as _irue1m28;
import 'shared_connection_dto.dart' as _iy242emr;

abstract class OwnershipGraphDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OwnershipGraphDto._({
    required this.focusEntity,
    required this.nodes,
    required this.identifiers,
    required this.edges,
    required this.stakes,
    required this.ubos,
    required this.officers,
    required this.personCompanies,
    required this.sharedConnections,
    required this.detectedCyclesCount,
    required this.isSandboxData,
    required this.provenanceRegistries,
    required this.asOf,
  });

  factory OwnershipGraphDto({
    required _ifnwi8y5.CanonicalEntity focusEntity,
    required List<_ifnwi8y5.CanonicalEntity> nodes,
    required List<_i1yrclxh.EntityIdentifier> identifiers,
    required List<_i9kglnfz.OwnershipEdge> edges,
    required List<_ie0mmp60.OwnershipStakeDto> stakes,
    required List<_ie0mmp60.OwnershipStakeDto> ubos,
    required List<_ixd3sbra.OfficerAppointmentDto> officers,
    required List<_irue1m28.PersonCompanyLinkDto> personCompanies,
    required List<_iy242emr.SharedConnectionDto> sharedConnections,
    required int detectedCyclesCount,
    required bool isSandboxData,
    required List<String> provenanceRegistries,
    required DateTime asOf,
  }) = _OwnershipGraphDtoImpl;

  factory OwnershipGraphDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return OwnershipGraphDto(
      focusEntity: _ipm9jxgq.Protocol().deserialize<_ifnwi8y5.CanonicalEntity>(
        jsonSerialization['focusEntity'],
      ),
      nodes: _ipm9jxgq.Protocol().deserialize<List<_ifnwi8y5.CanonicalEntity>>(
        jsonSerialization['nodes'],
      ),
      identifiers: _ipm9jxgq.Protocol()
          .deserialize<List<_i1yrclxh.EntityIdentifier>>(
            jsonSerialization['identifiers'],
          ),
      edges: _ipm9jxgq.Protocol().deserialize<List<_i9kglnfz.OwnershipEdge>>(
        jsonSerialization['edges'],
      ),
      stakes: _ipm9jxgq.Protocol()
          .deserialize<List<_ie0mmp60.OwnershipStakeDto>>(
            jsonSerialization['stakes'],
          ),
      ubos: _ipm9jxgq.Protocol().deserialize<List<_ie0mmp60.OwnershipStakeDto>>(
        jsonSerialization['ubos'],
      ),
      officers: _ipm9jxgq.Protocol()
          .deserialize<List<_ixd3sbra.OfficerAppointmentDto>>(
            jsonSerialization['officers'],
          ),
      personCompanies: _ipm9jxgq.Protocol()
          .deserialize<List<_irue1m28.PersonCompanyLinkDto>>(
            jsonSerialization['personCompanies'],
          ),
      sharedConnections: _ipm9jxgq.Protocol()
          .deserialize<List<_iy242emr.SharedConnectionDto>>(
            jsonSerialization['sharedConnections'],
          ),
      detectedCyclesCount: jsonSerialization['detectedCyclesCount'] as int,
      isSandboxData: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isSandboxData'],
      ),
      provenanceRegistries: _ipm9jxgq.Protocol().deserialize<List<String>>(
        jsonSerialization['provenanceRegistries'],
      ),
      asOf: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['asOf']),
    );
  }

  _ifnwi8y5.CanonicalEntity focusEntity;

  List<_ifnwi8y5.CanonicalEntity> nodes;

  List<_i1yrclxh.EntityIdentifier> identifiers;

  List<_i9kglnfz.OwnershipEdge> edges;

  List<_ie0mmp60.OwnershipStakeDto> stakes;

  List<_ie0mmp60.OwnershipStakeDto> ubos;

  List<_ixd3sbra.OfficerAppointmentDto> officers;

  List<_irue1m28.PersonCompanyLinkDto> personCompanies;

  List<_iy242emr.SharedConnectionDto> sharedConnections;

  int detectedCyclesCount;

  bool isSandboxData;

  List<String> provenanceRegistries;

  DateTime asOf;

  /// Returns a shallow copy of this [OwnershipGraphDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OwnershipGraphDto copyWith({
    _ifnwi8y5.CanonicalEntity? focusEntity,
    List<_ifnwi8y5.CanonicalEntity>? nodes,
    List<_i1yrclxh.EntityIdentifier>? identifiers,
    List<_i9kglnfz.OwnershipEdge>? edges,
    List<_ie0mmp60.OwnershipStakeDto>? stakes,
    List<_ie0mmp60.OwnershipStakeDto>? ubos,
    List<_ixd3sbra.OfficerAppointmentDto>? officers,
    List<_irue1m28.PersonCompanyLinkDto>? personCompanies,
    List<_iy242emr.SharedConnectionDto>? sharedConnections,
    int? detectedCyclesCount,
    bool? isSandboxData,
    List<String>? provenanceRegistries,
    DateTime? asOf,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OwnershipGraphDto',
      'focusEntity': focusEntity.toJson(),
      'nodes': nodes.toJson(valueToJson: (v) => v.toJson()),
      'identifiers': identifiers.toJson(valueToJson: (v) => v.toJson()),
      'edges': edges.toJson(valueToJson: (v) => v.toJson()),
      'stakes': stakes.toJson(valueToJson: (v) => v.toJson()),
      'ubos': ubos.toJson(valueToJson: (v) => v.toJson()),
      'officers': officers.toJson(valueToJson: (v) => v.toJson()),
      'personCompanies': personCompanies.toJson(valueToJson: (v) => v.toJson()),
      'sharedConnections': sharedConnections.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'detectedCyclesCount': detectedCyclesCount,
      'isSandboxData': isSandboxData,
      'provenanceRegistries': provenanceRegistries.toJson(),
      'asOf': asOf.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OwnershipGraphDto',
      'focusEntity': focusEntity.toJsonForProtocol(),
      'nodes': nodes.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'identifiers': identifiers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'edges': edges.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'stakes': stakes.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'ubos': ubos.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'officers': officers.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'personCompanies': personCompanies.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'sharedConnections': sharedConnections.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'detectedCyclesCount': detectedCyclesCount,
      'isSandboxData': isSandboxData,
      'provenanceRegistries': provenanceRegistries.toJson(),
      'asOf': asOf.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _OwnershipGraphDtoImpl extends OwnershipGraphDto {
  _OwnershipGraphDtoImpl({
    required _ifnwi8y5.CanonicalEntity focusEntity,
    required List<_ifnwi8y5.CanonicalEntity> nodes,
    required List<_i1yrclxh.EntityIdentifier> identifiers,
    required List<_i9kglnfz.OwnershipEdge> edges,
    required List<_ie0mmp60.OwnershipStakeDto> stakes,
    required List<_ie0mmp60.OwnershipStakeDto> ubos,
    required List<_ixd3sbra.OfficerAppointmentDto> officers,
    required List<_irue1m28.PersonCompanyLinkDto> personCompanies,
    required List<_iy242emr.SharedConnectionDto> sharedConnections,
    required int detectedCyclesCount,
    required bool isSandboxData,
    required List<String> provenanceRegistries,
    required DateTime asOf,
  }) : super._(
         focusEntity: focusEntity,
         nodes: nodes,
         identifiers: identifiers,
         edges: edges,
         stakes: stakes,
         ubos: ubos,
         officers: officers,
         personCompanies: personCompanies,
         sharedConnections: sharedConnections,
         detectedCyclesCount: detectedCyclesCount,
         isSandboxData: isSandboxData,
         provenanceRegistries: provenanceRegistries,
         asOf: asOf,
       );

  /// Returns a shallow copy of this [OwnershipGraphDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OwnershipGraphDto copyWith({
    _ifnwi8y5.CanonicalEntity? focusEntity,
    List<_ifnwi8y5.CanonicalEntity>? nodes,
    List<_i1yrclxh.EntityIdentifier>? identifiers,
    List<_i9kglnfz.OwnershipEdge>? edges,
    List<_ie0mmp60.OwnershipStakeDto>? stakes,
    List<_ie0mmp60.OwnershipStakeDto>? ubos,
    List<_ixd3sbra.OfficerAppointmentDto>? officers,
    List<_irue1m28.PersonCompanyLinkDto>? personCompanies,
    List<_iy242emr.SharedConnectionDto>? sharedConnections,
    int? detectedCyclesCount,
    bool? isSandboxData,
    List<String>? provenanceRegistries,
    DateTime? asOf,
  }) {
    return OwnershipGraphDto(
      focusEntity: focusEntity ?? this.focusEntity.copyWith(),
      nodes: nodes ?? this.nodes.map((e0) => e0.copyWith()).toList(),
      identifiers:
          identifiers ?? this.identifiers.map((e0) => e0.copyWith()).toList(),
      edges: edges ?? this.edges.map((e0) => e0.copyWith()).toList(),
      stakes: stakes ?? this.stakes.map((e0) => e0.copyWith()).toList(),
      ubos: ubos ?? this.ubos.map((e0) => e0.copyWith()).toList(),
      officers: officers ?? this.officers.map((e0) => e0.copyWith()).toList(),
      personCompanies:
          personCompanies ??
          this.personCompanies.map((e0) => e0.copyWith()).toList(),
      sharedConnections:
          sharedConnections ??
          this.sharedConnections.map((e0) => e0.copyWith()).toList(),
      detectedCyclesCount: detectedCyclesCount ?? this.detectedCyclesCount,
      isSandboxData: isSandboxData ?? this.isSandboxData,
      provenanceRegistries:
          provenanceRegistries ??
          this.provenanceRegistries.map((e0) => e0).toList(),
      asOf: asOf ?? this.asOf,
    );
  }
}
