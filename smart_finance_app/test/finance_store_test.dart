import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';

void main() {
  group('FinanceStore budget alerts', () {
    late Directory directory;
    late File storeFile;
    late DateTime now;

    FinanceStore createStore() => FinanceStore(
      'test-user',
      fileProvider: () async => storeFile,
      clock: () => now,
    );

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('finance_store_test_');
      storeFile = File(
        '${directory.path}${Platform.pathSeparator}finance.json',
      );
      now = DateTime(2026, 7, 15, 12);
    });

    tearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    test(
      'loads legacy data with alert defaults and persists consumption',
      () async {
        final transaction = FinanceTransaction(
          id: 'legacy-expense',
          amount: 800,
          category: 'Food',
          note: 'Lunch',
          type: 'EXPENSE',
          occurredAt: now,
          updatedAt: now,
        );
        await storeFile.writeAsString(
          jsonEncode({
            'monthlyBudget': 1000,
            'openingBalance': 2000,
            'transactions': [transaction.toJson()],
            'recurringPayments': <Object?>[],
          }),
        );

        final store = createStore();
        await store.load();

        expect(store.budgetAlertEnabled, isTrue);
        expect(store.budgetAlertThreshold, .8);
        expect(store.lastBudgetAlertMonth, isNull);
        expect(store.hasPendingBudgetAlert, isTrue);

        final alert = await store.takePendingBudgetAlert();
        expect(alert?.monthKey, '2026-07');
        expect(alert?.expense, 800);
        expect(alert?.budget, 1000);
        expect(alert?.percentage, 80);
        expect(store.hasPendingBudgetAlert, isFalse);
        expect(store.lastBudgetAlertMonth, '2026-07');

        final reloaded = createStore();
        await reloaded.load();
        expect(reloaded.lastBudgetAlertMonth, '2026-07');
        expect(reloaded.hasPendingBudgetAlert, isFalse);
      },
    );

    test('clamps settings and produces at most one alert per month', () async {
      final store = createStore();
      await store.load();
      await store.setSettings(budget: 1000, balance: 5000, roundUp: false);
      await store.setBudgetAlert(threshold: .1);
      expect(store.budgetAlertThreshold, .7);

      await store.addTransaction(
        amount: 700,
        category: 'Food',
        note: 'July expense',
        type: 'EXPENSE',
      );
      expect(store.hasPendingBudgetAlert, isTrue);

      await store.setBudgetAlert(enabled: false, threshold: 2);
      expect(store.budgetAlertThreshold, 1);
      expect(store.hasPendingBudgetAlert, isFalse);

      await store.setBudgetAlert(enabled: true, threshold: .7);
      expect(store.hasPendingBudgetAlert, isTrue);
      expect(await store.takePendingBudgetAlert(), isNotNull);

      await store.addTransaction(
        amount: 100,
        category: 'Travel',
        note: 'Still July',
        type: 'EXPENSE',
      );
      expect(store.hasPendingBudgetAlert, isFalse);
      expect(await store.takePendingBudgetAlert(), isNull);

      now = DateTime(2026, 8, 15, 12);
      await store.addTransaction(
        amount: 700,
        category: 'Food',
        note: 'August expense',
        type: 'EXPENSE',
      );
      expect(store.hasPendingBudgetAlert, isTrue);
      expect((await store.takePendingBudgetAlert())?.monthKey, '2026-08');
    });

    test(
      'deleting expense clears an alert that has not been consumed',
      () async {
        final store = createStore();
        await store.load();
        await store.setSettings(budget: 1000, balance: 5000, roundUp: false);
        await store.addTransaction(
          amount: 800,
          category: 'Food',
          note: 'Expense',
          type: 'EXPENSE',
        );
        expect(store.hasPendingBudgetAlert, isTrue);

        await store.deleteTransaction(store.transactions.single.id);
        expect(store.hasPendingBudgetAlert, isFalse);
        expect(await store.takePendingBudgetAlert(), isNull);
      },
    );
  });

  group('FinanceStore recurring payments', () {
    late Directory directory;
    late File storeFile;
    final now = DateTime(2026, 7, 15, 12);

    FinanceStore createStore() => FinanceStore(
      'test-user',
      fileProvider: () async => storeFile,
      clock: () => now,
    );

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('recurring_test_');
      storeFile = File(
        '${directory.path}${Platform.pathSeparator}finance.json',
      );
    });

    tearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    test(
      'updates and toggles without duplicating the monthly transaction',
      () async {
        final store = createStore();
        await store.load();
        await store.addRecurring('Internet', 200, 'Bills', 20);
        expect(store.transactions, isEmpty);

        final original = store.recurringPayments.single;
        final edited = original.copyWith(
          name: 'Home Internet',
          amount: 250,
          day: 10,
        );
        expect(edited.id, original.id);
        expect(edited.enabled, isTrue);

        await store.updateRecurring(edited);
        expect(store.recurringPayments.single.name, 'Home Internet');
        expect(store.transactions, hasLength(1));
        expect(store.transactions.single.id, 'rec_${original.id}_2026_7');
        expect(store.transactions.single.amount, 250);

        await store.updateRecurring(edited.copyWith(amount: 300));
        expect(store.transactions, hasLength(1));

        await store.toggleRecurring(original.id, enabled: false);
        expect(store.recurringPayments.single.enabled, isFalse);

        final reloaded = createStore();
        await reloaded.load();
        expect(reloaded.recurringPayments.single.enabled, isFalse);
        expect(reloaded.transactions, hasLength(1));

        await reloaded.toggleRecurring(original.id);
        expect(reloaded.recurringPayments.single.enabled, isTrue);
        expect(reloaded.transactions, hasLength(1));
      },
    );
  });

  group('FinanceStore custom analytics range', () {
    late FinanceStore store;

    setUp(() {
      store = FinanceStore(
        'test-user',
        clock: () => DateTime(2026, 1, 3, 12),
        persistWriter: (_) async {},
      );
      store.openingBalance = 100000000;
      store.roundUpEnabled = false;
    });

    Future<void> addIncome(double amount, DateTime date) =>
        store.addTransaction(
          amount: amount,
          category: 'Salary',
          note: 'Income',
          type: 'INCOME',
          date: date,
        );

    Future<void> addExpense(double amount, DateTime date) =>
        store.addTransaction(
          amount: amount,
          category: 'Food',
          note: 'Expense',
          type: 'EXPENSE',
          date: date,
        );

    test('includes both selected boundary days across years', () async {
      await addIncome(1, DateTime(2025, 12, 30, 23, 59));
      await addIncome(2, DateTime(2025, 12, 31));
      await addIncome(3, DateTime(2026, 1, 2, 23, 59, 59));
      await addIncome(4, DateTime(2026, 1, 3));

      store.setCustomAnalyticsRange(
        DateTime(2025, 12, 31),
        DateTime(2026, 1, 2),
      );

      expect(store.analyticsTransactions.map((item) => item.amount).toSet(), {
        2,
        3,
      });
      expect(store.analyticsIncome, 5);
    });

    test('selecting a preset clears the custom range', () {
      store.setCustomAnalyticsRange(
        DateTime(2025, 12, 31),
        DateTime(2026, 1, 2),
      );

      store.setAnalyticsFilter(TimeFilter.month);

      expect(store.customAnalyticsStart, isNull);
      expect(store.customAnalyticsEnd, isNull);
      expect(store.analyticsFilter, TimeFilter.month);
    });

    test('rejects a reversed custom range', () {
      expect(
        () => store.setCustomAnalyticsRange(
          DateTime(2026, 1, 2),
          DateTime(2025, 12, 31),
        ),
        throwsArgumentError,
      );
    });

    test('aggregates a short custom range by day and fills gaps', () async {
      await addExpense(100, DateTime(2025, 12, 31, 10));
      await addExpense(200, DateTime(2026, 1, 2, 20));
      store.setCustomAnalyticsRange(
        DateTime(2025, 12, 31),
        DateTime(2026, 1, 2),
      );

      expect(store.analyticsSpendingTrend, {
        '31/12': 100,
        '1/1': 0,
        '2/1': 200,
      });
    });

    test('aggregates a long custom range by month and fills gaps', () async {
      await addExpense(100, DateTime(2026, 1, 5));
      await addExpense(300, DateTime(2026, 3, 20));
      store.setCustomAnalyticsRange(DateTime(2026, 1), DateTime(2026, 3, 31));

      expect(store.analyticsSpendingTrend, {
        '01/2026': 100,
        '02/2026': 0,
        '03/2026': 300,
      });
    });

    test('returns no trend points when all-time data is empty', () {
      store.setAnalyticsFilter(TimeFilter.all);

      expect(store.analyticsSpendingTrend, isEmpty);
    });
  });

  group('FinanceStore.last6MonthsExpense', () {
    late FinanceStore store;

    setUp(() {
      store = FinanceStore(
        'month-comparison-test',
        clock: () => DateTime(2026, 7, 24, 12),
        persistWriter: (_) async {},
      );
      store.openingBalance = 100000000;
      store.roundUpEnabled = false;
    });

    tearDown(() => store.dispose());

    Future<void> addExpense(double amount, DateTime date) =>
        store.addTransaction(
          amount: amount,
          category: 'Food',
          note: 'Expense',
          type: 'EXPENSE',
          date: date,
        );

    test('returns six months ending with the current one', () {
      final months = store.last6MonthsExpense();

      expect(months, hasLength(6));
      expect(
        months.map((month) => month.label).toList(),
        ['02/26', '03/26', '04/26', '05/26', '06/26', '07/26'],
      );
      expect(months.every((month) => month.expense == 0), isTrue);
    });

    test('sums expenses into their own month and fills empty months', () async {
      await addExpense(100, DateTime(2026, 5, 2));
      await addExpense(250, DateTime(2026, 5, 28));
      await addExpense(400, DateTime(2026, 7, 1));

      final months = store.last6MonthsExpense();

      expect(months.map((month) => month.expense).toList(), [
        0,
        0,
        0,
        350,
        0,
        400,
      ]);
    });

    test('ignores income and months outside the window', () async {
      await addExpense(900, DateTime(2026, 1, 15));
      await store.addTransaction(
        amount: 500,
        category: 'Salary',
        note: 'Income',
        type: 'INCOME',
        date: DateTime(2026, 7, 10),
      );

      final months = store.last6MonthsExpense();

      expect(months.every((month) => month.expense == 0), isTrue);
    });

    test('spans a year boundary backwards', () {
      final december = FinanceStore(
        'month-comparison-boundary',
        clock: () => DateTime(2026, 2, 10, 12),
        persistWriter: (_) async {},
      );
      addTearDown(december.dispose);

      expect(december.last6MonthsExpense().map((m) => m.label).toList(), [
        '09/25',
        '10/25',
        '11/25',
        '12/25',
        '01/26',
        '02/26',
      ]);
    });
  });
}
