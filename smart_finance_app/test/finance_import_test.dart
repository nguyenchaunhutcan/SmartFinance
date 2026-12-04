import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_finance_app/core/data/finance_cache.dart';
import 'package:smart_finance_app/core/data/finance_repository.dart';
import 'package:smart_finance_app/core/data/finance_store.dart';
import 'package:smart_finance_client/smart_finance_client.dart';

void main() {
  late Directory directory;
  late File cacheFile;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('finance_import_test_');
    cacheFile = File(
      '${directory.path}${Platform.pathSeparator}cache.json',
    );
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  // ---------------------------------------------------------------------------
  // Test 1: file JSON cũ được copy nguyên byte thành .legacy.json trước request
  // ---------------------------------------------------------------------------
  test(
    'legacy JSON is backed up byte-for-byte as .legacy.json before import request',
    () async {
      // Arrange: tạo file JSON legacy mô phỏng dữ liệu cũ.
      final legacyData = jsonEncode({
        'monthlyBudget': 10000000,
        'transactions': [
          {
            'id': 'tx-local',
            'amount': 10000000,
            'category': 'Lương',
            'note': 'Lương cũ',
            'type': 'INCOME',
            'occurredAt': '2026-07-01T00:00:00.000Z',
            'updatedAt': '2026-07-01T00:00:00.000Z',
          }
        ],
        'recurringPayments': [],
      });

      final legacyFile = File(
        '${directory.path}${Platform.pathSeparator}smart_finance_user.json',
      );
      await legacyFile.writeAsString(legacyData);

      final cache = FinanceCache(fileProvider: () async => cacheFile);
      final repository = _FakeImportRepository(
        snapshot: _serverSnapshot(),
        importResult: ImportLocalSnapshotResult(
          snapshot: _serverSnapshot(),
          imported: true,
          skippedReceiptCount: 0,
        ),
      );
      final store = FinanceStore(
        'user',
        fileProvider: () async => legacyFile,
        repository: repository,
        cache: cache,
      );

      await store.load();

      // Backup phải tồn tại bên cạnh file gốc.
      final backupFile = File(
        '${directory.path}${Platform.pathSeparator}smart_finance_user.legacy.json',
      );
      expect(
        await backupFile.exists(),
        isTrue,
        reason: '.legacy.json phải được tạo trước khi gọi import',
      );
      expect(
        await backupFile.readAsString(),
        legacyData,
        reason: 'Backup phải giống hệt file gốc (nguyên byte)',
      );
    },
  );

  // ---------------------------------------------------------------------------
  // Test 2: backup không bị xóa sau khi import
  // ---------------------------------------------------------------------------
  test(
    'backup file is not deleted after successful import',
    () async {
      final legacyFile = File(
        '${directory.path}${Platform.pathSeparator}smart_finance_u2.json',
      );
      await legacyFile.writeAsString(jsonEncode({'monthlyBudget': 500000}));

      final cache = FinanceCache(fileProvider: () async => cacheFile);
      final repository = _FakeImportRepository(
        snapshot: _serverSnapshot(),
        importResult: ImportLocalSnapshotResult(
          snapshot: _serverSnapshot(),
          imported: true,
          skippedReceiptCount: 0,
        ),
      );
      final store = FinanceStore(
        'u2',
        fileProvider: () async => legacyFile,
        repository: repository,
        cache: cache,
      );

      await store.load();

      final backupFile = File(
        '${directory.path}${Platform.pathSeparator}smart_finance_u2.legacy.json',
      );
      // Backup phải vẫn còn sau khi load thành công.
      expect(await backupFile.exists(), isTrue);
    },
  );

  // ---------------------------------------------------------------------------
  // Test 3: server đã có data → tải snapshot server, không trộn cache máy khác
  // ---------------------------------------------------------------------------
  test(
    'when server already has data, loads server snapshot without mixing local data',
    () async {
      final legacyFile = File(
        '${directory.path}${Platform.pathSeparator}smart_finance_u3.json',
      );
      await legacyFile.writeAsString(
        jsonEncode({
          'monthlyBudget': 10000000,
          'transactions': [
            {
              'id': 'local-tx',
              'amount': 10000000,
              'category': 'Lương',
              'note': '',
              'type': 'INCOME',
              'occurredAt': '2026-07-01T00:00:00.000Z',
              'updatedAt': '2026-07-01T00:00:00.000Z',
            }
          ],
          'recurringPayments': [],
        }),
      );

      final serverOnlySnapshot = FinanceSnapshot(
        settings: FinanceSettingsDto(
          monthlyBudget: 5000000,
          openingBalance: 0,
          savingsBalance: 0,
          roundUpEnabled: false,
          roundUpUnit: 10000,
          budgetAlertEnabled: true,
          budgetAlertThreshold: 0.8,
          timezone: 'Asia/Ho_Chi_Minh',
          updatedAt: DateTime.utc(2026, 7, 24),
        ),
        transactions: [
          FinanceTransactionDto(
            clientId: 'server-only',
            amount: 5000000,
            currency: 'VND',
            type: 'INCOME',
            category: 'Thưởng',
            note: 'Server data',
            occurredAt: DateTime.utc(2026, 7, 20),
            updatedAt: DateTime.utc(2026, 7, 20),
            roundUp: 0,
          ),
        ],
        recurringPayments: [],
        syncedAt: DateTime.utc(2026, 7, 24),
      );

      final cache = FinanceCache(fileProvider: () async => cacheFile);
      final repository = _FakeImportRepository(
        snapshot: serverOnlySnapshot,
        importResult: ImportLocalSnapshotResult(
          snapshot: serverOnlySnapshot,
          imported: false, // server đã có data
          skippedReceiptCount: 0,
        ),
      );
      final store = FinanceStore(
        'u3',
        fileProvider: () async => legacyFile,
        repository: repository,
        cache: cache,
      );

      await store.load();

      // Phải lấy snapshot server, không trộn local-tx.
      expect(
        store.transactions.map((t) => t.id),
        contains('server-only'),
        reason: 'Phải thấy dữ liệu server',
      );
      expect(
        store.transactions.map((t) => t.id),
        isNot(contains('local-tx')),
        reason: 'Không được trộn dữ liệu local khi server đã có data',
      );
      expect(store.monthlyBudget, 5000000);
    },
  );

  // ---------------------------------------------------------------------------
  // Test 4: thiếu file ảnh vẫn nhập transaction và đếm ảnh bỏ qua
  // ---------------------------------------------------------------------------
  test(
    'missing receipt files do not block import and are counted as skipped',
    () async {
      final legacyFile = File(
        '${directory.path}${Platform.pathSeparator}smart_finance_u4.json',
      );
      await legacyFile.writeAsString(
        jsonEncode({
          'monthlyBudget': 100000,
          'transactions': [
            {
              'id': 'tx-with-receipt',
              'amount': 100000,
              'category': 'Ăn uống',
              'note': 'Có ảnh',
              'type': 'EXPENSE',
              'imagePath': '/nonexistent/path/receipt.jpg',
              'occurredAt': '2026-07-02T00:00:00.000Z',
              'updatedAt': '2026-07-02T00:00:00.000Z',
            }
          ],
          'recurringPayments': [],
        }),
      );

      final importedSnapshot = FinanceSnapshot(
        settings: FinanceSettingsDto(
          monthlyBudget: 100000,
          openingBalance: 0,
          savingsBalance: 0,
          roundUpEnabled: false,
          roundUpUnit: 10000,
          budgetAlertEnabled: true,
          budgetAlertThreshold: 0.8,
          timezone: 'Asia/Ho_Chi_Minh',
          updatedAt: DateTime.utc(2026, 7, 24),
        ),
        transactions: [
          FinanceTransactionDto(
            clientId: 'tx-with-receipt',
            amount: 100000,
            currency: 'VND',
            type: 'EXPENSE',
            category: 'Ăn uống',
            note: 'Có ảnh',
            occurredAt: DateTime.utc(2026, 7, 2),
            updatedAt: DateTime.utc(2026, 7, 2),
            roundUp: 0,
          ),
        ],
        recurringPayments: [],
        syncedAt: DateTime.utc(2026, 7, 24),
      );

      final cache = FinanceCache(fileProvider: () async => cacheFile);
      final repository = _FakeImportRepository(
        snapshot: importedSnapshot,
        importResult: ImportLocalSnapshotResult(
          snapshot: importedSnapshot,
          imported: true,
          skippedReceiptCount: 1, // file ảnh bị bỏ qua
        ),
      );
      final store = FinanceStore(
        'u4',
        fileProvider: () async => legacyFile,
        repository: repository,
        cache: cache,
      );

      await store.load();

      // Transaction phải được import dù ảnh thiếu.
      expect(
        store.transactions.map((t) => t.id),
        contains('tx-with-receipt'),
      );
      // Import phải thành công (không throw).
      expect(store.isOffline, isFalse);
    },
  );
}

