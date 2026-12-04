import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:smart_finance_server/src/services/verification_email_callbacks.dart';
import 'package:smart_finance_server/src/services/verification_email_service.dart';
import 'package:test/test.dart';

void main() {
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

  test('registration callback sends the generated code', () async {
    await deliverRegistrationVerificationEmail(
      emailService: service,
      email: 'new.user@example.com',
      verificationCode: '12345678',
      logFailure: (_, _) {},
    );

    expect(sentMessage.recipients.single, 'new.user@example.com');
    expect(sentMessage.text, contains('12345678'));
  });

  test('password-reset callback sends the generated code', () async {
    await deliverPasswordResetVerificationEmail(
      emailService: service,
      email: 'existing.user@example.com',
      verificationCode: '87654321',
      logFailure: (_, _) {},
    );

    expect(sentMessage.recipients.single, 'existing.user@example.com');
    expect(sentMessage.text, contains('87654321'));
  });

  test('SMTP failure is logged and returned as a user-safe error', () async {
    final messages = <String>[];
    final failingService = GmailVerificationEmailService(
      configuration: GmailSmtpConfiguration(
        username: 'sender@gmail.com',
        appPassword: 'abcdefghijklmnop',
      ),
      transport: (_, _) async => throw StateError('transport secret'),
    );

    await expectLater(
      deliverRegistrationVerificationEmail(
        emailService: failingService,
        email: 'new.user@example.com',
        verificationCode: '12345678',
        logFailure: (message, _) => messages.add(message),
      ),
      throwsA(
        predicate(
          (error) =>
              error.toString().contains('Không thể gửi email xác thực') &&
              !error.toString().contains('transport secret'),
        ),
      ),
    );

    expect(messages.single, contains('StateError'));
    expect(messages.single, isNot(contains('transport secret')));
    expect(messages.single, isNot(contains('12345678')));
  });
}
