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

abstract class ConnectorStatusDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ConnectorStatusDto._({
    required this.registryId,
    required this.displayName,
    required this.licenseId,
    required this.isConfigured,
    required this.statusLabel,
    required this.supportedSchemes,
    required this.notes,
  });

  factory ConnectorStatusDto({
    required String registryId,
    required String displayName,
    required String licenseId,
    required bool isConfigured,
    required String statusLabel,
    required List<String> supportedSchemes,
    required String notes,
  }) = _ConnectorStatusDtoImpl;

  factory ConnectorStatusDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return ConnectorStatusDto(
      registryId: jsonSerialization['registryId'] as String,
      displayName: jsonSerialization['displayName'] as String,
      licenseId: jsonSerialization['licenseId'] as String,
      isConfigured: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isConfigured'],
      ),
      statusLabel: jsonSerialization['statusLabel'] as String,
      supportedSchemes: _ipm9jxgq.Protocol().deserialize<List<String>>(
        jsonSerialization['supportedSchemes'],
      ),
      notes: jsonSerialization['notes'] as String,
    );
  }

  String registryId;

  String displayName;

  String licenseId;

  bool isConfigured;

  String statusLabel;

  List<String> supportedSchemes;

  String notes;

  /// Returns a shallow copy of this [ConnectorStatusDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ConnectorStatusDto copyWith({
    String? registryId,
    String? displayName,
    String? licenseId,
    bool? isConfigured,
    String? statusLabel,
    List<String>? supportedSchemes,
    String? notes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ConnectorStatusDto',
      'registryId': registryId,
      'displayName': displayName,
      'licenseId': licenseId,
      'isConfigured': isConfigured,
      'statusLabel': statusLabel,
      'supportedSchemes': supportedSchemes.toJson(),
      'notes': notes,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ConnectorStatusDto',
      'registryId': registryId,
      'displayName': displayName,
      'licenseId': licenseId,
      'isConfigured': isConfigured,
      'statusLabel': statusLabel,
      'supportedSchemes': supportedSchemes.toJson(),
      'notes': notes,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ConnectorStatusDtoImpl extends ConnectorStatusDto {
  _ConnectorStatusDtoImpl({
    required String registryId,
    required String displayName,
    required String licenseId,
    required bool isConfigured,
    required String statusLabel,
    required List<String> supportedSchemes,
    required String notes,
  }) : super._(
         registryId: registryId,
         displayName: displayName,
         licenseId: licenseId,
         isConfigured: isConfigured,
         statusLabel: statusLabel,
         supportedSchemes: supportedSchemes,
         notes: notes,
       );

  /// Returns a shallow copy of this [ConnectorStatusDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ConnectorStatusDto copyWith({
    String? registryId,
    String? displayName,
    String? licenseId,
    bool? isConfigured,
    String? statusLabel,
    List<String>? supportedSchemes,
    String? notes,
  }) {
    return ConnectorStatusDto(
      registryId: registryId ?? this.registryId,
      displayName: displayName ?? this.displayName,
      licenseId: licenseId ?? this.licenseId,
      isConfigured: isConfigured ?? this.isConfigured,
      statusLabel: statusLabel ?? this.statusLabel,
      supportedSchemes:
          supportedSchemes ?? this.supportedSchemes.map((e0) => e0).toList(),
      notes: notes ?? this.notes,
    );
  }
}
