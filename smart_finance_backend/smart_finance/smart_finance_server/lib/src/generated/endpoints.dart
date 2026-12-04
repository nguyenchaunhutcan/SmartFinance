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
import 'package:serverpod/serverpod.dart' as _i1;
import '../auth/email_idp_endpoint.dart' as _i2;
import '../auth/jwt_refresh_endpoint.dart' as _i3;
import '../endpoints/account_profile_endpoint.dart' as _i4;
import '../endpoints/analytics_endpoint.dart' as _i5;
import '../endpoints/finance_endpoint.dart' as _i6;
import '../endpoints/gamification_endpoint.dart' as _i7;
import '../endpoints/receipt_endpoint.dart' as _i8;
import '../greetings/greeting_endpoint.dart' as _i9;
import 'dart:typed_data' as _i10;
import 'package:smart_finance_server/src/generated/create_finance_transaction_request.dart'
    as _i11;
import 'package:smart_finance_server/src/generated/update_finance_settings_request.dart'
    as _i12;
import 'package:smart_finance_server/src/generated/recurring_payment_request.dart'
    as _i13;
import 'package:smart_finance_server/src/generated/import_local_snapshot_request.dart'
    as _i14;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i15;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i16;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'emailIdp': _i2.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _i3.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'accountProfile': _i4.AccountProfileEndpoint()
        ..initialize(
          server,
          'accountProfile',
          null,
        ),
      'analytics': _i5.AnalyticsEndpoint()
        ..initialize(
          server,
          'analytics',
          null,
        ),
      'finance': _i6.FinanceEndpoint()
        ..initialize(
          server,
          'finance',
          null,
        ),
      'gamification': _i7.GamificationEndpoint()
        ..initialize(
          server,
          'gamification',
          null,
        ),
      'receipt': _i8.ReceiptEndpoint()
        ..initialize(
          server,
          'receipt',
          null,
        ),
      'greeting': _i9.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _i1.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'startRegistration': _i1.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _i1.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _i1.ParameterDescription(
              name: 'accountRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _i1.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _i1.ParameterDescription(
              name: 'registrationToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _i1.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _i1.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _i1.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _i1.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _i1.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _i1.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _i1.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _i1.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _i1.ParameterDescription(
              name: 'refreshToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['jwtRefresh'] as _i3.JwtRefreshEndpoint)
                  .refreshAccessToken(
                    session,
                    refreshToken: params['refreshToken'],
                  ),
        ),
      },
    );
    connectors['accountProfile'] = _i1.EndpointConnector(
      name: 'accountProfile',
      endpoint: endpoints['accountProfile']!,
      methodConnectors: {
        'changeFullName': _i1.MethodConnector(
          name: 'changeFullName',
          params: {
            'fullName': _i1.ParameterDescription(
              name: 'fullName',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['accountProfile'] as _i4.AccountProfileEndpoint)
                      .changeFullName(
                        session,
                        params['fullName'],
                      ),
        ),
        'removeUserImage': _i1.MethodConnector(
          name: 'removeUserImage',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['accountProfile'] as _i4.AccountProfileEndpoint)
                      .removeUserImage(session),
        ),
        'setUserImage': _i1.MethodConnector(
          name: 'setUserImage',
          params: {
            'image': _i1.ParameterDescription(
              name: 'image',
              type: _i1.getType<_i10.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['accountProfile'] as _i4.AccountProfileEndpoint)
                      .setUserImage(
                        session,
                        params['image'],
                      ),
        ),
        'changeUserName': _i1.MethodConnector(
          name: 'changeUserName',
          params: {
            'userName': _i1.ParameterDescription(
              name: 'userName',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['accountProfile'] as _i4.AccountProfileEndpoint)
                      .changeUserName(
                        session,
                        params['userName'],
                      ),
        ),
        'get': _i1.MethodConnector(
          name: 'get',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['accountProfile'] as _i4.AccountProfileEndpoint)
                      .get(session),
        ),
      },
    );
    connectors['analytics'] = _i1.EndpointConnector(
      name: 'analytics',
      endpoint: endpoints['analytics']!,
      methodConnectors: {
        'getMonthlyAnalytics': _i1.MethodConnector(
          name: 'getMonthlyAnalytics',
          params: {
            'monthYear': _i1.ParameterDescription(
              name: 'monthYear',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'walletType': _i1.ParameterDescription(
              name: 'walletType',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['analytics'] as _i5.AnalyticsEndpoint)
                  .getMonthlyAnalytics(
                    session,
                    params['monthYear'],
                    params['walletType'],
                  ),
        ),
        'getExpenseBreakdown': _i1.MethodConnector(
          name: 'getExpenseBreakdown',
          params: {
            'monthYear': _i1.ParameterDescription(
              name: 'monthYear',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['analytics'] as _i5.AnalyticsEndpoint)
                  .getExpenseBreakdown(
                    session,
                    params['monthYear'],
                  ),
        ),
        'requestExportCSV': _i1.MethodConnector(
          name: 'requestExportCSV',
          params: {
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'format': _i1.ParameterDescription(
              name: 'format',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['analytics'] as _i5.AnalyticsEndpoint)
                  .requestExportCSV(
                    session,
                    params['userId'],
                    params['format'],
                  ),
        ),
        'incrementCategoryExpense': _i1.MethodConnector(
          name: 'incrementCategoryExpense',
          params: {
            'monthYear': _i1.ParameterDescription(
              name: 'monthYear',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'amount': _i1.ParameterDescription(
              name: 'amount',
              type: _i1.getType<double>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['analytics'] as _i5.AnalyticsEndpoint)
                  .incrementCategoryExpense(
                    session,
                    params['monthYear'],
                    params['category'],
                    params['amount'],
                  ),
        ),
      },
    );
    connectors['finance'] = _i1.EndpointConnector(
      name: 'finance',
      endpoint: endpoints['finance']!,
      methodConnectors: {
        'getSnapshot': _i1.MethodConnector(
          name: 'getSnapshot',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['finance'] as _i6.FinanceEndpoint)
                  .getSnapshot(session),
        ),
        'createTransaction': _i1.MethodConnector(
          name: 'createTransaction',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i11.CreateFinanceTransactionRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['finance'] as _i6.FinanceEndpoint)
                  .createTransaction(
                    session,
                    params['request'],
                  ),
        ),
        'deleteTransaction': _i1.MethodConnector(
          name: 'deleteTransaction',
          params: {
            'clientId': _i1.ParameterDescription(
              name: 'clientId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['finance'] as _i6.FinanceEndpoint)
                  .deleteTransaction(
                    session,
                    params['clientId'],
                  ),
        ),
        'updateSettings': _i1.MethodConnector(
          name: 'updateSettings',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i12.UpdateFinanceSettingsRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['finance'] as _i6.FinanceEndpoint).updateSettings(
                    session,
                    params['request'],
                  ),
        ),
        'createRecurring': _i1.MethodConnector(
          name: 'createRecurring',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i13.RecurringPaymentRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['finance'] as _i6.FinanceEndpoint).createRecurring(
                    session,
                    params['request'],
                  ),
        ),
        'updateRecurring': _i1.MethodConnector(
          name: 'updateRecurring',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i13.RecurringPaymentRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['finance'] as _i6.FinanceEndpoint).updateRecurring(
                    session,
                    params['request'],
                  ),
        ),
        'toggleRecurring': _i1.MethodConnector(
          name: 'toggleRecurring',
          params: {
            'clientId': _i1.ParameterDescription(
              name: 'clientId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'enabled': _i1.ParameterDescription(
              name: 'enabled',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['finance'] as _i6.FinanceEndpoint).toggleRecurring(
                    session,
                    params['clientId'],
                    params['enabled'],
                  ),
        ),
        'deleteRecurring': _i1.MethodConnector(
          name: 'deleteRecurring',
          params: {
            'clientId': _i1.ParameterDescription(
              name: 'clientId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['finance'] as _i6.FinanceEndpoint).deleteRecurring(
                    session,
                    params['clientId'],
                  ),
        ),
        'importLocalSnapshot': _i1.MethodConnector(
          name: 'importLocalSnapshot',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i14.ImportLocalSnapshotRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['finance'] as _i6.FinanceEndpoint)
                  .importLocalSnapshot(
                    session,
                    params['request'],
                  ),
        ),
      },
    );
    connectors['gamification'] = _i1.EndpointConnector(
      name: 'gamification',
      endpoint: endpoints['gamification']!,
      methodConnectors: {
        'getUserProfile': _i1.MethodConnector(
          name: 'getUserProfile',
          params: {
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['gamification'] as _i7.GamificationEndpoint)
                  .getUserProfile(
                    session,
                    params['userId'],
                  ),
        ),
        'getUnlockedBadges': _i1.MethodConnector(
          name: 'getUnlockedBadges',
          params: {
            'userId': _i1.ParameterDescription(
              name: 'userId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['gamification'] as _i7.GamificationEndpoint)
                  .getUnlockedBadges(
                    session,
                    params['userId'],
                  ),
        ),
      },
    );
    connectors['receipt'] = _i1.EndpointConnector(
      name: 'receipt',
      endpoint: endpoints['receipt']!,
      methodConnectors: {
        'createUploadTicket': _i1.MethodConnector(
          name: 'createUploadTicket',
          params: {
            'transactionClientId': _i1.ParameterDescription(
              name: 'transactionClientId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'mimeType': _i1.ParameterDescription(
              name: 'mimeType',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'contentLength': _i1.ParameterDescription(
              name: 'contentLength',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['receipt'] as _i8.ReceiptEndpoint)
                  .createUploadTicket(
                    session,
                    params['transactionClientId'],
                    params['mimeType'],
                    params['contentLength'],
                  ),
        ),
        'verifyUpload': _i1.MethodConnector(
          name: 'verifyUpload',
          params: {
            'transactionClientId': _i1.ParameterDescription(
              name: 'transactionClientId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'path': _i1.ParameterDescription(
              name: 'path',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['receipt'] as _i8.ReceiptEndpoint).verifyUpload(
                    session,
                    params['transactionClientId'],
                    params['path'],
                  ),
        ),
        'downloadReceipt': _i1.MethodConnector(
          name: 'downloadReceipt',
          params: {
            'transactionClientId': _i1.ParameterDescription(
              name: 'transactionClientId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['receipt'] as _i8.ReceiptEndpoint).downloadReceipt(
                    session,
                    params['transactionClientId'],
                  ),
        ),
      },
    );
    connectors['greeting'] = _i1.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _i1.MethodConnector(
          name: 'hello',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['greeting'] as _i9.GreetingEndpoint).hello(
                session,
                params['name'],
              ),
        ),
      },
    );
    modules['serverpod_auth_idp'] = _i15.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_core'] = _i16.Endpoints()
      ..initializeEndpoints(server);
  }
}
