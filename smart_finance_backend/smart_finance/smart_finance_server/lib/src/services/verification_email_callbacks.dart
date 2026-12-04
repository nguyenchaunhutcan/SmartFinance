import 'verification_email_service.dart';

typedef VerificationEmailFailureLogger =
    void Function(String message, StackTrace stackTrace);

Future<void> deliverRegistrationVerificationEmail({
  required GmailVerificationEmailService emailService,
  required String email,
  required String verificationCode,
  required VerificationEmailFailureLogger logFailure,
}) async {
  try {
    await emailService.sendRegistrationCode(
      email: email,
      verificationCode: verificationCode,
    );
  } catch (error, stackTrace) {
    logFailure(
      '[EmailIdp] Could not send registration email to $email '
      '(${error.runtimeType})',
      stackTrace,
    );
    throw Exception(
      'Không thể gửi email xác thực. '
      'Vui lòng kiểm tra cấu hình SMTP hoặc thử lại.',
    );
  }
}

Future<void> deliverPasswordResetVerificationEmail({
  required GmailVerificationEmailService emailService,
  required String email,
  required String verificationCode,
  required VerificationEmailFailureLogger logFailure,
}) async {
  try {
    await emailService.sendPasswordResetCode(
      email: email,
      verificationCode: verificationCode,
    );
  } catch (error, stackTrace) {
    logFailure(
      '[EmailIdp] Could not send password reset email to $email '
      '(${error.runtimeType})',
      stackTrace,
    );
    throw Exception(
      'Không thể gửi email đặt lại mật khẩu. Vui lòng thử lại sau.',
    );
  }
}
