import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:smart_finance_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Finance endpoint', (sessionBuilder, endpoints) {
    test('rejects an unauthenticated snapshot request', () async {
      await expectLater(
        endpoints.finance.getSnapshot(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('returns only the authenticated user finance data', () async {
      final setupSession = sessionBuilder.build();
      final firstUser = await AuthUsers().create(setupSession);
      final secondUser = await AuthUsers().create(setupSession);
      await _seedFinanceData(
        setupSession,
        userId: firstUser.id.uuid,
        marker: 'first',
        amount: 10000000,
      );
      await _seedFinanceData(
        setupSession,
        userId: secondUser.id.uuid,
        marker: 'second',
        amount: 20000000,
      );
      final firstUserSession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          firstUser.id.uuid,
          {},
        ),
      );

      final snapshot = await endpoints.finance.getSnapshot(firstUserSession);

      expect(snapshot.settings.monthlyBudget, 10000000);
      expect(
        snapshot.transactions.map((item) => item.clientId),
        contains('transaction-first'),
      );
      expect(
        snapshot.recurringPayments.map((item) => item.clientId),
        ['recurring-first'],
      );
      expect(
        snapshot.transactions.map((item) => item.clientId),
        isNot(contains('transaction-second')),
      );
    });

    test('creates and deletes a transaction using server time', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      final authenticatedSession = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );
      final before = DateTime.now().toUtc();

      final created = await endpoints.finance.createTransaction(
        authenticatedSession,
        CreateFinanceTransactionRequest(
          clientId: 'salary-july',
          amount: 10000000,
          type: 'INCOME',
          category: 'Lương',
          note: 'Lương tháng 7',
          roundUp: 0,
        ),
      );
      final after = DateTime.now().toUtc();

      expect(created.transactions.single.clientId, 'salary-july');
      expect(created.transactions.single.amount, 10000000);
      expect(created.transactions.single.occurredAt.isBefore(before), isFalse);
      expect(created.transactions.single.occurredAt.isAfter(after), isFalse);

      final deleted = await endpoints.finance.deleteTransaction(
        authenticatedSession,
        'salary-july',
      );
      expect(deleted.transactions, isEmpty);
    });

    test('stores the requested date when a transaction is backdated', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      final authenticatedSession = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );
      final backdatedTo = DateTime.utc(2026, 5, 14, 9, 30);

      final created = await endpoints.finance.createTransaction(
        authenticatedSession,
        CreateFinanceTransactionRequest(
          clientId: 'food-may',
          amount: 2000000,
          type: 'EXPENSE',
          category: 'Ăn uống',
          note: 'Chi tháng 5',
          roundUp: 0,
          occurredAt: backdatedTo,
        ),
      );

      final stored = created.transactions.single;
      expect(stored.occurredAt.toUtc(), backdatedTo);
      // The write timestamp stays at server time so sync ordering is unaffected.
      expect(stored.updatedAt.isAfter(backdatedTo), isTrue);
    });

    test('rejects a transaction dated in the future', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      final authenticatedSession = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );

      await expectLater(
        endpoints.finance.createTransaction(
          authenticatedSession,
          CreateFinanceTransactionRequest(
            clientId: 'future-spend',
            amount: 1000,
            type: 'EXPENSE',
            category: 'Ăn uống',
            note: 'Tương lai',
            roundUp: 0,
            occurredAt: DateTime.now().toUtc().add(const Duration(days: 2)),
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('updates settings without accepting a user id', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      final authenticatedSession = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );

      final snapshot = await endpoints.finance.updateSettings(
        authenticatedSession,
        UpdateFinanceSettingsRequest(
          monthlyBudget: 8000000,
          openingBalance: 10000000,
          savingsBalance: 500000,
          roundUpEnabled: true,
          roundUpUnit: 10000,
          budgetAlertEnabled: true,
          budgetAlertThreshold: .8,
          timezone: 'Asia/Ho_Chi_Minh',
        ),
      );

      expect(snapshot.settings.monthlyBudget, 8000000);
      expect(snapshot.settings.openingBalance, 10000000);
      expect(snapshot.settings.savingsBalance, 500000);
    });

    test(
      'creates, updates, toggles, and deletes a recurring payment',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        final authenticatedSession = _authenticatedSession(
          sessionBuilder,
          user.id.uuid,
        );

        final created = await endpoints.finance.createRecurring(
          authenticatedSession,
          RecurringPaymentRequest(
            clientId: 'rent',
            name: 'Tiền thuê nhà',
            amount: 3000000,
            category: 'Hóa đơn',
            day: 31,
            enabled: true,
          ),
        );
        expect(created.recurringPayments.single.day, 31);

        final updated = await endpoints.finance.updateRecurring(
          authenticatedSession,
          RecurringPaymentRequest(
            clientId: 'rent',
            name: 'Tiền thuê nhà mới',
            amount: 3200000,
            category: 'Hóa đơn',
            day: 30,
            enabled: true,
          ),
        );
        expect(updated.recurringPayments.single.amount, 3200000);

        final toggled = await endpoints.finance.toggleRecurring(
          authenticatedSession,
          'rent',
          false,
        );
        expect(toggled.recurringPayments.single.enabled, isFalse);

        final deleted = await endpoints.finance.deleteRecurring(
          authenticatedSession,
          'rent',
        );
        expect(deleted.recurringPayments, isEmpty);
      },
    );

    test('materializes a due recurring payment once per month', () async {
      final setupSession = sessionBuilder.build();
      final user = await AuthUsers().create(setupSession);
      final authenticatedSession = _authenticatedSession(
        sessionBuilder,
        user.id.uuid,
      );
      await endpoints.finance.createRecurring(
        authenticatedSession,
        RecurringPaymentRequest(
          clientId: 'monthly',
          name: 'Tiền điện',
          amount: 100000,
          category: 'Hóa đơn',
          day: 1,
          enabled: true,
        ),
      );

      final first = await endpoints.finance.getSnapshot(authenticatedSession);
      final second = await endpoints.finance.getSnapshot(authenticatedSession);
      expect(first.transactions, hasLength(1));
      expect(second.transactions, hasLength(1));
      final recurringTransaction = second.transactions.single;
      expect(recurringTransaction.clientId, startsWith('rec_monthly_'));
      expect(recurringTransaction.clientId, first.transactions.single.clientId);
      expect(recurringTransaction.amount, 100000);
    });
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

