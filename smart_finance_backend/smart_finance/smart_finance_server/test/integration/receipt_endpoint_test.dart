import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:smart_finance_server/src/finance/receipt_policy.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Receipt endpoint', (sessionBuilder, endpoints) {
    test('rejects unauthenticated and cross-user ticket requests', () async {
      final setupSession = sessionBuilder.build();
      final owner = await AuthUsers().create(setupSession);
      final stranger = await AuthUsers().create(setupSession);
      await _seedTransaction(setupSession, owner.id.uuid, 'receipt-owner');

      await expectLater(
        endpoints.receipt.createUploadTicket(
          sessionBuilder,
          'receipt-owner',
          'image/png',
          8,
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        endpoints.receipt.createUploadTicket(
          _authenticatedSession(sessionBuilder, stranger.id.uuid),
          'receipt-owner',
          'image/png',
          8,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects unsupported MIME and files over 5 MB', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      await _seedTransaction(setupSession, user.id.uuid, 'receipt-policy');
      final authenticated = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );

      await expectLater(
        endpoints.receipt.createUploadTicket(
          authenticated,
          'receipt-policy',
          'application/pdf',
          100,
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        endpoints.receipt.createUploadTicket(
          authenticated,
          'receipt-policy',
          'image/jpeg',
          maxReceiptBytes + 1,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test(
      'does not attach an unfinished upload and ticket retry is stable',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        await _seedTransaction(setupSession, user.id.uuid, 'receipt-retry');
        final authenticated = _authenticatedSession(
          sessionBuilder,
          user.id.uuid,
        );

        final first = await endpoints.receipt.createUploadTicket(
          authenticated,
          'receipt-retry',
          'image/png',
          8,
        );
        final retry = await endpoints.receipt.createUploadTicket(
          authenticated,
          'receipt-retry',
          'image/png',
          8,
        );
        final verified = await endpoints.receipt.verifyUpload(
          authenticated,
          'receipt-retry',
          first.path,
        );

        expect(retry.path, first.path);
        expect(verified, isFalse);
        expect(await _receiptPath(setupSession, user.id.uuid), isNull);
      },
    );

    test('verifies, attaches, and downloads a private PNG', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      final stranger = await AuthUsers().create(setupSession);
      await _seedTransaction(setupSession, user.id.uuid, 'receipt-success');
      final authenticated = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );
      final bytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]).buffer.asByteData();
      final ticket = await endpoints.receipt.createUploadTicket(
        authenticated,
        'receipt-success',
        'image/png',
        bytes.lengthInBytes,
      );
      await setupSession.server.serverpod.storage['private']!.storeFile(
        session: setupSession,
        path: ticket.path,
        byteData: bytes,
        verified: false,
      );

      expect(
        await endpoints.receipt.verifyUpload(
          authenticated,
          'receipt-success',
          ticket.path,
        ),
        isTrue,
      );
      final downloaded = await endpoints.receipt.downloadReceipt(
        authenticated,
        'receipt-success',
      );
      expect(downloaded.buffer.asUint8List(), bytes.buffer.asUint8List());
      await expectLater(
        endpoints.receipt.downloadReceipt(
          _authenticatedSession(sessionBuilder, stranger.id.uuid),
          'receipt-success',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'deletes an uploaded file whose bytes do not match its MIME',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        await _seedTransaction(setupSession, user.id.uuid, 'receipt-fake');
        final authenticated = _authenticatedSession(
          sessionBuilder,
          user.id.uuid,
        );
        final fakePng = Uint8List.fromList([
          0x25,
          0x50,
          0x44,
          0x46,
        ]).buffer.asByteData();
        final ticket = await endpoints.receipt.createUploadTicket(
          authenticated,
          'receipt-fake',
          'image/png',
          fakePng.lengthInBytes,
        );
        await setupSession.server.serverpod.storage['private']!.storeFile(
          session: setupSession,
          path: ticket.path,
          byteData: fakePng,
          verified: false,
        );

        expect(
          await endpoints.receipt.verifyUpload(
            authenticated,
            'receipt-fake',
            ticket.path,
          ),
          isFalse,
        );
        expect(
          await setupSession.storage.fileExists(
            storageId: 'private',
            path: ticket.path,
          ),
          isFalse,
        );
      },
    );
  });
}

TestSessionBuilder _authenticatedSession(
  TestSessionBuilder sessionBuilder,
  String userId,
) {
  return sessionBuilder.copyWith(
    authentication: AuthenticationOverride.authenticationInfo(userId, {}),
  );
}

Future<void> _seedTransaction(
  Session session,
  String userId,
  String clientId,
) async {
  await session.db.unsafeExecute(
    '''
INSERT INTO finance_transaction (
  user_id, client_id, amount, type, category, occurred_at, updated_at
)
VALUES (
  @userId, @clientId, 100000::numeric::money,
  'EXPENSE', 'Receipt', @now, @now
)
''',
    parameters: QueryParameters.named({
      'userId': userId,
      'clientId': clientId,
      'now': DateTime.utc(2026, 7, 24),
    }),
  );
}

Future<String?> _receiptPath(Session session, String userId) async {
  final rows = await session.db.unsafeQuery(
    '''
SELECT receipt_path
FROM finance_transaction
WHERE user_id = @userId
''',
    parameters: QueryParameters.named({'userId': userId}),
  );
  return rows.single.first as String?;
}
