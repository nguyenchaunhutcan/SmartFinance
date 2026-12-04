import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_app/core/formatters/vnd_currency.dart';
import 'package:smart_finance_app/modules/analytics/screens/add_transaction_screen.dart';
import 'package:smart_finance_app/modules/finance/presentation/budget_screen.dart';

void main() {
  group('VND currency formatting', () {
    test('formats and parses whole VND values', () {
      expect(formatVndInput(5000), '5.000');
      expect(formatVndInput(50000), '50.000');
      expect(formatVndInput(100000), '100.000');
      expect(formatMoney(100000), '100.000 đ');
      expect(formatMoney(-5000), '-5.000 đ');
      expect(parseVndInput('100.000 đ'), 100000);
      expect(parseVndInput(''), isNull);
      expect(parseVndInput('abc'), isNull);
    });

    test(
      'formats pasted input and preserves a cursor edited in the middle',
      () {
        const formatter = VndCurrencyInputFormatter();

        final pasted = formatter.formatEditUpdate(
          TextEditingValue.empty,
          const TextEditingValue(
            text: '100000',
            selection: TextSelection.collapsed(offset: 6),
          ),
        );
        expect(pasted.text, '100.000');
        expect(pasted.selection.extentOffset, 7);

        final inserted = formatter.formatEditUpdate(
          const TextEditingValue(
            text: '12.345',
            selection: TextSelection.collapsed(offset: 2),
          ),
          const TextEditingValue(
            text: '129.345',
            selection: TextSelection.collapsed(offset: 3),
          ),
        );
        expect(inserted.text, '129.345');
        expect(inserted.selection.extentOffset, 3);

        final deleted = formatter.formatEditUpdate(
          const TextEditingValue(
            text: '123.456',
            selection: TextSelection.collapsed(offset: 3),
          ),
          const TextEditingValue(
            text: '12.456',
            selection: TextSelection.collapsed(offset: 2),
          ),
        );
        expect(deleted.text, '12.456');
        expect(deleted.selection.extentOffset, 2);
      },
    );

    test('keeps only a non-negative integer and normalizes leading zeros', () {
      const formatter = VndCurrencyInputFormatter();
      final value = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '-0005000',
          selection: TextSelection.collapsed(offset: 8),
        ),
      );

      expect(value.text, '5.000');
      expect(parseVndInput(value.text), 5000);
    });
  });

  testWidgets(
    'manual transaction formats the amount and stores its raw value',
    (tester) async {
      final store =
          FinanceStore('vnd-transaction-test', persistWriter: (_) async {})
            ..loaded = true
            ..openingBalance = 1000000
            ..roundUpEnabled = false;
      addTearDown(store.dispose);

      await tester.pumpWidget(
        MaterialApp(home: AddTransactionScreen(store: store)),
      );

      final amountField = find.byType(TextField).first;
      await tester.enterText(amountField, '50000');
      expect(tester.widget<TextField>(amountField).controller?.text, '50.000');

      final noteField = find.byType(TextField).at(1);
      final noteWidget = tester.widget<TextField>(noteField);
      expect(noteWidget.hintLocales, const [Locale('vi', 'VN')]);

      await tester.enterText(noteField, 'Tiền ăn sáng');
      expect(noteWidget.controller?.text, 'Tiền ăn sáng');

      await tester.tap(find.text('Lưu giao dịch'));
      await tester.pumpAndSettle();
      expect(store.transactions.single.amount, 50000);
      expect(store.transactions.single.note, 'Tiền ăn sáng');
    },
  );

  testWidgets('wallet settings and round-up options use grouped VND values', (
    tester,
  ) async {
    final store = FinanceStore('vnd-budget-test', persistWriter: (_) async {})
      ..loaded = true
      ..openingBalance = 1000000
      ..monthlyBudget = 500000;
    addTearDown(store.dispose);

    await tester.pumpWidget(MaterialApp(home: BudgetScreen(store: store)));
    expect(find.text('Làm tròn 10.000 đ'), findsOneWidget);
    expect(find.text('Làm tròn 50.000 đ'), findsOneWidget);
    expect(find.text('Làm tròn 100.000 đ'), findsOneWidget);

    await tester.tap(find.byTooltip('Thiết lập số dư và ngân sách'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    String fieldText(Finder finder) => tester
        .widget<EditableText>(
          find.descendant(of: finder, matching: find.byType(EditableText)),
        )
        .controller
        .text;

    expect(fieldText(fields.at(0)), '1.000.000');
    expect(fieldText(fields.at(1)), '500.000');

    await tester.enterText(fields.at(0), '2500000');
    await tester.enterText(fields.at(1), '750000');
    expect(fieldText(fields.at(0)), '2.500.000');
    expect(fieldText(fields.at(1)), '750.000');

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(store.openingBalance, 2500000);
    expect(store.monthlyBudget, 750000);
  });
}
