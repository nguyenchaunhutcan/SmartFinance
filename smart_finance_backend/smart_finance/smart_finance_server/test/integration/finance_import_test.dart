import 'package:serverpod_auth_idp_server/core.dart';
import 'package:smart_finance_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Finance import endpoint', (sessionBuilder, endpoints) {
    // ---------------------------------------------------------------------------
    // Helper: authenticated session
    // ---------------------------------------------------------------------------
    TestSessionBuilder auth(String userId) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(userId, {}),
    );

    // ---------------------------------------------------------------------------
    // Helper: build a minimal ImportLocalSnapshotRequest
    // ---------------------------------------------------------------------------
    ImportLocalSnapshotRequest buildRequest({
      String sourceHash = 'abc123',
      double monthlyBudget = 10000000,
      List<ImportTransactionRequest>? transactions,
      List<ImportRecurringRequest>? recurring,
    }) =>
        ImportLocalSnapshotRequest(
          sourceHash: sourceHash,
          settings: ImportSettingsRequest(
            monthlyBudget: monthlyBudget,
            openingBalance: 0,
            savingsBalance: 0,
            roundUpEnabled: false,
            roundUpUnit: 10000,
            budgetAlertEnabled: true,
            budgetAlertThreshold: 0.8,
            timezone: 'Asia/Ho_Chi_Minh',
          ),
          transactions: transactions ??
              [
                ImportTransactionRequest(
                  clientId: 'tx-10m',
                  amount: 10000000,
                  type: 'INCOME',
                  category: 'Lương',
                  note: 'Lương tháng 7',
                  occurredAt: DateTime.utc(2026, 7, 1),
                  updatedAt: DateTime.utc(2026, 7, 1),
                  roundUp: 0,
                ),
                ImportTransactionRequest(
                  clientId: 'tx-100k',
                  amount: 100000,
                  type: 'EXPENSE',
                  category: 'Ăn uống',
                  note: 'Bún bò',
                  occurredAt: DateTime.utc(2026, 7, 2),
                  updatedAt: DateTime.utc(2026, 7, 2),
                  roundUp: 0,
                ),
              ],
          recurring: recurring ?? [],
        );

    // ---------------------------------------------------------------------------
    // Test 1: import lần đầu giữ đúng 10.000.000đ và 100.000đ
    // ---------------------------------------------------------------------------
    test(
      'first import preserves exact VND amounts 10,000,000 and 100,000',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        final session = auth(user.id.uuid);

        final result = await endpoints.finance.importLocalSnapshot(
          session,
          buildRequest(),
        );

        expect(result.imported, isTrue);
        expect(
          result.snapshot.transactions
              .firstWhere((t) => t.clientId == 'tx-10m')
              .amount,
          10000000,
        );
        expect(
          result.snapshot.transactions
              .firstWhere((t) => t.clientId == 'tx-100k')
              .amount,
          100000,
        );
        expect(result.snapshot.settings.monthlyBudget, 10000000);
        expect(result.skippedReceiptCount, 0);
      },
    );

    // ---------------------------------------------------------------------------
    // Test 2: import lần hai không tăng số bản ghi (idempotent)
    // ---------------------------------------------------------------------------
    test(
      'second import call does not duplicate records (idempotent)',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        final session = auth(user.id.uuid);
        final req = buildRequest();

        await endpoints.finance.importLocalSnapshot(session, req);
        final result = await endpoints.finance.importLocalSnapshot(session, req);

        expect(result.imported, isFalse);
        // Snapshot phải vẫn đúng và không có bản ghi trùng
        final txClientIds = result.snapshot.transactions.map((t) => t.clientId);
        expect(
          txClientIds.where((id) => id == 'tx-10m').length,
          1,
          reason: 'tx-10m chỉ được có đúng 1 bản ghi sau 2 lần import',
        );
        expect(
          txClientIds.where((id) => id == 'tx-100k').length,
          1,
          reason: 'tx-100k chỉ được có đúng 1 bản ghi sau 2 lần import',
        );
      },
    );

    // ---------------------------------------------------------------------------
    // Test 3: một transaction amount không hợp lệ → rollback toàn bộ
    // ---------------------------------------------------------------------------
    test(
      'invalid transaction amount rolls back entire import batch',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        final session = auth(user.id.uuid);

        final badRequest = buildRequest(
          sourceHash: 'bad-hash',
          transactions: [
            ImportTransactionRequest(
              clientId: 'tx-good',
              amount: 50000,
              type: 'EXPENSE',
              category: 'Ăn uống',
              note: 'Ok',
              occurredAt: DateTime.utc(2026, 7, 1),
              updatedAt: DateTime.utc(2026, 7, 1),
              roundUp: 0,
            ),
            ImportTransactionRequest(
              clientId: 'tx-invalid',
              amount: 99.5, // lẻ đồng – vi phạm VND constraint
              type: 'EXPENSE',
              category: 'Ăn uống',
              note: 'Lẻ đồng',
              occurredAt: DateTime.utc(2026, 7, 2),
              updatedAt: DateTime.utc(2026, 7, 2),
              roundUp: 0,
            ),
          ],
        );

        await expectLater(
          endpoints.finance.importLocalSnapshot(session, badRequest),
          throwsA(anything),
        );

        // Sau rollback, snapshot phải trống (không có settings lẫn transactions)
        final snapshot = await endpoints.finance.getSnapshot(session);
        expect(
          snapshot.transactions.where((t) => t.clientId == 'tx-good'),
          isEmpty,
          reason: 'tx-good phải bị rollback cùng tx-invalid',
        );
      },
    );

    // ---------------------------------------------------------------------------
    // Test 4: user đã có dữ liệu server → imported = false, không trộn
    // ---------------------------------------------------------------------------
    test(
      'returns imported=false and does not mix data when server already has data',
      () async {
        final setupSession = sessionBuilder.build();
        final user = await AuthUsers().create(setupSession);
        final session = auth(user.id.uuid);

        // Seeding dữ liệu server trước
        await endpoints.finance.createTransaction(
          session,
          CreateFinanceTransactionRequest(
            clientId: 'server-existing',
            amount: 5000000,
            type: 'INCOME',
            category: 'Thưởng',
            note: 'Thưởng KPI',
            roundUp: 0,
          ),
        );

        // Import legacy – server đã có data
        final result = await endpoints.finance.importLocalSnapshot(
          session,
          buildRequest(sourceHash: 'device-hash'),
        );

        expect(result.imported, isFalse);
        // Dữ liệu thiết bị (tx-10m, tx-100k) không được xuất hiện
        final txIds = result.snapshot.transactions.map((t) => t.clientId);
        expect(txIds, contains('server-existing'));
        expect(txIds, isNot(contains('tx-10m')));
        expect(txIds, isNot(contains('tx-100k')));
      },
    );

    // ---------------------------------------------------------------------------
    // Test 5: hai user không tác động lẫn nhau
    // ---------------------------------------------------------------------------
    test(
      'importing data for user A does not affect user B',
      () async {
        final setupSession = sessionBuilder.build();
        final userA = await AuthUsers().create(setupSession);
        final userB = await AuthUsers().create(setupSession);
        final sessionA = auth(userA.id.uuid);
        final sessionB = auth(userB.id.uuid);

        await endpoints.finance.importLocalSnapshot(
          sessionA,
          buildRequest(sourceHash: 'hash-a'),
        );

        final snapshotB = await endpoints.finance.getSnapshot(sessionB);
        expect(snapshotB.transactions, isEmpty);
        expect(snapshotB.settings.monthlyBudget, 0);
      },
    );
  });
}
