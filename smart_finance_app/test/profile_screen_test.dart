import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_app/core/profile/account_profile_controller.dart';
import 'package:smart_finance_app/modules/analytics/screens/profile_screen.dart';

void main() {
  FinanceStore createStore() => FinanceStore(
    'profile-screen-test',
    clock: () => DateTime(2026, 7, 26, 12),
    persistWriter: (_) async {},
  )..loaded = true;

  Future<void> pumpProfile(
    WidgetTester tester, {
    required AccountProfileController controller,
  }) async {
    final store = createStore();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          store: store,
          profileController: controller,
          onOpenBudget: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('edit name opens the dialog even when the profile failed to load', (
    tester,
  ) async {
    final controller = AccountProfileController(
      loadIdentity: () async => throw Exception('offline'),
      saveFullName: (name) async =>
          AccountIdentity(authUserId: 'user-1', fullName: name),
    );
    addTearDown(controller.dispose);
    await controller.load();

    await pumpProfile(tester, controller: controller);
    expect(controller.identity, isNull);

    await tester.tap(find.byTooltip('Sửa họ tên'));
    await tester.pumpAndSettle();

    expect(find.text('Chỉnh sửa họ tên'), findsOneWidget);
  });

  testWidgets('saving a new name updates the displayed name', (tester) async {
    final controller = AccountProfileController(
      loadIdentity: () async =>
          const AccountIdentity(authUserId: 'user-1', email: 'an@example.com'),
      saveFullName: (name) async => AccountIdentity(
        authUserId: 'user-1',
        fullName: name,
        email: 'an@example.com',
      ),
    );
    addTearDown(controller.dispose);
    await controller.load();

    await pumpProfile(tester, controller: controller);

    await tester.tap(find.byTooltip('Sửa họ tên'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Nguyễn Văn An');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Chỉnh sửa họ tên'), findsNothing);
    expect(find.text('Nguyễn Văn An'), findsOneWidget);
  });
}
