import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/services/verification_email_callbacks.dart';
import 'src/services/verification_email_service.dart';
import 'src/web/routes/app_config_route.dart';
import 'src/web/routes/root.dart';
import 'package:smart_finance_server/src/future_calls/export_csv_call.dart';
import 'package:smart_finance_server/src/future_calls/nightly_scoring_batch.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod and connect it with your generated code.
  final pod = Serverpod(args, Protocol(), Endpoints());
  final verificationEmailService =
      GmailVerificationEmailService.fromEnvironment();

  // Register Future Calls
  pod.registerFutureCall(ExportCsvCall(), 'exportCsvTask');
  pod.registerFutureCall(NightlyScoringBatch(), 'nightlyScoringBatch');

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      EmailIdpConfigFromPasswords(
        sendRegistrationVerificationCode:
            (
              session, {
              required email,
              required accountRequestId,
              required verificationCode,
              required transaction,
            }) => deliverRegistrationVerificationEmail(
              emailService: verificationEmailService,
              email: email,
              verificationCode: verificationCode,
              logFailure: (message, stackTrace) => session.log(
                message,
                level: LogLevel.error,
                stackTrace: stackTrace,
              ),
            ),
        sendPasswordResetVerificationCode:
            (
              session, {
              required email,
              required passwordResetRequestId,
              required verificationCode,
              required transaction,
            }) => deliverPasswordResetVerificationEmail(
              emailService: verificationEmailService,
              email: email,
              verificationCode: verificationCode,
              logFailure: (message, stackTrace) => session.log(
                message,
                level: LogLevel.error,
                stackTrace: stackTrace,
              ),
            ),
      ),
    ],
  );

  // Setup a default page at the web root.
  // These are used by the default page.
  pod.webServer.addRoute(RootRoute(), '/');
  pod.webServer.addRoute(RootRoute(), '/index.html');

  // Serve all files in the web/static relative directory under /.
  // These are used by the default web page.
  final root = Directory(Uri(path: 'web/static').toFilePath());
  pod.webServer.addRoute(StaticRoute.directory(root));

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/app/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under the /app path.
    pod.webServer.addRoute(
      FlutterRoute(
        Directory(
          Uri(path: 'web/app').toFilePath(),
        ),
      ),
      '/app',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    pod.webServer.addRoute(
      StaticRoute.file(
        File(
          Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
        ),
      ),
      '/app/**',
    );
  }

  // Start the server.
  await pod.start();
}
