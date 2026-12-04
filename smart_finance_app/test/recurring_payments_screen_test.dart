import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_app/modules/finance/presentation/recurring_payments_screen.dart';

Future<void> _pumpUi(WidgetTester tester) async {
  // Keep route/ink animations deterministic without waiting on unrelated
  // repeating animations such as cursor blinking.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets(
    'thêm, sửa, toggle và xóa hóa đơn không tạo giao dịch tháng trùng',
    (tester) async {
      final now = DateTime(2026, 7, 15, 12);
      final store = FinanceStore(
        'recurring-widget-user',
        clock: () => now,
        persistWriter: (_) async {},
      )..loaded = true;
      addTearDown(store.dispose);

      await tester.pumpWidget(
        MaterialApp(home: RecurringPaymentsScreen(store: store)),
      );
      await _pumpUi(tester);

      expect(
        find.text('Chưa có hóa đơn định kỳ. Nhấn + để tạo lịch đầu tiên.'),
        findsOneWidget,
      );

      // Thêm một hóa đơn đã đến hạn trong tháng của clock kiểm thử.
      await tester.tap(find.byType(FloatingActionButton));
      await _pumpUi(tester);
      expect(find.text('Thêm hóa đơn định kỳ'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('recurringNameField')),
        'Tiền điện tháng Bảy',
      );
      await tester.enterText(
        find.byKey(const Key('recurringAmountField')),
        '200000',
      );
      expect(find.text('200.000'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('recurringCategoryField')),
        'Tiện ích',
      );
      await tester.enterText(find.byKey(const Key('recurringDayField')), '1');
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await _pumpUi(tester);

      expect(store.recurringPayments, hasLength(1));
      expect(store.transactions, hasLength(1));
      final recurringId = store.recurringPayments.single.id;
      final monthlyTransactionId = 'rec_${recurringId}_2026_7';
      expect(store.transactions.single.id, monthlyTransactionId);
      expect(store.recurringPayments.single.name, 'Tiền điện tháng Bảy');
      expect(find.text('Tiền điện tháng Bảy'), findsWidgets);
      expect(find.text('200.000 đ'), findsOneWidget);

      // Sửa giữ nguyên ID. Store có thể cập nhật lịch nhưng không được trừ lần hai.
      await tester.tap(find.text('Tiền điện tháng Bảy').first);
      await _pumpUi(tester);
      expect(find.text('Sửa hóa đơn định kỳ'), findsOneWidget);
      expect(find.text('200.000'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('recurringNameField')),
        'Tiền điện gia đình',
      );
      await tester.enterText(
        find.byKey(const Key('recurringAmountField')),
        '250000',
      );
      expect(find.text('250.000'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('recurringCategoryField')),
        'Gia đình',
      );
      await tester.enterText(find.byKey(const Key('recurringDayField')), '2');
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await _pumpUi(tester);

      expect(store.recurringPayments, hasLength(1));
      expect(store.recurringPayments.single.id, recurringId);
      expect(store.recurringPayments.single.name, 'Tiền điện gia đình');
      expect(store.recurringPayments.single.amount, 250000);
      expect(find.text('Tiền điện gia đình'), findsOneWidget);
      expect(find.text('250.000 đ'), findsOneWidget);
      expect(
        store.transactions.where((item) => item.id == monthlyTransactionId),
        hasLength(1),
      );

      // Tắt và bật lại phải rebuild tổng chi nhưng không tạo giao dịch trùng.
      await tester.tap(find.byType(Switch));
      await _pumpUi(tester);
      expect(store.recurringPayments.single.enabled, isFalse);
      expect(find.text('0 đ'), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await _pumpUi(tester);
      expect(store.recurringPayments.single.enabled, isTrue);
      expect(find.text('250.000 đ'), findsOneWidget);
      expect(
        store.transactions.where((item) => item.id == monthlyTransactionId),
        hasLength(1),
      );

      // Xóa lịch nhưng giữ giao dịch tháng đã ghi nhận.
      await tester.tap(find.byType(PopupMenuButton<String>));
      await _pumpUi(tester);
      await tester.tap(find.text('Xóa'));
      await _pumpUi(tester);
      expect(find.text('Xóa khoản định kỳ?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
      await _pumpUi(tester);

      expect(store.recurringPayments, isEmpty);
      expect(store.transactions, hasLength(1));
      expect(store.transactions.single.id, monthlyTransactionId);
      expect(
        find.text('Chưa có hóa đơn định kỳ. Nhấn + để tạo lịch đầu tiên.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('bottom sheet cuộn được trên màn hình nhỏ khi bàn phím mở', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    final store = FinanceStore(
      'recurring-small-screen-user',
      persistWriter: (_) async {},
    )..loaded = true;
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(home: RecurringPaymentsScreen(store: store)),
    );
    await _pumpUi(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await _pumpUi(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await _pumpUi(tester);

    expect(find.text('Thêm hóa đơn định kỳ'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const Key('recurringNameField')),
      'Tiền điện tháng Bảy',
    );
    await tester.enterText(
      find.byKey(const Key('recurringAmountField')),
      '1232132',
    );
    expect(find.text('1.232.132'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('recurringDayField')));
    await _pumpUi(tester);
    final dayField = tester.widget<TextFormField>(
      find.byKey(const Key('recurringDayField')),
    );
    expect(dayField.controller!.text, '${DateTime.now().day}');
    expect(find.text('Ngày trừ (1–31)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