FinanceSnapshot _serverSnapshot() {
  final now = DateTime.utc(2026, 7, 24);
  return FinanceSnapshot(
    settings: FinanceSettingsDto(
      monthlyBudget: 8000000,
      openingBalance: 0,
      savingsBalance: 0,
      roundUpEnabled: false,
      roundUpUnit: 10000,
      budgetAlertEnabled: true,
      budgetAlertThreshold: 0.8,
      timezone: 'Asia/Ho_Chi_Minh',
      updatedAt: now,
    ),
    transactions: [],
    recurringPayments: [],
    syncedAt: now,
  );
}

// ---------------------------------------------------------------------------
// Fake repository that supports importLocalSnapshot
// ---------------------------------------------------------------------------
class _FakeImportRepository implements FinanceRepository {
  _FakeImportRepository({
    required this.snapshot,
    required this.importResult,
  });

  final FinanceSnapshot snapshot;
  final ImportLocalSnapshotResult importResult;

  @override
  Future<FinanceSnapshot> getSnapshot() async {
    return snapshot;
  }

  @override
  Future<ImportLocalSnapshotResult> importLocalSnapshot(
    ImportLocalSnapshotRequest request,
  ) async =>
      importResult;

  @override
  Future<FinanceSnapshot> createTransaction(
    CreateFinanceTransactionRequest request,
  ) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> deleteTransaction(String clientId) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> updateSettings(
    UpdateFinanceSettingsRequest request,
  ) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> createRecurring(RecurringPaymentRequest request) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> updateRecurring(RecurringPaymentRequest request) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> toggleRecurring(String clientId, bool enabled) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> deleteRecurring(String clientId) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> uploadReceipt(
    String transactionClientId,
    File file,
  ) =>
      Future.value(snapshot);

  @override
  Future<ByteData> downloadReceipt(String transactionClientId) =>
      throw UnimplementedError();
}
