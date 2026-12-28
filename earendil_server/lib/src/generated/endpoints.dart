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
import 'package:earendil_server/src/generated/entity_kind.dart' as _i69y7zhs;
import 'package:earendil_server/src/generated/identifier_scheme.dart'
    as _i09pz4kd;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/transparency_endpoint.dart' as _iqj1mb4w;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'transparency': _iqj1mb4w.TransparencyEndpoint()
        ..initialize(
          server,
          'transparency',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['transparency'] = _is.EndpointConnector(
      name: 'transparency',
      endpoint: endpoints['transparency']!,
      methodConnectors: {
        'health': _is.MethodConnector(
          name: 'health',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .health(session),
        ),
        'normalizeIdentifier': _is.MethodConnector(
          name: 'normalizeIdentifier',
          params: {
            'country': _is.ParameterDescription(
              name: 'country',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'scheme': _is.ParameterDescription(
              name: 'scheme',
              type: _is.getType<_i09pz4kd.IdentifierScheme>(),
              nullable: false,
            ),
            'value': _is.ParameterDescription(
              name: 'value',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .normalizeIdentifier(
                        session,
                        country: params['country'],
                        scheme: params['scheme'],
                        value: params['value'],
                      ),
        ),
        'searchEntities': _is.MethodConnector(
          name: 'searchEntities',
          params: {
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'country': _is.ParameterDescription(
              name: 'country',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'scheme': _is.ParameterDescription(
              name: 'scheme',
              type: _is.getType<_i09pz4kd.IdentifierScheme?>(),
              nullable: true,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_i69y7zhs.EntityKind?>(),
              nullable: true,
            ),
            'includeLiveGleif': _is.ParameterDescription(
              name: 'includeLiveGleif',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .searchEntities(
                        session,
                        query: params['query'],
                        country: params['country'],
                        scheme: params['scheme'],
                        kind: params['kind'],
                        includeLiveGleif: params['includeLiveGleif'],
                        limit: params['limit'],
                      ),
        ),
        'getEntityDossier': _is.MethodConnector(
          name: 'getEntityDossier',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'hydrateLive': _is.ParameterDescription(
              name: 'hydrateLive',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .getEntityDossier(
                        session,
                        entityId: params['entityId'],
                        hydrateLive: params['hydrateLive'],
                      ),
        ),
        'getOwnershipGraph': _is.MethodConnector(
          name: 'getOwnershipGraph',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'asOf': _is.ParameterDescription(
              name: 'asOf',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
            'hydrateLive': _is.ParameterDescription(
              name: 'hydrateLive',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .getOwnershipGraph(
                        session,
                        entityId: params['entityId'],
                        asOf: params['asOf'],
                        hydrateLive: params['hydrateLive'],
                      ),
        ),
        'getOwnershipDiff': _is.MethodConnector(
          name: 'getOwnershipDiff',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'fromDate': _is.ParameterDescription(
              name: 'fromDate',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'toDate': _is.ParameterDescription(
              name: 'toDate',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .getOwnershipDiff(
                        session,
                        entityId: params['entityId'],
                        fromDate: params['fromDate'],
                        toDate: params['toDate'],
                      ),
        ),
        'listWatchlist': _is.MethodConnector(
          name: 'listWatchlist',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .listWatchlist(session),
        ),
        'toggleWatchlist': _is.MethodConnector(
          name: 'toggleWatchlist',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .toggleWatchlist(
                        session,
                        entityId: params['entityId'],
                        note: params['note'],
                      ),
        ),
        'updateWatchlistNote': _is.MethodConnector(
          name: 'updateWatchlistNote',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .updateWatchlistNote(
                        session,
                        entityId: params['entityId'],
                        note: params['note'],
                      ),
        ),
        'screenEntitySanctions': _is.MethodConnector(
          name: 'screenEntitySanctions',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .screenEntitySanctions(
                        session,
                        entityId: params['entityId'],
                      ),
        ),
        'screenWatchlist': _is.MethodConnector(
          name: 'screenWatchlist',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .screenWatchlist(session),
        ),
        'screenAdHocName': _is.MethodConnector(
          name: 'screenAdHocName',
          params: {
            'queryName': _is.ParameterDescription(
              name: 'queryName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .screenAdHocName(
                        session,
                        queryName: params['queryName'],
                      ),
        ),
        'ingestAuAsicCsv': _is.MethodConnector(
          name: 'ingestAuAsicCsv',
          params: {
            'csvContent': _is.ParameterDescription(
              name: 'csvContent',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .ingestAuAsicCsv(
                        session,
                        csvContent: params['csvContent'],
                      ),
        ),
        'reconcileCrossRegistryEntity': _is.MethodConnector(
          name: 'reconcileCrossRegistryEntity',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .reconcileCrossRegistryEntity(
                        session,
                        entityId: params['entityId'],
                      ),
        ),
        'expandCorporateTree': _is.MethodConnector(
          name: 'expandCorporateTree',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'maxDepth': _is.ParameterDescription(
              name: 'maxDepth',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .expandCorporateTree(
                        session,
                        entityId: params['entityId'],
                        maxDepth: params['maxDepth'],
                      ),
        ),
        'findConnectionPaths': _is.MethodConnector(
          name: 'findConnectionPaths',
          params: {
            'fromEntityId': _is.ParameterDescription(
              name: 'fromEntityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'toEntityId': _is.ParameterDescription(
              name: 'toEntityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'asOf': _is.ParameterDescription(
              name: 'asOf',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .findConnectionPaths(
                        session,
                        fromEntityId: params['fromEntityId'],
                        toEntityId: params['toEntityId'],
                        asOf: params['asOf'],
                      ),
        ),
        'exportDossierJson': _is.MethodConnector(
          name: 'exportDossierJson',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .exportDossierJson(
                        session,
                        entityId: params['entityId'],
                      ),
        ),
        'exportBodsV04Json': _is.MethodConnector(
          name: 'exportBodsV04Json',
          params: {
            'entityId': _is.ParameterDescription(
              name: 'entityId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'asOf': _is.ParameterDescription(
              name: 'asOf',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .exportBodsV04Json(
                        session,
                        entityId: params['entityId'],
                        asOf: params['asOf'],
                      ),
        ),
        'listConnectorStatuses': _is.MethodConnector(
          name: 'listConnectorStatuses',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .listConnectorStatuses(session),
        ),
        'getStats': _is.MethodConnector(
          name: 'getStats',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .getStats(session),
        ),
        'seedSandboxDemo': _is.MethodConnector(
          name: 'seedSandboxDemo',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .seedSandboxDemo(session),
        ),
        'ensureShowcaseSeeded': _is.MethodConnector(
          name: 'ensureShowcaseSeeded',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['transparency'] as _iqj1mb4w.TransparencyEndpoint)
                      .ensureShowcaseSeeded(session),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
