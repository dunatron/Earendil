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
import 'assertion_state.dart' as _ie92j4gl;
import 'relationship_type.dart' as _iawv9y9m;

abstract class OwnershipEdge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OwnershipEdge._({
    this.id,
    required this.sourceEntityId,
    required this.targetEntityId,
    required this.relationshipType,
    this.sharePctMin,
    this.sharePctMax,
    this.votingPctMin,
    this.votingPctMax,
    this.controlBasis,
    required this.assertionState,
    this.validFrom,
    this.validTo,
    required this.sourceAssertionId,
  });

  factory OwnershipEdge({
    _isc.UuidValue? id,
    required _isc.UuidValue sourceEntityId,
    required _isc.UuidValue targetEntityId,
    required _iawv9y9m.RelationshipType relationshipType,
    double? sharePctMin,
    double? sharePctMax,
    double? votingPctMin,
    double? votingPctMax,
    String? controlBasis,
    required _ie92j4gl.AssertionState assertionState,
    DateTime? validFrom,
    DateTime? validTo,
    required _isc.UuidValue sourceAssertionId,
  }) = _OwnershipEdgeImpl;

  factory OwnershipEdge.fromJson(Map<String, dynamic> jsonSerialization) {
    return OwnershipEdge(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      sourceEntityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['sourceEntityId'],
      ),
      targetEntityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['targetEntityId'],
      ),
      relationshipType: _iawv9y9m.RelationshipType.fromJson(
        (jsonSerialization['relationshipType'] as String),
      ),
      sharePctMin: (jsonSerialization['sharePctMin'] as num?)?.toDouble(),
      sharePctMax: (jsonSerialization['sharePctMax'] as num?)?.toDouble(),
      votingPctMin: (jsonSerialization['votingPctMin'] as num?)?.toDouble(),
      votingPctMax: (jsonSerialization['votingPctMax'] as num?)?.toDouble(),
      controlBasis: jsonSerialization['controlBasis'] as String?,
      assertionState: _ie92j4gl.AssertionState.fromJson(
        (jsonSerialization['assertionState'] as String),
      ),
      validFrom: jsonSerialization['validFrom'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['validFrom']),
      validTo: jsonSerialization['validTo'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['validTo']),
      sourceAssertionId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['sourceAssertionId'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue sourceEntityId;

  _isc.UuidValue targetEntityId;

  _iawv9y9m.RelationshipType relationshipType;

  double? sharePctMin;

  double? sharePctMax;

  double? votingPctMin;

  double? votingPctMax;

  String? controlBasis;

  _ie92j4gl.AssertionState assertionState;

  DateTime? validFrom;

  DateTime? validTo;

  _isc.UuidValue sourceAssertionId;

  /// Returns a shallow copy of this [OwnershipEdge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OwnershipEdge copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? sourceEntityId,
    _isc.UuidValue? targetEntityId,
    _iawv9y9m.RelationshipType? relationshipType,
    double? sharePctMin,
    double? sharePctMax,
    double? votingPctMin,
    double? votingPctMax,
    String? controlBasis,
    _ie92j4gl.AssertionState? assertionState,
    DateTime? validFrom = const _isc.$UndefinedDateTime(),
    DateTime? validTo = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? sourceAssertionId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OwnershipEdge',
      if (id != null) 'id': id?.toJson(),
      'sourceEntityId': sourceEntityId.toJson(),
      'targetEntityId': targetEntityId.toJson(),
      'relationshipType': relationshipType.toJson(),
      if (sharePctMin != null) 'sharePctMin': sharePctMin,
      if (sharePctMax != null) 'sharePctMax': sharePctMax,
      if (votingPctMin != null) 'votingPctMin': votingPctMin,
      if (votingPctMax != null) 'votingPctMax': votingPctMax,
      if (controlBasis != null) 'controlBasis': controlBasis,
      'assertionState': assertionState.toJson(),
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OwnershipEdge',
      if (id != null) 'id': id?.toJson(),
      'sourceEntityId': sourceEntityId.toJson(),
      'targetEntityId': targetEntityId.toJson(),
      'relationshipType': relationshipType.toJson(),
      if (sharePctMin != null) 'sharePctMin': sharePctMin,
      if (sharePctMax != null) 'sharePctMax': sharePctMax,
      if (votingPctMin != null) 'votingPctMin': votingPctMin,
      if (votingPctMax != null) 'votingPctMax': votingPctMax,
      if (controlBasis != null) 'controlBasis': controlBasis,
      'assertionState': assertionState.toJson(),
      if (validFrom != null) 'validFrom': validFrom?.toJson(),
      if (validTo != null) 'validTo': validTo?.toJson(),
      'sourceAssertionId': sourceAssertionId.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OwnershipEdgeImpl extends OwnershipEdge {
  _OwnershipEdgeImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue sourceEntityId,
    required _isc.UuidValue targetEntityId,
    required _iawv9y9m.RelationshipType relationshipType,
    double? sharePctMin,
    double? sharePctMax,
    double? votingPctMin,
    double? votingPctMax,
    String? controlBasis,
    required _ie92j4gl.AssertionState assertionState,
    DateTime? validFrom,
    DateTime? validTo,
    required _isc.UuidValue sourceAssertionId,
  }) : super._(
         id: id,
         sourceEntityId: sourceEntityId,
         targetEntityId: targetEntityId,
         relationshipType: relationshipType,
         sharePctMin: sharePctMin,
         sharePctMax: sharePctMax,
         votingPctMin: votingPctMin,
         votingPctMax: votingPctMax,
         controlBasis: controlBasis,
         assertionState: assertionState,
         validFrom: validFrom,
         validTo: validTo,
         sourceAssertionId: sourceAssertionId,
       );

  /// Returns a shallow copy of this [OwnershipEdge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OwnershipEdge copyWith({
    _isc.UuidValue? id = const _isc.$UndefinedUuidValue(),
    _isc.UuidValue? sourceEntityId,
    _isc.UuidValue? targetEntityId,
    _iawv9y9m.RelationshipType? relationshipType,
    Object? sharePctMin = _Undefined,
    Object? sharePctMax = _Undefined,
    Object? votingPctMin = _Undefined,
    Object? votingPctMax = _Undefined,
    Object? controlBasis = _Undefined,
    _ie92j4gl.AssertionState? assertionState,
    DateTime? validFrom = const _isc.$UndefinedDateTime(),
    DateTime? validTo = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? sourceAssertionId,
  }) {
    return OwnershipEdge(
      id: id is _isc.UndefinedSentinel ? this.id : id,
      sourceEntityId: sourceEntityId ?? this.sourceEntityId,
      targetEntityId: targetEntityId ?? this.targetEntityId,
      relationshipType: relationshipType ?? this.relationshipType,
      sharePctMin: sharePctMin is double? ? sharePctMin : this.sharePctMin,
      sharePctMax: sharePctMax is double? ? sharePctMax : this.sharePctMax,
      votingPctMin: votingPctMin is double? ? votingPctMin : this.votingPctMin,
      votingPctMax: votingPctMax is double? ? votingPctMax : this.votingPctMax,
      controlBasis: controlBasis is String? ? controlBasis : this.controlBasis,
      assertionState: assertionState ?? this.assertionState,
      validFrom: validFrom is _isc.UndefinedSentinel
          ? this.validFrom
          : validFrom,
      validTo: validTo is _isc.UndefinedSentinel ? this.validTo : validTo,
      sourceAssertionId: sourceAssertionId ?? this.sourceAssertionId,
    );
  }
}
