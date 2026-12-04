import 'dart:io';

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

typedef EmailTransport =
    Future<void> Function(
      Message message,
      SmtpServer smtpServer,
    );

enum VerificationEmailPurpose { registration, passwordReset }

class GmailSmtpConfiguration {
  GmailSmtpConfiguration({
    required this.username,
    required this.appPassword,
    this.fromName = 'Smart Finance',
  });

  factory GmailSmtpConfiguration.fromEnvironment([
    Map<String, String>? environment,
  ]) {
    final values = environment ?? Platform.environment;
    final username = values['SMTP_USERNAME']?.trim() ?? '';
    final appPassword =
        values['SMTP_APP_PASSWORD']?.replaceAll(RegExp(r'\s+'), '') ?? '';
    final fromName = values['SMTP_FROM_NAME']?.trim();

    if (username.isEmpty || appPassword.isEmpty) {
      throw const SmtpConfigurationException(
        'Missing SMTP_USERNAME or SMTP_APP_PASSWORD.',
      );
    }

    return GmailSmtpConfiguration(
      username: username,
      appPassword: appPassword,
      fromName: fromName == null || fromName.isEmpty
          ? 'Smart Finance'
          : fromName,
    );
  }

  final String username;
  final String appPassword;
  final String fromName;
}

class SmtpConfigurationException implements Exception {
  const SmtpConfigurationException(this.message);

  final String message;

  @override
  String toString() => 'SmtpConfigurationException: $message';
}

class GmailVerificationEmailService {
  GmailVerificationEmailService({
    required this.configuration,
    EmailTransport? transport,
  }) : _transport = transport ?? _sendWithMailer;

  factory GmailVerificationEmailService.fromEnvironment({
    Map<String, String>? environment,
    EmailTransport? transport,
  }) => GmailVerificationEmailService(
    configuration: GmailSmtpConfiguration.fromEnvironment(environment),
    transport: transport,
  );

  final GmailSmtpConfiguration configuration;
  final EmailTransport _transport;

  Future<void> sendRegistrationCode({
    required String email,
    required String verificationCode,
  }) => _sendCode(
    email: email,
    verificationCode: verificationCode,
    purpose: VerificationEmailPurpose.registration,
  );

  Future<void> sendPasswordResetCode({
    required String email,
    required String verificationCode,
  }) => _sendCode(
    email: email,
    verificationCode: verificationCode,
    purpose: VerificationEmailPurpose.passwordReset,
  );

  Message buildMessage({
    required String email,
    required String verificationCode,
    required VerificationEmailPurpose purpose,
  }) {
    final isRegistration = purpose == VerificationEmailPurpose.registration;
    final action = isRegistration ? 'xác thực tài khoản' : 'đặt lại mật khẩu';
    final subject = isRegistration
        ? 'Mã xác thực tài khoản Smart Finance'
        : 'Mã đặt lại mật khẩu Smart Finance';

    return Message()
      ..from = Address(configuration.username, configuration.fromName)
      ..recipients.add(email)
      ..subject = subject
      ..text =
          '''
Xin chào,

Mã $action Smart Finance của bạn là: $verificationCode

Mã có hiệu lực trong 15 phút. Nếu bạn không yêu cầu thao tác này, hãy bỏ qua email.

Smart Finance
'''
      ..html =
          '''
<div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;color:#1f2937">
  <h2 style="color:#087f5b">Smart Finance</h2>
  <p>Xin chào,</p>
  <p>Mã $action của bạn là:</p>
  <p style="font-size:30px;font-weight:700;letter-spacing:6px;color:#087f5b">$verificationCode</p>
  <p>Mã có hiệu lực trong <strong>15 phút</strong>.</p>
  <p style="color:#6b7280">Nếu bạn không yêu cầu thao tác này, hãy bỏ qua email.</p>
</div>
''';
  }

  Future<void> _sendCode({
    required String email,
    required String verificationCode,
    required VerificationEmailPurpose purpose,
  }) async {
    final message = buildMessage(
      email: email,
      verificationCode: verificationCode,
      purpose: purpose,
    );
    await _transport(
      message,
      gmail(configuration.username, configuration.appPassword),
    );
  }

  static Future<void> _sendWithMailer(
    Message message,
    SmtpServer smtpServer,
  ) async {
    // Return an SMTP failure before the Flutter auth flow's 20 second timeout.
    await send(message, smtpServer, timeout: const Duration(seconds: 15));
  }
}
