import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_app/core/profile/account_profile_controller.dart';
import 'package:smart_finance_app/main.dart';
import 'package:smart_finance_app/modules/analytics/presentation/analytics_screen.dart';

void main() {
  testWidgets('offline shows the last-sync banner and disables write actions', (
    tester,
  ) async {
    final store = FinanceStore('offline-widget')
      ..loaded = true
      ..isOffline = true;
    final profileController = AccountProfileController(
      loadIdentity: () async => const AccountIdentity(authUserId: 'offline'),
      saveFullName: (_) async => const AccountIdentity(authUserId: 'offline'),
    );
    await profileController.load();
    addTearDown(store.dispose);
    addTearDown(profileController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: FinanceShell(store: store, profileController: profileController),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đang xem dữ liệu đã đồng bộ lần cuối'), findsOneWidget);
    expect(
      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    final settingsTooltip = find.byTooltip('Thiết lập số dư và ngân sách');
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: settingsTooltip,
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('FinanceShell có đủ bốn tab và hiển thị hồ sơ người dùng thật', (
    tester,
  ) async {
    final now = DateTime.now();
    final store = FinanceStore('widget-test')
      ..loaded = true
      ..openingBalance = 1000000
      ..transactions.add(
        FinanceTransaction(
          id: 'transaction-1',
          amount: 100000,
          category: 'Ăn uống',
          note: 'Bữa trưa',
          type: 'EXPENSE',
          occurredAt: now,
          updatedAt: now,
        ),
      );

    var profileLoadCount = 0;
    final profileController = AccountProfileController(
      loadIdentity: () async {
        profileLoadCount++;
        return const AccountIdentity(
          authUserId: '42',
          fullName: 'Nguyễn Văn A',
          email: 'a.nguyen@example.com',
        );
      },
      saveFullName: (name) async => AccountIdentity(
        authUserId: '42',
        fullName: name,
        email: 'a.nguyen@example.com',
      ),
    );
    await profileController.load();
    addTearDown(store.dispose);
    addTearDown(profileController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: FinanceShell(store: store, profileController: profileController),
      ),
    );
    await tester.pumpAndSettle();

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(
      navigationBar.destinations.whereType<NavigationDestination>().map(
        (destination) => destination.label,
      ),
      ['Dashboard', 'Analytics', 'Budget', 'Profile'],
    );
    expect(profileLoadCount, 1);

    // Dashboard nhận cùng hồ sơ và là tab duy nhất có nút thêm giao dịch.
    expect(find.text('Chào A,'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('${store.financialScore}'), findsNothing);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Phân tích & Báo cáo'), findsOneWidget);
    final analyticsScroll = find.descendant(
      of: find.byType(AnalyticsScreen),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Điểm tham khảo 0–1000'),
      180,
      scrollable: analyticsScroll,
    );
    expect(find.text('Điểm tham khảo 0–1000'), findsOneWidget);
    expect(
      find.textContaining('không phải điểm của ngân hàng'),
      findsOneWidget,
    );
    expect(find.text('${store.financialScore}'), findsOneWidget);

    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('Ví & Hũ vàng'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Finance'), findsOneWidget);
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
    expect(find.text('a.nguyen@example.com'), findsOneWidget);
    expect(find.text('Đã xác thực'), findsOneWidget);
    expect(find.text('Cài đặt Cốt lõi'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.scrollUntilVisible(find.text('Quản lý Dữ liệu'), 180);
    expect(find.text('Quản lý Dữ liệu'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Quản lý Ví & Hũ vàng'), -180);
    await tester.tap(find.text('Quản lý Ví & Hũ vàng'));
    await tester.pumpAndSettle();
    expect(find.text('Ví & Hũ vàng'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Hóa đơn định kỳ'));
    await tester.tap(find.text('Hóa đơn định kỳ'));
    await tester.pumpAndSettle();
    expect(
      find.text('Chưa có hóa đơn định kỳ. Nhấn + để tạo lịch đầu tiên.'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Cấu hình Cảnh báo Ngân sách'));
    await tester.tap(find.text('Cấu hình Cảnh báo Ngân sách'));
    await tester.pumpAndSettle();
    expect(find.text('Bật cảnh báo ngân sách'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
  });
}
