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
import 'dart:async' as _ida;
import 'package:earendil_client/src/protocol/asic_ingest_summary_dto.dart'
    as _i6o4e1yh;
import 'package:earendil_client/src/protocol/canonical_entity.dart'
    as _it0asdf0;
import 'package:earendil_client/src/protocol/connection_path_dto.dart'
    as _iayontls;
import 'package:earendil_client/src/protocol/connector_status_dto.dart'
    as _iy9jbq58;
import 'package:earendil_client/src/protocol/entity_dossier_dto.dart'
    as _i7uypqi1;
import 'package:earendil_client/src/protocol/entity_kind.dart' as _isxxxb4t;
import 'package:earendil_client/src/protocol/entity_search_result_dto.dart'
    as _i9fv6tyk;
import 'package:earendil_client/src/protocol/greetings/greeting.dart'
    as _iq1r9zij;
import 'package:earendil_client/src/protocol/identifier_scheme.dart'
    as _ikozvzlz;
import 'package:earendil_client/src/protocol/normalized_identifier_dto.dart'
    as _i67lszeo;
import 'package:earendil_client/src/protocol/ownership_diff_dto.dart'
    as _iludg53e;
import 'package:earendil_client/src/protocol/ownership_graph_dto.dart'
    as _im7s8jml;
import 'package:earendil_client/src/protocol/sanctions_screening_result_dto.dart'
    as _ir4l0c7t;
import 'package:earendil_client/src/protocol/transparency_stats_dto.dart'
    as _izquwc6v;
import 'package:earendil_client/src/protocol/tree_expansion_summary_dto.dart'
    as _iwvoplxt;
import 'package:earendil_client/src/protocol/watchlist_item_dto.dart'
    as _ikr827ze;
import 'package:earendil_client/src/protocol/watchlist_screening_result_dto.dart'
    as _irijkdzz;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Core Earendil company & people transparency RPC endpoint.
