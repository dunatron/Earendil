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
import 'package:earendil_server/src/generated/connection_path_dto.dart'
    as _i2qdnw0g;
import 'package:earendil_server/src/generated/connector_status_dto.dart'
    as _i0x4yyc9;
import 'package:earendil_server/src/generated/entity_search_result_dto.dart'
    as _iqvt3mci;
import 'package:earendil_server/src/generated/watchlist_item_dto.dart'
    as _i1fpz4ve;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'access_audit_log.dart' as _iqkfk4co;
import 'asic_ingest_summary_dto.dart' as _ig6mbhbe;
import 'assertion_state.dart' as _ie92j4gl;
import 'canonical_entity.dart' as _ifnwi8y5;
import 'connection_hop_dto.dart' as _igwm4gxz;
import 'connection_path_dto.dart' as _ipun92mi;
import 'connector_status_dto.dart' as _ipgshtqo;
import 'entity_dossier_dto.dart' as _isbiycc1;
import 'entity_identifier.dart' as _i1yrclxh;
import 'entity_kind.dart' as _iuzzio6g;
import 'entity_search_result_dto.dart' as _iy67e905;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'identifier_scheme.dart' as _ij72z7n9;
import 'normalized_identifier_dto.dart' as _i13y40a6;
import 'officer_appointment_dto.dart' as _ixd3sbra;
import 'ownership_diff_dto.dart' as _i33rl2pg;
import 'ownership_diff_item_dto.dart' as _iz49pam1;
import 'ownership_edge.dart' as _i9kglnfz;
import 'ownership_graph_dto.dart' as _i07c12oe;
import 'ownership_stake_dto.dart' as _ie0mmp60;
import 'person_company_link_dto.dart' as _irue1m28;
import 'relationship_type.dart' as _iawv9y9m;
import 'sanctions_match_dto.dart' as _ifj5fb5b;
import 'sanctions_screening_result_dto.dart' as _iphcd0ma;
import 'shared_connection_dto.dart' as _iy242emr;
import 'source_assertion.dart' as _in4dgkw1;
import 'transparency_stats_dto.dart' as _iveix5um;
import 'tree_expansion_summary_dto.dart' as _i6704rj1;
import 'watchlist_entry.dart' as _itrpq4dv;
import 'watchlist_item_dto.dart' as _ic3vv805;
import 'watchlist_screening_item_dto.dart' as _i8sgnsxd;
import 'watchlist_screening_result_dto.dart' as _imznpwnb;
export 'access_audit_log.dart';
export 'asic_ingest_summary_dto.dart';
export 'assertion_state.dart';
export 'canonical_entity.dart';
export 'connection_hop_dto.dart';
export 'connection_path_dto.dart';
export 'connector_status_dto.dart';
export 'entity_dossier_dto.dart';
export 'entity_identifier.dart';
export 'entity_kind.dart';
export 'entity_search_result_dto.dart';
export 'greetings/greeting.dart';
export 'identifier_scheme.dart';
export 'normalized_identifier_dto.dart';
export 'officer_appointment_dto.dart';
export 'ownership_diff_dto.dart';
export 'ownership_diff_item_dto.dart';
export 'ownership_edge.dart';
export 'ownership_graph_dto.dart';
export 'ownership_stake_dto.dart';
export 'person_company_link_dto.dart';
export 'relationship_type.dart';
export 'sanctions_match_dto.dart';
export 'sanctions_screening_result_dto.dart';
export 'shared_connection_dto.dart';
export 'source_assertion.dart';
export 'transparency_stats_dto.dart';
export 'tree_expansion_summary_dto.dart';
export 'watchlist_entry.dart';
export 'watchlist_item_dto.dart';
export 'watchlist_screening_item_dto.dart';
export 'watchlist_screening_result_dto.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_iqkfk4co.AccessAuditLog>,
          _is.getType<_ig6mbhbe.AsicIngestSummaryDto>,
          _is.getType<_ie92j4gl.AssertionState>,
          _is.getType<_ifnwi8y5.CanonicalEntity>,
          _is.getType<_igwm4gxz.ConnectionHopDto>,
          _is.getType<_ipun92mi.ConnectionPathDto>,
          _is.getType<_ipgshtqo.ConnectorStatusDto>,
          _is.getType<_isbiycc1.EntityDossierDto>,
          _is.getType<_i1yrclxh.EntityIdentifier>,
          _is.getType<_iuzzio6g.EntityKind>,
          _is.getType<_iy67e905.EntitySearchResultDto>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ij72z7n9.IdentifierScheme>,
          _is.getType<_i13y40a6.NormalizedIdentifierDto>,
          _is.getType<_ixd3sbra.OfficerAppointmentDto>,
          _is.getType<_i33rl2pg.OwnershipDiffDto>,
          _is.getType<_iz49pam1.OwnershipDiffItemDto>,
          _is.getType<_i9kglnfz.OwnershipEdge>,
          _is.getType<_i07c12oe.OwnershipGraphDto>,
          _is.getType<_ie0mmp60.OwnershipStakeDto>,
          _is.getType<_irue1m28.PersonCompanyLinkDto>,
          _is.getType<_iawv9y9m.RelationshipType>,
          _is.getType<_ifj5fb5b.SanctionsMatchDto>,
          _is.getType<_iphcd0ma.SanctionsScreeningResultDto>,
          _is.getType<_iy242emr.SharedConnectionDto>,
          _is.getType<_in4dgkw1.SourceAssertion>,
          _is.getType<_iveix5um.TransparencyStatsDto>,
          _is.getType<_i6704rj1.TreeExpansionSummaryDto>,
          _is.getType<_itrpq4dv.WatchlistEntry>,
          _is.getType<_ic3vv805.WatchlistItemDto>,
          _is.getType<_i8sgnsxd.WatchlistScreeningItemDto>,
          _is.getType<_imznpwnb.WatchlistScreeningResultDto>,
          _is.getType<_iqkfk4co.AccessAuditLog?>,
          _is.getType<_ig6mbhbe.AsicIngestSummaryDto?>,
          _is.getType<_ie92j4gl.AssertionState?>,
          _is.getType<_ifnwi8y5.CanonicalEntity?>,
          _is.getType<_igwm4gxz.ConnectionHopDto?>,
          _is.getType<_ipun92mi.ConnectionPathDto?>,
          _is.getType<_ipgshtqo.ConnectorStatusDto?>,
          _is.getType<_isbiycc1.EntityDossierDto?>,
          _is.getType<_i1yrclxh.EntityIdentifier?>,
          _is.getType<_iuzzio6g.EntityKind?>,
          _is.getType<_iy67e905.EntitySearchResultDto?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ij72z7n9.IdentifierScheme?>,
          _is.getType<_i13y40a6.NormalizedIdentifierDto?>,
          _is.getType<_ixd3sbra.OfficerAppointmentDto?>,
          _is.getType<_i33rl2pg.OwnershipDiffDto?>,
          _is.getType<_iz49pam1.OwnershipDiffItemDto?>,
          _is.getType<_i9kglnfz.OwnershipEdge?>,
          _is.getType<_i07c12oe.OwnershipGraphDto?>,
          _is.getType<_ie0mmp60.OwnershipStakeDto?>,
          _is.getType<_irue1m28.PersonCompanyLinkDto?>,
          _is.getType<_iawv9y9m.RelationshipType?>,
          _is.getType<_ifj5fb5b.SanctionsMatchDto?>,
          _is.getType<_iphcd0ma.SanctionsScreeningResultDto?>,
          _is.getType<_iy242emr.SharedConnectionDto?>,
          _is.getType<_in4dgkw1.SourceAssertion?>,
          _is.getType<_iveix5um.TransparencyStatsDto?>,
          _is.getType<_i6704rj1.TreeExpansionSummaryDto?>,
          _is.getType<_itrpq4dv.WatchlistEntry?>,
          _is.getType<_ic3vv805.WatchlistItemDto?>,
          _is.getType<_i8sgnsxd.WatchlistScreeningItemDto?>,
          _is.getType<_imznpwnb.WatchlistScreeningResultDto?>,
          _is.getType<List<_is.UuidValue>>,
          _is.getType<List<String>>,
          _is.getType<List<_igwm4gxz.ConnectionHopDto>>,
          _is.getType<List<_i1yrclxh.EntityIdentifier>>,
          _is.getType<List<_in4dgkw1.SourceAssertion>>,
          _is.getType<List<_i9kglnfz.OwnershipEdge>>,
          _is.getType<List<_ifnwi8y5.CanonicalEntity>>,
          _is.getType<List<_iz49pam1.OwnershipDiffItemDto>>,
          _is.getType<List<_ie0mmp60.OwnershipStakeDto>>,
          _is.getType<List<_ixd3sbra.OfficerAppointmentDto>>,
          _is.getType<List<_irue1m28.PersonCompanyLinkDto>>,
          _is.getType<List<_iy242emr.SharedConnectionDto>>,
          _is.getType<List<_ifj5fb5b.SanctionsMatchDto>>,
          _is.getType<List<_i8sgnsxd.WatchlistScreeningItemDto>>,
          _is.getType<List<_iqvt3mci.EntitySearchResultDto>>,
          _is.getType<List<_i1fpz4ve.WatchlistItemDto>>,
          _is.getType<List<_i2qdnw0g.ConnectionPathDto>>,
          _is.getType<List<_i0x4yyc9.ConnectorStatusDto>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AccessAuditLog',
          'AsicIngestSummaryDto',
          'AssertionState',
          'CanonicalEntity',
          'ConnectionHopDto',
          'ConnectionPathDto',
          'ConnectorStatusDto',
          'EntityDossierDto',
          'EntityIdentifier',
          'EntityKind',
          'EntitySearchResultDto',
          'Greeting',
          'IdentifierScheme',
          'NormalizedIdentifierDto',
          'OfficerAppointmentDto',
          'OwnershipDiffDto',
          'OwnershipDiffItemDto',
          'OwnershipEdge',
          'OwnershipGraphDto',
          'OwnershipStakeDto',
          'PersonCompanyLinkDto',
          'RelationshipType',
          'SanctionsMatchDto',
          'SanctionsScreeningResultDto',
          'SharedConnectionDto',
          'SourceAssertion',
          'TransparencyStatsDto',
          'TreeExpansionSummaryDto',
          'WatchlistEntry',
          'WatchlistItemDto',
          'WatchlistScreeningItemDto',
          'WatchlistScreeningResultDto',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'access_audit_log',
      dartName: 'AccessAuditLog',
      schema: 'public',
      module: 'earendil',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'actorRef',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'action',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'targetEntityId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'containsNaturalPersonPii',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'access_audit_log_target_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'targetEntityId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'access_audit_log_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'canonical_entity',
      dartName: 'CanonicalEntity',
      schema: 'public',
      module: 'earendil',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'canonicalName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'legalForm',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'primaryJurisdiction',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'entityKind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:EntityKind',
        ),
        _isp.ColumnDefinition(
          name: 'incorporatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'dissolvedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'privacySuppressed',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'canonical_entity_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'canonicalName',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'canonical_entity_kind_jurisdiction_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'entityKind',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'primaryJurisdiction',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'entity_identifier',
      dartName: 'EntityIdentifier',
      schema: 'public',
      module: 'earendil',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'entityId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'country',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'scheme',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:IdentifierScheme',
        ),
        _isp.ColumnDefinition(
          name: 'value',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isPrimary',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'validFrom',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'validTo',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceAssertionId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'entity_identifier_fk_0',
          columns: ['entityId'],
          referenceTable: 'canonical_entity',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'entity_identifier_fk_1',
          columns: ['sourceAssertionId'],
          referenceTable: 'source_assertion',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'entity_identifier_lookup_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'country',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'scheme',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'value',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'entity_identifier_entity_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'entityId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ownership_edge',
      dartName: 'OwnershipEdge',
      schema: 'public',
      module: 'earendil',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'sourceEntityId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'targetEntityId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'relationshipType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RelationshipType',
        ),
        _isp.ColumnDefinition(
          name: 'sharePctMin',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'sharePctMax',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'votingPctMin',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'votingPctMax',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'controlBasis',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'assertionState',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AssertionState',
        ),
        _isp.ColumnDefinition(
          name: 'validFrom',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'validTo',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceAssertionId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'ownership_edge_fk_0',
          columns: ['sourceEntityId'],
          referenceTable: 'canonical_entity',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'ownership_edge_fk_1',
          columns: ['targetEntityId'],
          referenceTable: 'canonical_entity',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'ownership_edge_fk_2',
          columns: ['sourceAssertionId'],
          referenceTable: 'source_assertion',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ownership_edge_source_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'sourceEntityId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'ownership_edge_target_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'targetEntityId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'ownership_edge_type_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'relationshipType',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'source_assertion',
      dartName: 'SourceAssertion',
      schema: 'public',
      module: 'earendil',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'sourceRegistry',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'payloadSha256',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'rawPayloadJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'licenseId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'observedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'ingestedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'source_assertion_registry_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'sourceRegistry',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'source_assertion_sha256_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'payloadSha256',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'watchlist_entry',
      dartName: 'WatchlistEntry',
      schema: 'public',
      module: 'earendil',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(
          name: 'entityId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'lastObservedAssertionCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'watchlist_entry_entity_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'entityId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'watchlist_entry_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iqkfk4co.AccessAuditLog) {
      return _iqkfk4co.AccessAuditLog.fromJson(data) as T;
    }
    if (t == _ig6mbhbe.AsicIngestSummaryDto) {
      return _ig6mbhbe.AsicIngestSummaryDto.fromJson(data) as T;
    }
    if (t == _ie92j4gl.AssertionState) {
      return _ie92j4gl.AssertionState.fromJson(data) as T;
    }
    if (t == _ifnwi8y5.CanonicalEntity) {
      return _ifnwi8y5.CanonicalEntity.fromJson(data) as T;
    }
    if (t == _igwm4gxz.ConnectionHopDto) {
      return _igwm4gxz.ConnectionHopDto.fromJson(data) as T;
    }
    if (t == _ipun92mi.ConnectionPathDto) {
      return _ipun92mi.ConnectionPathDto.fromJson(data) as T;
    }
    if (t == _ipgshtqo.ConnectorStatusDto) {
      return _ipgshtqo.ConnectorStatusDto.fromJson(data) as T;
    }
    if (t == _isbiycc1.EntityDossierDto) {
      return _isbiycc1.EntityDossierDto.fromJson(data) as T;
    }
    if (t == _i1yrclxh.EntityIdentifier) {
      return _i1yrclxh.EntityIdentifier.fromJson(data) as T;
    }
    if (t == _iuzzio6g.EntityKind) {
      return _iuzzio6g.EntityKind.fromJson(data) as T;
    }
    if (t == _iy67e905.EntitySearchResultDto) {
      return _iy67e905.EntitySearchResultDto.fromJson(data) as T;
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
    if (t == _ixd3sbra.OfficerAppointmentDto) {
      return _ixd3sbra.OfficerAppointmentDto.fromJson(data) as T;
    }
    if (t == _i33rl2pg.OwnershipDiffDto) {
      return _i33rl2pg.OwnershipDiffDto.fromJson(data) as T;
    }
    if (t == _iz49pam1.OwnershipDiffItemDto) {
      return _iz49pam1.OwnershipDiffItemDto.fromJson(data) as T;
    }
    if (t == _i9kglnfz.OwnershipEdge) {
      return _i9kglnfz.OwnershipEdge.fromJson(data) as T;
    }
    if (t == _i07c12oe.OwnershipGraphDto) {
      return _i07c12oe.OwnershipGraphDto.fromJson(data) as T;
    }
    if (t == _ie0mmp60.OwnershipStakeDto) {
      return _ie0mmp60.OwnershipStakeDto.fromJson(data) as T;
    }
    if (t == _irue1m28.PersonCompanyLinkDto) {
      return _irue1m28.PersonCompanyLinkDto.fromJson(data) as T;
    }
    if (t == _iawv9y9m.RelationshipType) {
      return _iawv9y9m.RelationshipType.fromJson(data) as T;
    }
    if (t == _ifj5fb5b.SanctionsMatchDto) {
      return _ifj5fb5b.SanctionsMatchDto.fromJson(data) as T;
    }
    if (t == _iphcd0ma.SanctionsScreeningResultDto) {
      return _iphcd0ma.SanctionsScreeningResultDto.fromJson(data) as T;
    }
    if (t == _iy242emr.SharedConnectionDto) {
      return _iy242emr.SharedConnectionDto.fromJson(data) as T;
    }
    if (t == _in4dgkw1.SourceAssertion) {
      return _in4dgkw1.SourceAssertion.fromJson(data) as T;
    }
    if (t == _iveix5um.TransparencyStatsDto) {
      return _iveix5um.TransparencyStatsDto.fromJson(data) as T;
    }
    if (t == _i6704rj1.TreeExpansionSummaryDto) {
      return _i6704rj1.TreeExpansionSummaryDto.fromJson(data) as T;
    }
    if (t == _itrpq4dv.WatchlistEntry) {
      return _itrpq4dv.WatchlistEntry.fromJson(data) as T;
    }
    if (t == _ic3vv805.WatchlistItemDto) {
      return _ic3vv805.WatchlistItemDto.fromJson(data) as T;
    }
    if (t == _i8sgnsxd.WatchlistScreeningItemDto) {
      return _i8sgnsxd.WatchlistScreeningItemDto.fromJson(data) as T;
    }
    if (t == _imznpwnb.WatchlistScreeningResultDto) {
      return _imznpwnb.WatchlistScreeningResultDto.fromJson(data) as T;
    }
    if (t == _is.getType<_iqkfk4co.AccessAuditLog?>()) {
      return (data != null ? _iqkfk4co.AccessAuditLog.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ig6mbhbe.AsicIngestSummaryDto?>()) {
      return (data != null
              ? _ig6mbhbe.AsicIngestSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ie92j4gl.AssertionState?>()) {
      return (data != null ? _ie92j4gl.AssertionState.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ifnwi8y5.CanonicalEntity?>()) {
      return (data != null ? _ifnwi8y5.CanonicalEntity.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_igwm4gxz.ConnectionHopDto?>()) {
      return (data != null ? _igwm4gxz.ConnectionHopDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ipun92mi.ConnectionPathDto?>()) {
      return (data != null ? _ipun92mi.ConnectionPathDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ipgshtqo.ConnectorStatusDto?>()) {
      return (data != null ? _ipgshtqo.ConnectorStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_isbiycc1.EntityDossierDto?>()) {
      return (data != null ? _isbiycc1.EntityDossierDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i1yrclxh.EntityIdentifier?>()) {
      return (data != null ? _i1yrclxh.EntityIdentifier.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iuzzio6g.EntityKind?>()) {
      return (data != null ? _iuzzio6g.EntityKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iy67e905.EntitySearchResultDto?>()) {
      return (data != null
              ? _iy67e905.EntitySearchResultDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ij72z7n9.IdentifierScheme?>()) {
      return (data != null ? _ij72z7n9.IdentifierScheme.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i13y40a6.NormalizedIdentifierDto?>()) {
      return (data != null
              ? _i13y40a6.NormalizedIdentifierDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ixd3sbra.OfficerAppointmentDto?>()) {
      return (data != null
              ? _ixd3sbra.OfficerAppointmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i33rl2pg.OwnershipDiffDto?>()) {
      return (data != null ? _i33rl2pg.OwnershipDiffDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iz49pam1.OwnershipDiffItemDto?>()) {
      return (data != null
              ? _iz49pam1.OwnershipDiffItemDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i9kglnfz.OwnershipEdge?>()) {
      return (data != null ? _i9kglnfz.OwnershipEdge.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i07c12oe.OwnershipGraphDto?>()) {
      return (data != null ? _i07c12oe.OwnershipGraphDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ie0mmp60.OwnershipStakeDto?>()) {
      return (data != null ? _ie0mmp60.OwnershipStakeDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irue1m28.PersonCompanyLinkDto?>()) {
      return (data != null
              ? _irue1m28.PersonCompanyLinkDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iawv9y9m.RelationshipType?>()) {
      return (data != null ? _iawv9y9m.RelationshipType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ifj5fb5b.SanctionsMatchDto?>()) {
      return (data != null ? _ifj5fb5b.SanctionsMatchDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iphcd0ma.SanctionsScreeningResultDto?>()) {
      return (data != null
              ? _iphcd0ma.SanctionsScreeningResultDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iy242emr.SharedConnectionDto?>()) {
      return (data != null
              ? _iy242emr.SharedConnectionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_in4dgkw1.SourceAssertion?>()) {
      return (data != null ? _in4dgkw1.SourceAssertion.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iveix5um.TransparencyStatsDto?>()) {
      return (data != null
              ? _iveix5um.TransparencyStatsDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i6704rj1.TreeExpansionSummaryDto?>()) {
      return (data != null
              ? _i6704rj1.TreeExpansionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_itrpq4dv.WatchlistEntry?>()) {
      return (data != null ? _itrpq4dv.WatchlistEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ic3vv805.WatchlistItemDto?>()) {
      return (data != null ? _ic3vv805.WatchlistItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8sgnsxd.WatchlistScreeningItemDto?>()) {
      return (data != null
              ? _i8sgnsxd.WatchlistScreeningItemDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_imznpwnb.WatchlistScreeningResultDto?>()) {
      return (data != null
              ? _imznpwnb.WatchlistScreeningResultDto.fromJson(data)
              : null)
          as T;
    }
    if (t == List<_is.UuidValue>) {
      return (data as List).map((e) => deserialize<_is.UuidValue>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_igwm4gxz.ConnectionHopDto>) {
      return (data as List)
              .map((e) => deserialize<_igwm4gxz.ConnectionHopDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i1yrclxh.EntityIdentifier>) {
      return (data as List)
              .map((e) => deserialize<_i1yrclxh.EntityIdentifier>(e))
              .toList()
          as T;
    }
    if (t == List<_in4dgkw1.SourceAssertion>) {
      return (data as List)
              .map((e) => deserialize<_in4dgkw1.SourceAssertion>(e))
              .toList()
          as T;
    }
    if (t == List<_i9kglnfz.OwnershipEdge>) {
      return (data as List)
              .map((e) => deserialize<_i9kglnfz.OwnershipEdge>(e))
              .toList()
          as T;
    }
    if (t == List<_ifnwi8y5.CanonicalEntity>) {
      return (data as List)
              .map((e) => deserialize<_ifnwi8y5.CanonicalEntity>(e))
              .toList()
          as T;
    }
    if (t == List<_iz49pam1.OwnershipDiffItemDto>) {
      return (data as List)
              .map((e) => deserialize<_iz49pam1.OwnershipDiffItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_ie0mmp60.OwnershipStakeDto>) {
      return (data as List)
              .map((e) => deserialize<_ie0mmp60.OwnershipStakeDto>(e))
              .toList()
          as T;
    }
    if (t == List<_ixd3sbra.OfficerAppointmentDto>) {
      return (data as List)
              .map((e) => deserialize<_ixd3sbra.OfficerAppointmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_irue1m28.PersonCompanyLinkDto>) {
      return (data as List)
              .map((e) => deserialize<_irue1m28.PersonCompanyLinkDto>(e))
              .toList()
          as T;
    }
    if (t == List<_iy242emr.SharedConnectionDto>) {
      return (data as List)
              .map((e) => deserialize<_iy242emr.SharedConnectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_ifj5fb5b.SanctionsMatchDto>) {
      return (data as List)
              .map((e) => deserialize<_ifj5fb5b.SanctionsMatchDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i8sgnsxd.WatchlistScreeningItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i8sgnsxd.WatchlistScreeningItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_iqvt3mci.EntitySearchResultDto>) {
      return (data as List)
              .map((e) => deserialize<_iqvt3mci.EntitySearchResultDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i1fpz4ve.WatchlistItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i1fpz4ve.WatchlistItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i2qdnw0g.ConnectionPathDto>) {
      return (data as List)
              .map((e) => deserialize<_i2qdnw0g.ConnectionPathDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i0x4yyc9.ConnectorStatusDto>) {
      return (data as List)
              .map((e) => deserialize<_i0x4yyc9.ConnectorStatusDto>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iqkfk4co.AccessAuditLog => 'AccessAuditLog',
      _ig6mbhbe.AsicIngestSummaryDto => 'AsicIngestSummaryDto',
      _ie92j4gl.AssertionState => 'AssertionState',
      _ifnwi8y5.CanonicalEntity => 'CanonicalEntity',
      _igwm4gxz.ConnectionHopDto => 'ConnectionHopDto',
      _ipun92mi.ConnectionPathDto => 'ConnectionPathDto',
      _ipgshtqo.ConnectorStatusDto => 'ConnectorStatusDto',
      _isbiycc1.EntityDossierDto => 'EntityDossierDto',
      _i1yrclxh.EntityIdentifier => 'EntityIdentifier',
      _iuzzio6g.EntityKind => 'EntityKind',
      _iy67e905.EntitySearchResultDto => 'EntitySearchResultDto',
      _izw8z7ou.Greeting => 'Greeting',
      _ij72z7n9.IdentifierScheme => 'IdentifierScheme',
      _i13y40a6.NormalizedIdentifierDto => 'NormalizedIdentifierDto',
      _ixd3sbra.OfficerAppointmentDto => 'OfficerAppointmentDto',
      _i33rl2pg.OwnershipDiffDto => 'OwnershipDiffDto',
      _iz49pam1.OwnershipDiffItemDto => 'OwnershipDiffItemDto',
      _i9kglnfz.OwnershipEdge => 'OwnershipEdge',
      _i07c12oe.OwnershipGraphDto => 'OwnershipGraphDto',
      _ie0mmp60.OwnershipStakeDto => 'OwnershipStakeDto',
      _irue1m28.PersonCompanyLinkDto => 'PersonCompanyLinkDto',
      _iawv9y9m.RelationshipType => 'RelationshipType',
      _ifj5fb5b.SanctionsMatchDto => 'SanctionsMatchDto',
      _iphcd0ma.SanctionsScreeningResultDto => 'SanctionsScreeningResultDto',
      _iy242emr.SharedConnectionDto => 'SharedConnectionDto',
      _in4dgkw1.SourceAssertion => 'SourceAssertion',
      _iveix5um.TransparencyStatsDto => 'TransparencyStatsDto',
      _i6704rj1.TreeExpansionSummaryDto => 'TreeExpansionSummaryDto',
      _itrpq4dv.WatchlistEntry => 'WatchlistEntry',
      _ic3vv805.WatchlistItemDto => 'WatchlistItemDto',
      _i8sgnsxd.WatchlistScreeningItemDto => 'WatchlistScreeningItemDto',
      _imznpwnb.WatchlistScreeningResultDto => 'WatchlistScreeningResultDto',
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
      case _ig6mbhbe.AsicIngestSummaryDto():
        return 'AsicIngestSummaryDto';
      case _ie92j4gl.AssertionState():
        return 'AssertionState';
      case _ifnwi8y5.CanonicalEntity():
        return 'CanonicalEntity';
      case _igwm4gxz.ConnectionHopDto():
        return 'ConnectionHopDto';
      case _ipun92mi.ConnectionPathDto():
        return 'ConnectionPathDto';
      case _ipgshtqo.ConnectorStatusDto():
        return 'ConnectorStatusDto';
      case _isbiycc1.EntityDossierDto():
        return 'EntityDossierDto';
      case _i1yrclxh.EntityIdentifier():
        return 'EntityIdentifier';
      case _iuzzio6g.EntityKind():
        return 'EntityKind';
      case _iy67e905.EntitySearchResultDto():
        return 'EntitySearchResultDto';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ij72z7n9.IdentifierScheme():
        return 'IdentifierScheme';
      case _i13y40a6.NormalizedIdentifierDto():
        return 'NormalizedIdentifierDto';
      case _ixd3sbra.OfficerAppointmentDto():
        return 'OfficerAppointmentDto';
      case _i33rl2pg.OwnershipDiffDto():
        return 'OwnershipDiffDto';
      case _iz49pam1.OwnershipDiffItemDto():
        return 'OwnershipDiffItemDto';
      case _i9kglnfz.OwnershipEdge():
        return 'OwnershipEdge';
      case _i07c12oe.OwnershipGraphDto():
        return 'OwnershipGraphDto';
      case _ie0mmp60.OwnershipStakeDto():
        return 'OwnershipStakeDto';
      case _irue1m28.PersonCompanyLinkDto():
        return 'PersonCompanyLinkDto';
      case _iawv9y9m.RelationshipType():
        return 'RelationshipType';
      case _ifj5fb5b.SanctionsMatchDto():
        return 'SanctionsMatchDto';
      case _iphcd0ma.SanctionsScreeningResultDto():
        return 'SanctionsScreeningResultDto';
      case _iy242emr.SharedConnectionDto():
        return 'SharedConnectionDto';
      case _in4dgkw1.SourceAssertion():
        return 'SourceAssertion';
      case _iveix5um.TransparencyStatsDto():
        return 'TransparencyStatsDto';
      case _i6704rj1.TreeExpansionSummaryDto():
        return 'TreeExpansionSummaryDto';
      case _itrpq4dv.WatchlistEntry():
        return 'WatchlistEntry';
      case _ic3vv805.WatchlistItemDto():
        return 'WatchlistItemDto';
      case _i8sgnsxd.WatchlistScreeningItemDto():
        return 'WatchlistScreeningItemDto';
      case _imznpwnb.WatchlistScreeningResultDto():
        return 'WatchlistScreeningResultDto';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'AsicIngestSummaryDto') {
      return deserialize<_ig6mbhbe.AsicIngestSummaryDto>(data['data']);
    }
    if (dataClassName == 'AssertionState') {
      return deserialize<_ie92j4gl.AssertionState>(data['data']);
    }
    if (dataClassName == 'CanonicalEntity') {
      return deserialize<_ifnwi8y5.CanonicalEntity>(data['data']);
    }
    if (dataClassName == 'ConnectionHopDto') {
      return deserialize<_igwm4gxz.ConnectionHopDto>(data['data']);
    }
    if (dataClassName == 'ConnectionPathDto') {
      return deserialize<_ipun92mi.ConnectionPathDto>(data['data']);
    }
    if (dataClassName == 'ConnectorStatusDto') {
      return deserialize<_ipgshtqo.ConnectorStatusDto>(data['data']);
    }
    if (dataClassName == 'EntityDossierDto') {
      return deserialize<_isbiycc1.EntityDossierDto>(data['data']);
    }
    if (dataClassName == 'EntityIdentifier') {
      return deserialize<_i1yrclxh.EntityIdentifier>(data['data']);
    }
    if (dataClassName == 'EntityKind') {
      return deserialize<_iuzzio6g.EntityKind>(data['data']);
    }
    if (dataClassName == 'EntitySearchResultDto') {
      return deserialize<_iy67e905.EntitySearchResultDto>(data['data']);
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
    if (dataClassName == 'OfficerAppointmentDto') {
      return deserialize<_ixd3sbra.OfficerAppointmentDto>(data['data']);
    }
    if (dataClassName == 'OwnershipDiffDto') {
      return deserialize<_i33rl2pg.OwnershipDiffDto>(data['data']);
    }
    if (dataClassName == 'OwnershipDiffItemDto') {
      return deserialize<_iz49pam1.OwnershipDiffItemDto>(data['data']);
    }
    if (dataClassName == 'OwnershipEdge') {
      return deserialize<_i9kglnfz.OwnershipEdge>(data['data']);
    }
    if (dataClassName == 'OwnershipGraphDto') {
      return deserialize<_i07c12oe.OwnershipGraphDto>(data['data']);
    }
    if (dataClassName == 'OwnershipStakeDto') {
      return deserialize<_ie0mmp60.OwnershipStakeDto>(data['data']);
    }
    if (dataClassName == 'PersonCompanyLinkDto') {
      return deserialize<_irue1m28.PersonCompanyLinkDto>(data['data']);
    }
    if (dataClassName == 'RelationshipType') {
      return deserialize<_iawv9y9m.RelationshipType>(data['data']);
    }
    if (dataClassName == 'SanctionsMatchDto') {
      return deserialize<_ifj5fb5b.SanctionsMatchDto>(data['data']);
    }
    if (dataClassName == 'SanctionsScreeningResultDto') {
      return deserialize<_iphcd0ma.SanctionsScreeningResultDto>(data['data']);
    }
    if (dataClassName == 'SharedConnectionDto') {
      return deserialize<_iy242emr.SharedConnectionDto>(data['data']);
    }
    if (dataClassName == 'SourceAssertion') {
      return deserialize<_in4dgkw1.SourceAssertion>(data['data']);
    }
    if (dataClassName == 'TransparencyStatsDto') {
      return deserialize<_iveix5um.TransparencyStatsDto>(data['data']);
    }
    if (dataClassName == 'TreeExpansionSummaryDto') {
      return deserialize<_i6704rj1.TreeExpansionSummaryDto>(data['data']);
    }
    if (dataClassName == 'WatchlistEntry') {
      return deserialize<_itrpq4dv.WatchlistEntry>(data['data']);
    }
    if (dataClassName == 'WatchlistItemDto') {
      return deserialize<_ic3vv805.WatchlistItemDto>(data['data']);
    }
    if (dataClassName == 'WatchlistScreeningItemDto') {
      return deserialize<_i8sgnsxd.WatchlistScreeningItemDto>(data['data']);
    }
    if (dataClassName == 'WatchlistScreeningResultDto') {
      return deserialize<_imznpwnb.WatchlistScreeningResultDto>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('earendil', this);
    _iacs.Protocol().registerHostProtocol('earendil', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _iqkfk4co.AccessAuditLog:
        return _iqkfk4co.AccessAuditLog.t;
      case _ifnwi8y5.CanonicalEntity:
        return _ifnwi8y5.CanonicalEntity.t;
      case _i1yrclxh.EntityIdentifier:
        return _i1yrclxh.EntityIdentifier.t;
      case _i9kglnfz.OwnershipEdge:
        return _i9kglnfz.OwnershipEdge.t;
      case _in4dgkw1.SourceAssertion:
        return _in4dgkw1.SourceAssertion.t;
      case _itrpq4dv.WatchlistEntry:
        return _itrpq4dv.WatchlistEntry.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
