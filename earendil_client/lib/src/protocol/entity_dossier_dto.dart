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
import 'ownership_edge.dart' as _i9kglnfz;
import 'source_assertion.dart' as _in4dgkw1;

abstract class EntityDossierDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EntityDossierDto._({
    required this.entity,
    required this.identifiers,
    required this.assertions,
    required this.incomingEdges,
    required this.outgoingEdges,
    required this.relatedEntities,
  });

  factory EntityDossierDto({
    required _ifnwi8y5.CanonicalEntity entity,
    required List<_i1yrclxh.EntityIdentifier> identifiers,
    required List<_in4dgkw1.SourceAssertion> assertions,
    required List<_i9kglnfz.OwnershipEdge> incomingEdges,
    required List<_i9kglnfz.OwnershipEdge> outgoingEdges,
    required List<_ifnwi8y5.CanonicalEntity> relatedEntities,
  }) = _EntityDossierDtoImpl;

  factory EntityDossierDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return EntityDossierDto(
      entity: _ipm9jxgq.Protocol().deserialize<_ifnwi8y5.CanonicalEntity>(
        jsonSerialization['entity'],
      ),
      identifiers: _ipm9jxgq.Protocol()
          .deserialize<List<_i1yrclxh.EntityIdentifier>>(
            jsonSerialization['identifiers'],
          ),
      assertions: _ipm9jxgq.Protocol()
          .deserialize<List<_in4dgkw1.SourceAssertion>>(
            jsonSerialization['assertions'],
          ),
      incomingEdges: _ipm9jxgq.Protocol()
          .deserialize<List<_i9kglnfz.OwnershipEdge>>(
            jsonSerialization['incomingEdges'],
          ),
      outgoingEdges: _ipm9jxgq.Protocol()
          .deserialize<List<_i9kglnfz.OwnershipEdge>>(
            jsonSerialization['outgoingEdges'],
          ),
      relatedEntities: _ipm9jxgq.Protocol()
          .deserialize<List<_ifnwi8y5.CanonicalEntity>>(
            jsonSerialization['relatedEntities'],
          ),
    );
  }

  _ifnwi8y5.CanonicalEntity entity;

  List<_i1yrclxh.EntityIdentifier> identifiers;

  List<_in4dgkw1.SourceAssertion> assertions;

  List<_i9kglnfz.OwnershipEdge> incomingEdges;

  List<_i9kglnfz.OwnershipEdge> outgoingEdges;

  List<_ifnwi8y5.CanonicalEntity> relatedEntities;

  /// Returns a shallow copy of this [EntityDossierDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EntityDossierDto copyWith({
    _ifnwi8y5.CanonicalEntity? entity,
    List<_i1yrclxh.EntityIdentifier>? identifiers,
    List<_in4dgkw1.SourceAssertion>? assertions,
    List<_i9kglnfz.OwnershipEdge>? incomingEdges,
    List<_i9kglnfz.OwnershipEdge>? outgoingEdges,
    List<_ifnwi8y5.CanonicalEntity>? relatedEntities,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EntityDossierDto',
      'entity': entity.toJson(),
      'identifiers': identifiers.toJson(valueToJson: (v) => v.toJson()),
      'assertions': assertions.toJson(valueToJson: (v) => v.toJson()),
      'incomingEdges': incomingEdges.toJson(valueToJson: (v) => v.toJson()),
      'outgoingEdges': outgoingEdges.toJson(valueToJson: (v) => v.toJson()),
      'relatedEntities': relatedEntities.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EntityDossierDto',
      'entity': entity.toJsonForProtocol(),
      'identifiers': identifiers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'assertions': assertions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'incomingEdges': incomingEdges.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'outgoingEdges': outgoingEdges.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'relatedEntities': relatedEntities.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _EntityDossierDtoImpl extends EntityDossierDto {
  _EntityDossierDtoImpl({
    required _ifnwi8y5.CanonicalEntity entity,
    required List<_i1yrclxh.EntityIdentifier> identifiers,
    required List<_in4dgkw1.SourceAssertion> assertions,
    required List<_i9kglnfz.OwnershipEdge> incomingEdges,
    required List<_i9kglnfz.OwnershipEdge> outgoingEdges,
    required List<_ifnwi8y5.CanonicalEntity> relatedEntities,
  }) : super._(
         entity: entity,
         identifiers: identifiers,
         assertions: assertions,
         incomingEdges: incomingEdges,
         outgoingEdges: outgoingEdges,
         relatedEntities: relatedEntities,
       );

  /// Returns a shallow copy of this [EntityDossierDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EntityDossierDto copyWith({
    _ifnwi8y5.CanonicalEntity? entity,
    List<_i1yrclxh.EntityIdentifier>? identifiers,
    List<_in4dgkw1.SourceAssertion>? assertions,
    List<_i9kglnfz.OwnershipEdge>? incomingEdges,
    List<_i9kglnfz.OwnershipEdge>? outgoingEdges,
    List<_ifnwi8y5.CanonicalEntity>? relatedEntities,
  }) {
    return EntityDossierDto(
      entity: entity ?? this.entity.copyWith(),
      identifiers:
          identifiers ?? this.identifiers.map((e0) => e0.copyWith()).toList(),
      assertions:
          assertions ?? this.assertions.map((e0) => e0.copyWith()).toList(),
      incomingEdges:
          incomingEdges ??
          this.incomingEdges.map((e0) => e0.copyWith()).toList(),
      outgoingEdges:
          outgoingEdges ??
          this.outgoingEdges.map((e0) => e0.copyWith()).toList(),
      relatedEntities:
          relatedEntities ??
          this.relatedEntities.map((e0) => e0.copyWith()).toList(),
    );
  }
}
