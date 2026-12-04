import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:smart_finance_server/src/services/verification_email_service.dart';
import 'package:test/test.dart';

void main() {
  group('GmailSmtpConfiguration', () {
    test('reads values and removes spaces from an app password', () {
      final config = GmailSmtpConfiguration.fromEnvironment({
        'SMTP_USERNAME': 'sender@gmail.com',
        'SMTP_APP_PASSWORD': 'abcd efgh ijkl mnop',
        'SMTP_FROM_NAME': 'Ví thông minh',
      });

      expect(config.username, 'sender@gmail.com');
      expect(config.appPassword, 'abcdefghijklmnop');
      expect(config.fromName, 'Ví thông minh');
    });

    test('rejects missing credentials without exposing a secret', () {
      expect(
        () => GmailSmtpConfiguration.fromEnvironment(const {}),
        throwsA(isA<SmtpConfigurationException>()),
      );
    });
  });

  group('GmailVerificationEmailService', () {
    late Message sentMessage;
    late GmailVerificationEmailService service;

    setUp(() {
      service = GmailVerificationEmailService(
        configuration: GmailSmtpConfiguration(
          username: 'sender@gmail.com',
          appPassword: 'abcdefghijklmnop',
        ),
        transport: (message, SmtpServer _) async {
          sentMessage = message;
        },
      );
    });

    test('builds and sends a registration verification email', () async {
      await service.sendRegistrationCode(
        email: 'new.user@example.com',
        verificationCode: '12345678',
      );

      expect(sentMessage.recipients.single, 'new.user@example.com');
      expect(sentMessage.subject, contains('xác thực tài khoản'));
      expect(sentMessage.text, contains('12345678'));
      expect(sentMessage.html, contains('15 phút'));
    });

    test('builds and sends a password reset email', () async {
      await service.sendPasswordResetCode(
        email: 'existing.user@example.com',
        verificationCode: '87654321',
      );

      expect(sentMessage.recipients.single, 'existing.user@example.com');
      expect(sentMessage.subject, contains('đặt lại mật khẩu'));
      expect(sentMessage.text, contains('87654321'));
    });
  });
}
