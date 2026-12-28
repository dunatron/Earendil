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
import 'ownership_diff_item_dto.dart' as _iz49pam1;

abstract class OwnershipDiffDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OwnershipDiffDto._({
    required this.targetEntityId,
    required this.targetEntityName,
    required this.fromDate,
    required this.toDate,
    required this.addedOwners,
    required this.removedOwners,
    required this.changedStakes,
    required this.addedOfficers,
    required this.removedOfficers,
  });

  factory OwnershipDiffDto({
    required _isc.UuidValue targetEntityId,
    required String targetEntityName,
    required DateTime fromDate,
    required DateTime toDate,
    required List<_iz49pam1.OwnershipDiffItemDto> addedOwners,
    required List<_iz49pam1.OwnershipDiffItemDto> removedOwners,
    required List<_iz49pam1.OwnershipDiffItemDto> changedStakes,
    required List<_iz49pam1.OwnershipDiffItemDto> addedOfficers,
    required List<_iz49pam1.OwnershipDiffItemDto> removedOfficers,
  }) = _OwnershipDiffDtoImpl;

  factory OwnershipDiffDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return OwnershipDiffDto(
      targetEntityId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['targetEntityId'],
      ),
      targetEntityName: jsonSerialization['targetEntityName'] as String,
      fromDate: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['fromDate'],
      ),
      toDate: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['toDate']),
      addedOwners: _ipm9jxgq.Protocol()
          .deserialize<List<_iz49pam1.OwnershipDiffItemDto>>(
            jsonSerialization['addedOwners'],
          ),
      removedOwners: _ipm9jxgq.Protocol()
          .deserialize<List<_iz49pam1.OwnershipDiffItemDto>>(
            jsonSerialization['removedOwners'],
          ),
      changedStakes: _ipm9jxgq.Protocol()
          .deserialize<List<_iz49pam1.OwnershipDiffItemDto>>(
            jsonSerialization['changedStakes'],
          ),
      addedOfficers: _ipm9jxgq.Protocol()
          .deserialize<List<_iz49pam1.OwnershipDiffItemDto>>(
            jsonSerialization['addedOfficers'],
          ),
      removedOfficers: _ipm9jxgq.Protocol()
          .deserialize<List<_iz49pam1.OwnershipDiffItemDto>>(
            jsonSerialization['removedOfficers'],
          ),
    );
  }

  _isc.UuidValue targetEntityId;

  String targetEntityName;

  DateTime fromDate;

  DateTime toDate;

  List<_iz49pam1.OwnershipDiffItemDto> addedOwners;

  List<_iz49pam1.OwnershipDiffItemDto> removedOwners;

  List<_iz49pam1.OwnershipDiffItemDto> changedStakes;

  List<_iz49pam1.OwnershipDiffItemDto> addedOfficers;

  List<_iz49pam1.OwnershipDiffItemDto> removedOfficers;

  /// Returns a shallow copy of this [OwnershipDiffDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OwnershipDiffDto copyWith({
    _isc.UuidValue? targetEntityId,
    String? targetEntityName,
    DateTime? fromDate,
    DateTime? toDate,
    List<_iz49pam1.OwnershipDiffItemDto>? addedOwners,
    List<_iz49pam1.OwnershipDiffItemDto>? removedOwners,
    List<_iz49pam1.OwnershipDiffItemDto>? changedStakes,
    List<_iz49pam1.OwnershipDiffItemDto>? addedOfficers,
    List<_iz49pam1.OwnershipDiffItemDto>? removedOfficers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OwnershipDiffDto',
      'targetEntityId': targetEntityId.toJson(),
      'targetEntityName': targetEntityName,
      'fromDate': fromDate.toJson(),
      'toDate': toDate.toJson(),
      'addedOwners': addedOwners.toJson(valueToJson: (v) => v.toJson()),
      'removedOwners': removedOwners.toJson(valueToJson: (v) => v.toJson()),
      'changedStakes': changedStakes.toJson(valueToJson: (v) => v.toJson()),
      'addedOfficers': addedOfficers.toJson(valueToJson: (v) => v.toJson()),
      'removedOfficers': removedOfficers.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OwnershipDiffDto',
      'targetEntityId': targetEntityId.toJson(),
      'targetEntityName': targetEntityName,
      'fromDate': fromDate.toJson(),
      'toDate': toDate.toJson(),
      'addedOwners': addedOwners.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'removedOwners': removedOwners.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'changedStakes': changedStakes.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'addedOfficers': addedOfficers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'removedOfficers': removedOfficers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _OwnershipDiffDtoImpl extends OwnershipDiffDto {
  _OwnershipDiffDtoImpl({
    required _isc.UuidValue targetEntityId,
    required String targetEntityName,
    required DateTime fromDate,
    required DateTime toDate,
    required List<_iz49pam1.OwnershipDiffItemDto> addedOwners,
    required List<_iz49pam1.OwnershipDiffItemDto> removedOwners,
    required List<_iz49pam1.OwnershipDiffItemDto> changedStakes,
    required List<_iz49pam1.OwnershipDiffItemDto> addedOfficers,
    required List<_iz49pam1.OwnershipDiffItemDto> removedOfficers,
  }) : super._(
         targetEntityId: targetEntityId,
         targetEntityName: targetEntityName,
         fromDate: fromDate,
         toDate: toDate,
         addedOwners: addedOwners,
         removedOwners: removedOwners,
         changedStakes: changedStakes,
         addedOfficers: addedOfficers,
         removedOfficers: removedOfficers,
       );

  /// Returns a shallow copy of this [OwnershipDiffDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OwnershipDiffDto copyWith({
    _isc.UuidValue? targetEntityId,
    String? targetEntityName,
    DateTime? fromDate,
    DateTime? toDate,
    List<_iz49pam1.OwnershipDiffItemDto>? addedOwners,
    List<_iz49pam1.OwnershipDiffItemDto>? removedOwners,
    List<_iz49pam1.OwnershipDiffItemDto>? changedStakes,
    List<_iz49pam1.OwnershipDiffItemDto>? addedOfficers,
    List<_iz49pam1.OwnershipDiffItemDto>? removedOfficers,
  }) {
    return OwnershipDiffDto(
      targetEntityId: targetEntityId ?? this.targetEntityId,
      targetEntityName: targetEntityName ?? this.targetEntityName,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      addedOwners:
          addedOwners ?? this.addedOwners.map((e0) => e0.copyWith()).toList(),
      removedOwners:
          removedOwners ??
          this.removedOwners.map((e0) => e0.copyWith()).toList(),
      changedStakes:
          changedStakes ??
          this.changedStakes.map((e0) => e0.copyWith()).toList(),
      addedOfficers:
          addedOfficers ??
          this.addedOfficers.map((e0) => e0.copyWith()).toList(),
      removedOfficers:
          removedOfficers ??
          this.removedOfficers.map((e0) => e0.copyWith()).toList(),
    );
  }
}
