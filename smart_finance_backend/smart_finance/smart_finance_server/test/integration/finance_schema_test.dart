import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given the finance database migration', (
    sessionBuilder,
    endpoints,
  ) {
    test('creates all four finance tables', () async {
      final result = await sessionBuilder.build().db.unsafeQuery(
        '''
SELECT COUNT(*)::bigint
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (@settings, @transactions, @recurring, @importState)
''',
        parameters: QueryParameters.named({
          'settings': 'finance_settings',
          'transactions': 'finance_transaction',
          'recurring': 'recurring_payment',
          'importState': 'finance_import_state',
        }),
      );

      expect(result.first.first, 4);
    });

    test('rejects a finance row for an unknown user', () async {
      await expectLater(
        _insertTransaction(
          sessionBuilder.build(),
          userId: '550e8400-e29b-41d4-a716-446655440099',
          clientId: 'unknown-user',
          amount: 100000,
        ),
        throwsA(anything),
      );
    });

    test('rejects a negative VND amount', () async {
      final session = sessionBuilder.build();
      final user = await AuthUsers().create(session);

      await expectLater(
        _insertTransaction(
          session,
          userId: user.id.uuid,
          clientId: 'negative',
          amount: -1,
        ),
        throwsA(anything),
      );
    });

    test('rejects a fractional VND amount', () async {
      final session = sessionBuilder.build();
      final user = await AuthUsers().create(session);

      await expectLater(
        _insertTransaction(
          session,
          userId: user.id.uuid,
          clientId: 'fractional',
          amount: 100000.5,
        ),
        throwsA(anything),
      );
    });

    test('rejects duplicate client IDs for the same user', () async {
      final session = sessionBuilder.build();
      final user = await AuthUsers().create(session);

      await _insertTransaction(
        session,
        userId: user.id.uuid,
        clientId: 'same-client-id',
        amount: 100000,
      );

      await expectLater(
        _insertTransaction(
          session,
          userId: user.id.uuid,
          clientId: 'same-client-id',
          amount: 200000,
        ),
        throwsA(anything),
      );
    });

    test('deleting an auth user cascades to finance data', () async {
      final session = sessionBuilder.build();
      final user = await AuthUsers().create(session);
      await session.db.unsafeExecute(
        '''
INSERT INTO finance_settings (user_id, monthly_budget)
VALUES (@userId, CAST(@monthlyBudget AS numeric)::money)
''',
        parameters: QueryParameters.named({
          'userId': user.id.uuid,
          'monthlyBudget': 10000000,
        }),
      );

      await session.db.unsafeExecute(
        'DELETE FROM serverpod_auth_core_user WHERE id = @userId',
        parameters: QueryParameters.named({'userId': user.id.uuid}),
      );
      final result = await session.db.unsafeQuery(
        'SELECT COUNT(*)::bigint FROM finance_settings WHERE user_id = @userId',
        parameters: QueryParameters.named({'userId': user.id.uuid}),
      );

      expect(result.first.first, 0);
    });

    test('rolls back all finance writes when a transaction fails', () async {
      final session = sessionBuilder.build();
      final user = await AuthUsers().create(session);

      await expectLater(
        session.db.transaction((transaction) async {
          await _insertTransaction(
            session,
            transaction: transaction,
            userId: user.id.uuid,
            clientId: 'rolled-back',
            amount: 100000,
          );
          throw StateError('force rollback');
        }),
        throwsStateError,
      );

      final result = await session.db.unsafeQuery(
        '''
SELECT COUNT(*)::bigint
FROM finance_transaction
WHERE user_id = @userId AND client_id = @clientId
''',
        parameters: QueryParameters.named({
          'userId': user.id.uuid,
          'clientId': 'rolled-back',
        }),
      );
      expect(result.first.first, 0);
    });
  });
}

Future<void> _insertTransaction(
  Session session, {
  required String userId,
  required String clientId,
  required num amount,
  Transaction? transaction,
}) async {
  await session.db.unsafeExecute(
    '''
INSERT INTO finance_transaction (
  user_id,
  client_id,
  amount,
  type,
  category,
  occurred_at
)
VALUES (
  @userId,
  @clientId,
  CAST(@amount AS numeric)::money,
  @type,
  @category,
  @occurredAt
)
''',
    parameters: QueryParameters.named({
      'userId': userId,
      'clientId': clientId,
      'amount': amount,
      'type': 'EXPENSE',
      'category': 'Khác',
      'occurredAt': DateTime.utc(2026, 7, 24),
    }),
    transaction: transaction,
  );
}