Future<void> _seedFinanceData(
  Session session, {
  required String userId,
  required String marker,
  required int amount,
}) async {
  await session.db.unsafeExecute(
    '''
INSERT INTO finance_settings (user_id, monthly_budget, updated_at)
VALUES (
  @userId,
  CAST(@amount AS numeric)::money,
  @updatedAt
)
''',
    parameters: QueryParameters.named({
      'userId': userId,
      'amount': amount,
      'updatedAt': DateTime.utc(2026, 7, 24),
    }),
  );
  await session.db.unsafeExecute(
    '''
INSERT INTO finance_transaction (
  user_id,
  client_id,
  amount,
  type,
  category,
  occurred_at,
  updated_at
)
VALUES (
  @userId,
  @clientId,
  CAST(@amount AS numeric)::money,
  @type,
  @category,
  @occurredAt,
  @updatedAt
)
''',
    parameters: QueryParameters.named({
      'userId': userId,
      'clientId': 'transaction-$marker',
      'amount': amount,
      'type': 'INCOME',
      'category': 'Lương',
      'occurredAt': DateTime.utc(2026, 7, 24),
      'updatedAt': DateTime.utc(2026, 7, 24),
    }),
  );
  await session.db.unsafeExecute(
    '''
INSERT INTO recurring_payment (
  user_id,
  client_id,
  name,
  amount,
  category,
  schedule_day,
  updated_at
)
VALUES (
  @userId,
  @clientId,
  @name,
  CAST(@amount AS numeric)::money,
  @category,
  @scheduleDay,
  @updatedAt
)
''',
    parameters: QueryParameters.named({
      'userId': userId,
      'clientId': 'recurring-$marker',
      'name': 'Recurring $marker',
      'amount': amount,
      'category': 'Hóa đơn',
      'scheduleDay': 24,
      'updatedAt': DateTime.utc(2026, 7, 24),
    }),
  );
}
