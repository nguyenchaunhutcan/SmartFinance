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
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i1;
import 'package:serverpod_client/serverpod_client.dart' as _i2;
import 'dart:async' as _i3;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i4;
import 'dart:typed_data' as _i5;
import 'package:smart_finance_client/src/protocol/analytics_summary.dart'
    as _i6;
import 'package:smart_finance_client/src/protocol/finance_snapshot.dart' as _i7;
import 'package:smart_finance_client/src/protocol/create_finance_transaction_request.dart'
    as _i8;
import 'package:smart_finance_client/src/protocol/update_finance_settings_request.dart'
    as _i9;
import 'package:smart_finance_client/src/protocol/recurring_payment_request.dart'
    as _i10;
import 'package:smart_finance_client/src/protocol/import_local_snapshot_result.dart'
    as _i11;
import 'package:smart_finance_client/src/protocol/import_local_snapshot_request.dart'
    as _i12;
import 'package:smart_finance_client/src/protocol/gamification_profile.dart'
    as _i13;
import 'package:smart_finance_client/src/protocol/user_badge.dart' as _i14;
import 'package:smart_finance_client/src/protocol/receipt_upload_ticket.dart'
    as _i15;
import 'package:smart_finance_client/src/protocol/greetings/greeting.dart'
    as _i16;
import 'protocol.dart' as _i17;

