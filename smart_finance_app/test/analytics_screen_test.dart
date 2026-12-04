import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_app/modules/analytics/presentation/analytics_screen.dart';

void main() {
  FinanceStore createStore() => FinanceStore(
    'analytics-screen-test',
    clock: () => DateTime(2026, 7, 24, 12),
    persistWriter: (_) async {},
  )..loaded = true;

  testWidgets('custom chip opens a range picker and cancel changes nothing', (
    tester,
  ) async {
    final store = createStore();
    addTearDown(store.dispose);
    await tester.pumpWidget(MaterialApp(home: AnalyticsScreen(store: store)));

    await tester.ensureVisible(find.text('Tùy chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tùy chọn'));
    await tester.pumpAndSettle();

    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    expect(find.text('Chọn khoảng ngày'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(store.analyticsFilter, TimeFilter.month);
  });

  testWidgets('empty custom range shows its badge and recovery action', (
    tester,
  ) async {
    final store = createStore();
    addTearDown(store.dispose);
    store.setCustomAnalyticsRange(DateTime(2025, 1, 1), DateTime(2025, 12, 31));

    await tester.pumpWidget(MaterialApp(home: AnalyticsScreen(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('01/01/2025 → 31/12/2025'), findsOneWidget);
    expect(
      find.text('Không có giao dịch từ 01/01/2025 đến 31/12/2025.'),
      findsOneWidget,
    );
    expect(find.text('Chọn khoảng khác'), findsOneWidget);
    expect(find.text('Biến động chi tiêu'), findsNothing);
  });

  group('month comparison card', () {
    Future<void> addExpense(
      FinanceStore store,
      double amount,
      DateTime date,
    ) => store.addTransaction(
      amount: amount,
      category: 'Food',
      note: 'Expense',
      type: 'EXPENSE',
      date: date,
    );

    testWidgets('defaults to comparing against the previous month', (
      tester,
    ) async {
      final store = createStore();
      addTearDown(store.dispose);
      store.openingBalance = 100000000;
      store.roundUpEnabled = false;
      await addExpense(store, 200000, DateTime(2026, 6, 10));
      await addExpense(store, 300000, DateTime(2026, 7, 10));

      await tester.pumpWidget(MaterialApp(home: AnalyticsScreen(store: store)));
      await tester.pumpAndSettle();

      expect(find.text('So sánh chi tiêu'), findsOneWidget);
      expect(find.text('Tháng này (07/26)'), findsOneWidget);
      expect(find.text('06/26'), findsWidgets);
      expect(find.text('Tăng 50.0% so với 06/26'), findsOneWidget);
    });

    testWidgets('picking another month recomputes the change', (tester) async {
      final store = createStore();
      addTearDown(store.dispose);
      store.openingBalance = 100000000;
      store.roundUpEnabled = false;
      await addExpense(store, 400000, DateTime(2026, 5, 10));
      await addExpense(store, 200000, DateTime(2026, 6, 10));
      await addExpense(store, 300000, DateTime(2026, 7, 10));

      await tester.pumpWidget(MaterialApp(home: AnalyticsScreen(store: store)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('So sánh với'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn tháng để so sánh'), findsOneWidget);
      await tester.tap(find.text('05/26').last);
      await tester.pumpAndSettle();

      expect(find.text('Giảm 25.0% so với 05/26'), findsOneWidget);
    });

    testWidgets('explains that a baseline month without spending has no %', (
      tester,
    ) async {
      final store = createStore();
      addTearDown(store.dispose);
      store.openingBalance = 100000000;
      store.roundUpEnabled = false;
      await addExpense(store, 300000, DateTime(2026, 7, 10));

      await tester.pumpWidget(MaterialApp(home: AnalyticsScreen(store: store)));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Tháng 06/26 chưa có chi tiêu nên không tính được mức thay đổi.',
        ),
        findsOneWidget,
      );
    });
  });
}
