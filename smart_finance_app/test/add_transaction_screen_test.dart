import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_app/modules/analytics/screens/add_transaction_screen.dart';

void main() {
  FinanceStore createStore() =>
      FinanceStore(
        'add-transaction-test',
        clock: () => DateTime(2026, 7, 27, 14, 30),
        persistWriter: (_) async {},
      )
        ..loaded = true
        ..openingBalance = 100000000
        ..roundUpEnabled = false;

  testWidgets('defaults the transaction date to today', (tester) async {
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(home: AddTransactionScreen(store: store)),
    );

    expect(find.text('27/07/2026'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '50000');
    await tester.tap(find.text('Lưu giao dịch'));
    await tester.pumpAndSettle();

    final saved = store.transactions.single;
    expect(saved.occurredAt.year, 2026);
    expect(saved.occurredAt.month, 7);
    expect(saved.occurredAt.day, 27);
  });

  testWidgets('backdates a transaction to the picked day', (tester) async {
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(home: AddTransactionScreen(store: store)),
    );

    await tester.tap(find.text('27/07/2026'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn ngày giao dịch'), findsOneWidget);

    // Step back to May 2026 and pick the 15th.
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    expect(find.text('15/05/2026'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '2000000');
    await tester.tap(find.text('Lưu giao dịch'));
    await tester.pumpAndSettle();

    final saved = store.transactions.single;
    expect(saved.amount, 2000000);
    expect(saved.occurredAt.year, 2026);
    expect(saved.occurredAt.month, 5);
    expect(saved.occurredAt.day, 15);
    // The chosen day keeps the current time of day so same-day entries differ.
    expect(saved.occurredAt.hour, 14);
    expect(saved.occurredAt.minute, 30);
  });

  testWidgets('a backdated expense lands in its own month bucket', (
    tester,
  ) async {
    final store = createStore();
    addTearDown(store.dispose);

    await store.addTransaction(
      amount: 2000000,
      category: 'Ăn uống',
      note: 'Tháng 5',
      type: 'EXPENSE',
      date: DateTime(2026, 5, 15, 10),
    );
    await store.addTransaction(
      amount: 4000000,
      category: 'Mua sắm',
      note: 'Tháng 6',
      type: 'EXPENSE',
      date: DateTime(2026, 6, 20, 10),
    );

    final months = store.last6MonthsExpense();
    expect(months.map((month) => month.label).toList(), [
      '02/26',
      '03/26',
      '04/26',
      '05/26',
      '06/26',
      '07/26',
    ]);
    expect(months[3].expense, 2000000);
    expect(months[4].expense, 4000000);
    expect(months.last.expense, 0);
  });
}