/// By extending [EmailIdpBaseEndpoint], the email identity provider endpoints
/// are made available on the server and enable the corresponding sign-in widget
/// on the client.
/// {@category Endpoint}
class EndpointEmailIdp extends _i1.EndpointEmailIdpBase {
  EndpointEmailIdp(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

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
  _i3.Future<_i4.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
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
  /// Always returns a account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  @override
  _i3.Future<_i2.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_i2.UuidValue>(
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
  _i3.Future<String> verifyRegistrationCode({
    required _i2.UuidValue accountRequestId,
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
  _i3.Future<_i4.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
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
  _i3.Future<_i2.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_i2.UuidValue>(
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
  _i3.Future<String> verifyPasswordResetCode({
    required _i2.UuidValue passwordResetRequestId,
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
  _i3.Future<void> finishPasswordReset({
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
  _i3.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _i4.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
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
  _i3.Future<_i4.AuthSuccess> refreshAccessToken({
    required String refreshToken,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'jwtRefresh',
    'refreshAccessToken',
    {'refreshToken': refreshToken},
    authenticated: false,
  );
}

/// Provides authenticated access to the current user's profile.
///
/// The inherited methods always obtain the user id from the authenticated
/// session, so callers cannot read or update another user's profile.
/// {@category Endpoint}
class EndpointAccountProfile extends _i4.EndpointUserProfileEditBase {
  EndpointAccountProfile(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'accountProfile';

  @override
  _i3.Future<_i4.UserProfileModel> changeFullName(String? fullName) =>
      caller.callServerEndpoint<_i4.UserProfileModel>(
        'accountProfile',
        'changeFullName',
        {'fullName': fullName},
      );

  /// Removes the user's uploaded image, setting it to null.
  ///
  /// The client should handle displaying a placeholder for users without images.
  @override
  _i3.Future<_i4.UserProfileModel> removeUserImage() =>
      caller.callServerEndpoint<_i4.UserProfileModel>(
        'accountProfile',
        'removeUserImage',
        {},
      );

  /// Sets a new user image for the signed in user.
  @override
  _i3.Future<_i4.UserProfileModel> setUserImage(_i5.ByteData image) =>
      caller.callServerEndpoint<_i4.UserProfileModel>(
        'accountProfile',
        'setUserImage',
        {'image': image},
      );

  /// Changes the name of a user.
  @override
  _i3.Future<_i4.UserProfileModel> changeUserName(String? userName) =>
      caller.callServerEndpoint<_i4.UserProfileModel>(
        'accountProfile',
        'changeUserName',
        {'userName': userName},
      );

  /// Returns the user profile of the current user.
  @override
  _i3.Future<_i4.UserProfileModel> get() =>
      caller.callServerEndpoint<_i4.UserProfileModel>(
        'accountProfile',
        'get',
        {},
      );
}

/// {@category Endpoint}
class EndpointAnalytics extends _i2.EndpointRef {
  EndpointAnalytics(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'analytics';

  /// Fetches the monthly analytics summary.
  _i3.Future<_i6.AnalyticsSummary> getMonthlyAnalytics(
    String monthYear,
    String walletType,
  ) => caller.callServerEndpoint<_i6.AnalyticsSummary>(
    'analytics',
    'getMonthlyAnalytics',
    {
      'monthYear': monthYear,
      'walletType': walletType,
    },
  );

  /// Fetches detailed breakdown for Donut charts
  _i3.Future<Map<String, double>> getExpenseBreakdown(String monthYear) =>
      caller.callServerEndpoint<Map<String, double>>(
        'analytics',
        'getExpenseBreakdown',
        {'monthYear': monthYear},
      );

  /// Yêu cầu xuất báo cáo (Non-blocking CSV Export)
  /// Trả về ngay lập tức và đưa công việc vào Message Queue.
  _i3.Future<bool> requestExportCSV(
    int userId,
    String format,
  ) => caller.callServerEndpoint<bool>(
    'analytics',
    'requestExportCSV',
    {
      'userId': userId,
      'format': format,
    },
  );

  /// Trình giả lập Distributed Counters cập nhật chi tiêu
  _i3.Future<void> incrementCategoryExpense(
    String monthYear,
    String category,
    double amount,
  ) => caller.callServerEndpoint<void>(
    'analytics',
    'incrementCategoryExpense',
    {
      'monthYear': monthYear,
      'category': category,
      'amount': amount,
    },
  );
}

/// {@category Endpoint}
class EndpointFinance extends _i2.EndpointRef {
  EndpointFinance(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'finance';

  _i3.Future<_i7.FinanceSnapshot> getSnapshot() =>
      caller.callServerEndpoint<_i7.FinanceSnapshot>(
        'finance',
        'getSnapshot',
        {},
      );

  _i3.Future<_i7.FinanceSnapshot> createTransaction(
    _i8.CreateFinanceTransactionRequest request,
  ) => caller.callServerEndpoint<_i7.FinanceSnapshot>(
    'finance',
    'createTransaction',
    {'request': request},
  );

  _i3.Future<_i7.FinanceSnapshot> deleteTransaction(String clientId) =>
      caller.callServerEndpoint<_i7.FinanceSnapshot>(
        'finance',
        'deleteTransaction',
        {'clientId': clientId},
      );

  _i3.Future<_i7.FinanceSnapshot> updateSettings(
    _i9.UpdateFinanceSettingsRequest request,
  ) => caller.callServerEndpoint<_i7.FinanceSnapshot>(
    'finance',
    'updateSettings',
    {'request': request},
  );

  _i3.Future<_i7.FinanceSnapshot> createRecurring(
    _i10.RecurringPaymentRequest request,
  ) => caller.callServerEndpoint<_i7.FinanceSnapshot>(
    'finance',
    'createRecurring',
    {'request': request},
  );

  _i3.Future<_i7.FinanceSnapshot> updateRecurring(
    _i10.RecurringPaymentRequest request,
  ) => caller.callServerEndpoint<_i7.FinanceSnapshot>(
    'finance',
    'updateRecurring',
    {'request': request},
  );

  _i3.Future<_i7.FinanceSnapshot> toggleRecurring(
    String clientId,
    bool enabled,
  ) => caller.callServerEndpoint<_i7.FinanceSnapshot>(
    'finance',
    'toggleRecurring',
    {
      'clientId': clientId,
      'enabled': enabled,
    },
  );

  _i3.Future<_i7.FinanceSnapshot> deleteRecurring(String clientId) =>
      caller.callServerEndpoint<_i7.FinanceSnapshot>(
        'finance',
        'deleteRecurring',
        {'clientId': clientId},
      );

  _i3.Future<_i11.ImportLocalSnapshotResult> importLocalSnapshot(
    _i12.ImportLocalSnapshotRequest request,
  ) => caller.callServerEndpoint<_i11.ImportLocalSnapshotResult>(
    'finance',
    'importLocalSnapshot',
    {'request': request},
  );
}

/// {@category Endpoint}
class EndpointGamification extends _i2.EndpointRef {
  EndpointGamification(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'gamification';

  /// Fetches the user's gamification profile (score, level, streak).
  _i3.Future<_i13.GamificationProfile> getUserProfile(int userId) =>
      caller.callServerEndpoint<_i13.GamificationProfile>(
        'gamification',
        'getUserProfile',
        {'userId': userId},
      );

  /// Fetches the list of badges earned by the user.
  _i3.Future<List<_i14.UserBadge>> getUnlockedBadges(int userId) =>
      caller.callServerEndpoint<List<_i14.UserBadge>>(
        'gamification',
        'getUnlockedBadges',
        {'userId': userId},
      );
}

/// {@category Endpoint}
class EndpointReceipt extends _i2.EndpointRef {
  EndpointReceipt(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'receipt';

  _i3.Future<_i15.ReceiptUploadTicket> createUploadTicket(
    String transactionClientId,
    String mimeType,
    int contentLength,
  ) => caller.callServerEndpoint<_i15.ReceiptUploadTicket>(
    'receipt',
    'createUploadTicket',
    {
      'transactionClientId': transactionClientId,
      'mimeType': mimeType,
      'contentLength': contentLength,
    },
  );

  _i3.Future<bool> verifyUpload(
    String transactionClientId,
    String path,
  ) => caller.callServerEndpoint<bool>(
    'receipt',
    'verifyUpload',
    {
      'transactionClientId': transactionClientId,
      'path': path,
    },
  );

  _i3.Future<_i5.ByteData> downloadReceipt(String transactionClientId) =>
      caller.callServerEndpoint<_i5.ByteData>(
        'receipt',
        'downloadReceipt',
        {'transactionClientId': transactionClientId},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _i2.EndpointRef {
  EndpointGreeting(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _i3.Future<_i16.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i16.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _i1.Caller(client);
    serverpod_auth_core = _i4.Caller(client);
  }

  late final _i1.Caller serverpod_auth_idp;

  late final _i4.Caller serverpod_auth_core;
}

class Client extends _i2.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i2.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i2.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i17.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    emailIdp = EndpointEmailIdp(this);
    jwtRefresh = EndpointJwtRefresh(this);
    accountProfile = EndpointAccountProfile(this);
    analytics = EndpointAnalytics(this);
    finance = EndpointFinance(this);
    gamification = EndpointGamification(this);
    receipt = EndpointReceipt(this);
    greeting = EndpointGreeting(this);
    modules = Modules(this);
  }

  late final EndpointEmailIdp emailIdp;

  late final EndpointJwtRefresh jwtRefresh;

  late final EndpointAccountProfile accountProfile;

  late final EndpointAnalytics analytics;

  late final EndpointFinance finance;

  late final EndpointGamification gamification;

  late final EndpointReceipt receipt;

  late final EndpointGreeting greeting;

  late final Modules modules;

  @override
  Map<String, _i2.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'accountProfile': accountProfile,
    'analytics': analytics,
    'finance': finance,
    'gamification': gamification,
    'receipt': receipt,
    'greeting': greeting,
  };

  @override
  Map<String, _i2.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