/// {@category Endpoint}
class EndpointTransparency extends _isc.EndpointRef {
  EndpointTransparency(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'transparency';

  _ida.Future<String> health() => caller.callServerEndpoint<String>(
    'transparency',
    'health',
    {},
  );

  _ida.Future<_i67lszeo.NormalizedIdentifierDto> normalizeIdentifier({
    required String country,
    required _ikozvzlz.IdentifierScheme scheme,
    required String value,
  }) => caller.callServerEndpoint<_i67lszeo.NormalizedIdentifierDto>(
    'transparency',
    'normalizeIdentifier',
    {
      'country': country,
      'scheme': scheme,
      'value': value,
    },
  );

  /// Searches persisted entities and queries live GLEIF + configured/sandbox connectors.
  _ida.Future<List<_i9fv6tyk.EntitySearchResultDto>> searchEntities({
    required String query,
    String? country,
    _ikozvzlz.IdentifierScheme? scheme,
    _isxxxb4t.EntityKind? kind,
    required bool includeLiveGleif,
    required int limit,
  }) => caller.callServerEndpoint<List<_i9fv6tyk.EntitySearchResultDto>>(
    'transparency',
    'searchEntities',
    {
      'query': query,
      'country': country,
      'scheme': scheme,
      'kind': kind,
      'includeLiveGleif': includeLiveGleif,
      'limit': limit,
    },
  );

  /// Returns an entity's full dossier, optionally hydrating live GLEIF Level 2 edges first.
  _ida.Future<_i7uypqi1.EntityDossierDto?> getEntityDossier({
    required _isc.UuidValue entityId,
    required bool hydrateLive,
  }) => caller.callServerEndpoint<_i7uypqi1.EntityDossierDto?>(
    'transparency',
    'getEntityDossier',
    {
      'entityId': entityId,
      'hydrateLive': hydrateLive,
    },
  );

  /// Returns the ownership & people transparency graph around an entity.
  _ida.Future<_im7s8jml.OwnershipGraphDto?> getOwnershipGraph({
    required _isc.UuidValue entityId,
    DateTime? asOf,
    required bool hydrateLive,
  }) => caller.callServerEndpoint<_im7s8jml.OwnershipGraphDto?>(
    'transparency',
    'getOwnershipGraph',
    {
      'entityId': entityId,
      'asOf': asOf,
      'hydrateLive': hydrateLive,
    },
  );

  /// Compares effective ownership stakes and officers between two historical dates.
  _ida.Future<_iludg53e.OwnershipDiffDto?> getOwnershipDiff({
    required _isc.UuidValue entityId,
    required DateTime fromDate,
    required DateTime toDate,
  }) => caller.callServerEndpoint<_iludg53e.OwnershipDiffDto?>(
    'transparency',
    'getOwnershipDiff',
    {
      'entityId': entityId,
      'fromDate': fromDate,
      'toDate': toDate,
    },
  );

  /// Lists all companies and people currently tracked on the PostgreSQL watchlist.
  _ida.Future<List<_ikr827ze.WatchlistItemDto>> listWatchlist() =>
      caller.callServerEndpoint<List<_ikr827ze.WatchlistItemDto>>(
        'transparency',
        'listWatchlist',
        {},
      );

  /// Adds or removes an entity from the PostgreSQL watchlist.
  _ida.Future<bool> toggleWatchlist({
    required _isc.UuidValue entityId,
    String? note,
  }) => caller.callServerEndpoint<bool>(
    'transparency',
    'toggleWatchlist',
    {
      'entityId': entityId,
      'note': note,
    },
  );

  /// Updates the investigator note on a watched entity in PostgreSQL.
  _ida.Future<_ikr827ze.WatchlistItemDto?> updateWatchlistNote({
    required _isc.UuidValue entityId,
    String? note,
  }) => caller.callServerEndpoint<_ikr827ze.WatchlistItemDto?>(
    'transparency',
    'updateWatchlistNote',
    {
      'entityId': entityId,
      'note': note,
    },
  );

  /// Screens an entity and all connected UBOs, officers, and subsidiaries in
  /// its active ownership graph against the live US Treasury OFAC SDN list.
  _ida.Future<_ir4l0c7t.SanctionsScreeningResultDto> screenEntitySanctions({
    required _isc.UuidValue entityId,
  }) => caller.callServerEndpoint<_ir4l0c7t.SanctionsScreeningResultDto>(
    'transparency',
    'screenEntitySanctions',
    {'entityId': entityId},
  );

  /// Batch-screens every entity on the PostgreSQL watchlist against the live
  /// US OFAC SDN + UN Consolidated + UK OFSI sanctions lists.
  _ida.Future<_irijkdzz.WatchlistScreeningResultDto> screenWatchlist() =>
      caller.callServerEndpoint<_irijkdzz.WatchlistScreeningResultDto>(
        'transparency',
        'screenWatchlist',
        {},
      );

  /// Screens any arbitrary company or natural-person name against the live
  /// US Treasury OFAC SDN list.
  _ida.Future<_ir4l0c7t.SanctionsScreeningResultDto> screenAdHocName({
    required String queryName,
  }) => caller.callServerEndpoint<_ir4l0c7t.SanctionsScreeningResultDto>(
    'transparency',
    'screenAdHocName',
    {'queryName': queryName},
  );

  /// Parses and ingests an AU ASIC bulk CSV snapshot with CC-BY-4.0 SHA-256 provenance.
  _ida.Future<_i6o4e1yh.AsicIngestSummaryDto> ingestAuAsicCsv({
    required String csvContent,
  }) => caller.callServerEndpoint<_i6o4e1yh.AsicIngestSummaryDto>(
    'transparency',
    'ingestAuAsicCsv',
    {'csvContent': csvContent},
  );

  /// Reconciles cross-registry identifiers (e.g., US SEC CIK <-> GLEIF LEI) onto
  /// the same canonical entity and safely merges any duplicate record.
  _ida.Future<_it0asdf0.CanonicalEntity?> reconcileCrossRegistryEntity({
    required _isc.UuidValue entityId,
  }) => caller.callServerEndpoint<_it0asdf0.CanonicalEntity?>(
    'transparency',
    'reconcileCrossRegistryEntity',
    {'entityId': entityId},
  );

  /// Performs bounded live multi-hop corporate tree expansion across GLEIF Level 2
  /// and US SEC EDGAR Exhibit 21 filings, persisting discovered entities & edges.
  _ida.Future<_iwvoplxt.TreeExpansionSummaryDto> expandCorporateTree({
    required _isc.UuidValue entityId,
    required int maxDepth,
  }) => caller.callServerEndpoint<_iwvoplxt.TreeExpansionSummaryDto>(
    'transparency',
    'expandCorporateTree',
    {
      'entityId': entityId,
      'maxDepth': maxDepth,
    },
  );

  /// Finds shortest connection paths between two entities ("How are A & B connected?").
  _ida.Future<List<_iayontls.ConnectionPathDto>> findConnectionPaths({
    required _isc.UuidValue fromEntityId,
    required _isc.UuidValue toEntityId,
    DateTime? asOf,
  }) => caller.callServerEndpoint<List<_iayontls.ConnectionPathDto>>(
    'transparency',
    'findConnectionPaths',
    {
      'fromEntityId': fromEntityId,
      'toEntityId': toEntityId,
      'asOf': asOf,
    },
  );

  /// Exports a structured, SHA-256 provenance-verified JSON transparency dossier.
  _ida.Future<String?> exportDossierJson({required _isc.UuidValue entityId}) =>
      caller.callServerEndpoint<String?>(
        'transparency',
        'exportDossierJson',
        {'entityId': entityId},
      );

  /// Exports an OpenOwnership Beneficial Ownership Data Standard (BODS) v0.4 JSON array.
  _ida.Future<String?> exportBodsV04Json({
    required _isc.UuidValue entityId,
    DateTime? asOf,
  }) => caller.callServerEndpoint<String?>(
    'transparency',
    'exportBodsV04Json',
    {
      'entityId': entityId,
      'asOf': asOf,
    },
  );

  /// Lists all official open connectors and their Live vs Sandbox Mock status.
  _ida.Future<List<_iy9jbq58.ConnectorStatusDto>> listConnectorStatuses() =>
      caller.callServerEndpoint<List<_iy9jbq58.ConnectorStatusDto>>(
        'transparency',
        'listConnectorStatuses',
        {},
      );

  /// Returns live PostgreSQL entity, identifier, assertion, and edge telemetry.
  _ida.Future<_izquwc6v.TransparencyStatsDto> getStats() =>
      caller.callServerEndpoint<_izquwc6v.TransparencyStatsDto>(
        'transparency',
        'getStats',
        {},
      );

  /// Idempotently seeds the cross-border NZ/AU/UK sandbox group.
  _ida.Future<List<_i9fv6tyk.EntitySearchResultDto>> seedSandboxDemo() =>
      caller.callServerEndpoint<List<_i9fv6tyk.EntitySearchResultDto>>(
        'transparency',
        'seedSandboxDemo',
        {},
      );

  /// Idempotently hydrates live GLEIF groups + sandbox demo group on first visit.
  _ida.Future<List<_i9fv6tyk.EntitySearchResultDto>> ensureShowcaseSeeded() =>
      caller.callServerEndpoint<List<_i9fv6tyk.EntitySearchResultDto>>(
        'transparency',
        'ensureShowcaseSeeded',
        {},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_iq1r9zij.Greeting> hello(String name) =>
      caller.callServerEndpoint<_iq1r9zij.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointTransparency transparency = EndpointTransparency(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'transparency': transparency,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
