/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'access_audit_log.dart' as _iqkfk4co;
import 'assertion_state.dart' as _ie92j4gl;
import 'canonical_entity.dart' as _ifnwi8y5;
import 'entity_identifier.dart' as _i1yrclxh;
import 'entity_kind.dart' as _iuzzio6g;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'identifier_scheme.dart' as _ij72z7n9;
import 'normalized_identifier_dto.dart' as _i13y40a6;
import 'ownership_edge.dart' as _i9kglnfz;
import 'relationship_type.dart' as _iawv9y9m;
import 'source_assertion.dart' as _in4dgkw1;
export 'access_audit_log.dart';
export 'assertion_state.dart';
export 'canonical_entity.dart';
export 'entity_identifier.dart';
export 'entity_kind.dart';
export 'greetings/greeting.dart';
export 'identifier_scheme.dart';
export 'normalized_identifier_dto.dart';
export 'ownership_edge.dart';
export 'relationship_type.dart';
export 'source_assertion.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_iqkfk4co.AccessAuditLog>,
          _isc.getType<_ie92j4gl.AssertionState>,
          _isc.getType<_ifnwi8y5.CanonicalEntity>,
          _isc.getType<_i1yrclxh.EntityIdentifier>,
          _isc.getType<_iuzzio6g.EntityKind>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ij72z7n9.IdentifierScheme>,
          _isc.getType<_i13y40a6.NormalizedIdentifierDto>,
          _isc.getType<_i9kglnfz.OwnershipEdge>,
          _isc.getType<_iawv9y9m.RelationshipType>,
          _isc.getType<_in4dgkw1.SourceAssertion>,
          _isc.getType<_iqkfk4co.AccessAuditLog?>,
          _isc.getType<_ie92j4gl.AssertionState?>,
          _isc.getType<_ifnwi8y5.CanonicalEntity?>,
          _isc.getType<_i1yrclxh.EntityIdentifier?>,
          _isc.getType<_iuzzio6g.EntityKind?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ij72z7n9.IdentifierScheme?>,
          _isc.getType<_i13y40a6.NormalizedIdentifierDto?>,
          _isc.getType<_i9kglnfz.OwnershipEdge?>,
          _isc.getType<_iawv9y9m.RelationshipType?>,
          _isc.getType<_in4dgkw1.SourceAssertion?>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'AccessAuditLog',
          'AssertionState',
          'CanonicalEntity',
          'EntityIdentifier',
          'EntityKind',
          'Greeting',
          'IdentifierScheme',
          'NormalizedIdentifierDto',
          'OwnershipEdge',
          'RelationshipType',
          'SourceAssertion',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iqkfk4co.AccessAuditLog) {
      return _iqkfk4co.AccessAuditLog.fromJson(data) as T;
    }
    if (t == _ie92j4gl.AssertionState) {
      return _ie92j4gl.AssertionState.fromJson(data) as T;
    }
    if (t == _ifnwi8y5.CanonicalEntity) {
      return _ifnwi8y5.CanonicalEntity.fromJson(data) as T;
    }
    if (t == _i1yrclxh.EntityIdentifier) {
      return _i1yrclxh.EntityIdentifier.fromJson(data) as T;
    }
    if (t == _iuzzio6g.EntityKind) {
      return _iuzzio6g.EntityKind.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ij72z7n9.IdentifierScheme) {
      return _ij72z7n9.IdentifierScheme.fromJson(data) as T;
    }
    if (t == _i13y40a6.NormalizedIdentifierDto) {
      return _i13y40a6.NormalizedIdentifierDto.fromJson(data) as T;
    }
    if (t == _i9kglnfz.OwnershipEdge) {
      return _i9kglnfz.OwnershipEdge.fromJson(data) as T;
    }
    if (t == _iawv9y9m.RelationshipType) {
      return _iawv9y9m.RelationshipType.fromJson(data) as T;
    }
    if (t == _in4dgkw1.SourceAssertion) {
      return _in4dgkw1.SourceAssertion.fromJson(data) as T;
    }
    if (t == _isc.getType<_iqkfk4co.AccessAuditLog?>()) {
      return (data != null ? _iqkfk4co.AccessAuditLog.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ie92j4gl.AssertionState?>()) {
      return (data != null ? _ie92j4gl.AssertionState.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ifnwi8y5.CanonicalEntity?>()) {
      return (data != null ? _ifnwi8y5.CanonicalEntity.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1yrclxh.EntityIdentifier?>()) {
      return (data != null ? _i1yrclxh.EntityIdentifier.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iuzzio6g.EntityKind?>()) {
      return (data != null ? _iuzzio6g.EntityKind.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ij72z7n9.IdentifierScheme?>()) {
      return (data != null ? _ij72z7n9.IdentifierScheme.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i13y40a6.NormalizedIdentifierDto?>()) {
      return (data != null
              ? _i13y40a6.NormalizedIdentifierDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i9kglnfz.OwnershipEdge?>()) {
      return (data != null ? _i9kglnfz.OwnershipEdge.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iawv9y9m.RelationshipType?>()) {
      return (data != null ? _iawv9y9m.RelationshipType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in4dgkw1.SourceAssertion?>()) {
      return (data != null ? _in4dgkw1.SourceAssertion.fromJson(data) : null)
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iqkfk4co.AccessAuditLog => 'AccessAuditLog',
      _ie92j4gl.AssertionState => 'AssertionState',
      _ifnwi8y5.CanonicalEntity => 'CanonicalEntity',
      _i1yrclxh.EntityIdentifier => 'EntityIdentifier',
      _iuzzio6g.EntityKind => 'EntityKind',
      _izw8z7ou.Greeting => 'Greeting',
      _ij72z7n9.IdentifierScheme => 'IdentifierScheme',
      _i13y40a6.NormalizedIdentifierDto => 'NormalizedIdentifierDto',
      _i9kglnfz.OwnershipEdge => 'OwnershipEdge',
      _iawv9y9m.RelationshipType => 'RelationshipType',
      _in4dgkw1.SourceAssertion => 'SourceAssertion',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('earendil.', '');
    }

    switch (data) {
      case _iqkfk4co.AccessAuditLog():
        return 'AccessAuditLog';
      case _ie92j4gl.AssertionState():
        return 'AssertionState';
      case _ifnwi8y5.CanonicalEntity():
        return 'CanonicalEntity';
      case _i1yrclxh.EntityIdentifier():
        return 'EntityIdentifier';
      case _iuzzio6g.EntityKind():
        return 'EntityKind';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ij72z7n9.IdentifierScheme():
        return 'IdentifierScheme';
      case _i13y40a6.NormalizedIdentifierDto():
        return 'NormalizedIdentifierDto';
      case _i9kglnfz.OwnershipEdge():
        return 'OwnershipEdge';
      case _iawv9y9m.RelationshipType():
        return 'RelationshipType';
      case _in4dgkw1.SourceAssertion():
        return 'SourceAssertion';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AccessAuditLog') {
      return deserialize<_iqkfk4co.AccessAuditLog>(data['data']);
    }
    if (dataClassName == 'AssertionState') {
      return deserialize<_ie92j4gl.AssertionState>(data['data']);
    }
    if (dataClassName == 'CanonicalEntity') {
      return deserialize<_ifnwi8y5.CanonicalEntity>(data['data']);
    }
    if (dataClassName == 'EntityIdentifier') {
      return deserialize<_i1yrclxh.EntityIdentifier>(data['data']);
    }
    if (dataClassName == 'EntityKind') {
      return deserialize<_iuzzio6g.EntityKind>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'IdentifierScheme') {
      return deserialize<_ij72z7n9.IdentifierScheme>(data['data']);
    }
    if (dataClassName == 'NormalizedIdentifierDto') {
      return deserialize<_i13y40a6.NormalizedIdentifierDto>(data['data']);
    }
    if (dataClassName == 'OwnershipEdge') {
      return deserialize<_i9kglnfz.OwnershipEdge>(data['data']);
    }
    if (dataClassName == 'RelationshipType') {
      return deserialize<_iawv9y9m.RelationshipType>(data['data']);
    }
    if (dataClassName == 'SourceAssertion') {
      return deserialize<_in4dgkw1.SourceAssertion>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('earendil', this);
    _iacc.Protocol().registerHostProtocol('earendil', this);
  }

  @override
  String getModuleName() => 'earendil';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
