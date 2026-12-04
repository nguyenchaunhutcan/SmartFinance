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
    directory = await Directory.systemTemp.createTemp('finance_sync_test_');
    cacheFile = File('${directory.path}${Platform.pathSeparator}cache.json');
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test(
    'online load applies the server snapshot and writes cache schema v2',
    () async {
      final repository = _FakeFinanceRepository(snapshot: _snapshot());
      final cache = FinanceCache(fileProvider: () async => cacheFile);
      final store = FinanceStore('user', repository: repository, cache: cache);

      await store.load();

      expect(store.isOffline, isFalse);
      expect(store.monthlyBudget, 8000000);
      expect(store.transactions.single.amount, 10000000);
      expect(
        (await cache.loadSnapshot())?.transactions.single.clientId,
        'salary',
      );
      expect(await cacheFile.readAsString(), contains('"schemaVersion":2'));
    },
  );

  test('offline load reads cache and rejects every mutation', () async {
    final cache = FinanceCache(fileProvider: () async => cacheFile);
    await cache.saveSnapshot(_snapshot());
    final repository = _FakeFinanceRepository(
      snapshot: _snapshot(),
      loadError: const SocketException('offline'),
    );
    final store = FinanceStore('user', repository: repository, cache: cache);

    await store.load();

    expect(store.isOffline, isTrue);
    expect(store.transactions.single.id, 'salary');
    await expectLater(
      store.addTransaction(
        amount: 100000,
        category: 'Food',
        note: 'Must not be local',
        type: 'EXPENSE',
      ),
      throwsA(isA<StateError>()),
    );
    expect(repository.createCalls, 0);
    expect(store.transactions.single.id, 'salary');
  });

  test('failed server mutation leaves UI and cache unchanged', () async {
    final repository = _FakeFinanceRepository(
      snapshot: _snapshot(),
      mutationError: StateError('server rejected'),
    );
    final cache = FinanceCache(fileProvider: () async => cacheFile);
    final store = FinanceStore('user', repository: repository, cache: cache);
    await store.load();
    final before = await cacheFile.readAsString();

    await expectLater(
      store.addTransaction(
        amount: 100000,
        category: 'Food',
        note: 'Rejected',
        type: 'EXPENSE',
      ),
      throwsA(isA<StateError>()),
    );

    expect(store.transactions.map((item) => item.id), ['salary']);
    expect(await cacheFile.readAsString(), before);
  });

  test('a backdated transaction sends its date to the server', () async {
    final repository = _FakeFinanceRepository(snapshot: _snapshot());
    final cache = FinanceCache(fileProvider: () async => cacheFile);
    final store = FinanceStore(
      'user',
      repository: repository,
      cache: cache,
      clock: () => DateTime(2026, 7, 27, 12),
    );
    await store.load();

    await store.addTransaction(
      amount: 2000000,
      category: 'Ăn uống',
      note: 'Chi tháng 5',
      type: 'EXPENSE',
      date: DateTime(2026, 5, 14, 9, 30),
    );

    final sent = repository.lastCreateRequest;
    expect(sent, isNotNull);
    expect(sent!.occurredAt, isNotNull);
    expect(sent.occurredAt!.isUtc, isTrue);
    expect(
      sent.occurredAt!.toLocal(),
      DateTime(2026, 5, 14, 9, 30),
    );
  });

  test('a transaction without a date leaves occurredAt at the clock', () async {
    final repository = _FakeFinanceRepository(snapshot: _snapshot());
    final cache = FinanceCache(fileProvider: () async => cacheFile);
    final store = FinanceStore(
      'user',
      repository: repository,
      cache: cache,
      clock: () => DateTime(2026, 7, 27, 12),
    );
    await store.load();

    await store.addTransaction(
      amount: 50000,
      category: 'Ăn uống',
      note: 'Hôm nay',
      type: 'EXPENSE',
    );

    expect(
      repository.lastCreateRequest!.occurredAt!.toLocal(),
      DateTime(2026, 7, 27, 12),
    );
  });

  test('downloaded receipts remain available from the device cache', () async {
    final cache = FinanceCache(fileProvider: () async => cacheFile);
    final bytes = Uint8List.fromList([1, 2, 3, 4]).buffer.asByteData();

    final saved = await cache.cacheReceipt('receipt/unsafe', bytes);

    expect(saved.path, isNot(contains('receipt/unsafe')));
    expect(await saved.readAsBytes(), [1, 2, 3, 4]);
    expect(await cache.cachedReceipt('receipt/unsafe'), isNotNull);
  });
}

FinanceSnapshot _snapshot() {
  final now = DateTime.utc(2026, 7, 24, 7);
  return FinanceSnapshot(
    settings: FinanceSettingsDto(
      monthlyBudget: 8000000,
      openingBalance: 1000000,
      savingsBalance: 500000,
      roundUpEnabled: true,
      roundUpUnit: 10000,
      budgetAlertEnabled: true,
      budgetAlertThreshold: .8,
      timezone: 'Asia/Ho_Chi_Minh',
      updatedAt: now,
    ),
    transactions: [
      FinanceTransactionDto(
        clientId: 'salary',
        amount: 10000000,
        currency: 'VND',
        type: 'INCOME',
        category: 'Salary',
        note: 'July',
        occurredAt: now,
        updatedAt: now,
        roundUp: 0,
      ),
    ],
    recurringPayments: [],
    syncedAt: now,
  );
}

class _FakeFinanceRepository implements FinanceRepository {
  _FakeFinanceRepository({
    required this.snapshot,
    this.loadError,
    this.mutationError,
  });

  FinanceSnapshot snapshot;
  final Object? loadError;
  final Object? mutationError;
  int createCalls = 0;
  CreateFinanceTransactionRequest? lastCreateRequest;

  @override
  Future<FinanceSnapshot> getSnapshot() async {
    if (loadError != null) throw loadError!;
    return snapshot;
  }

  @override
  Future<ImportLocalSnapshotResult> importLocalSnapshot(
    ImportLocalSnapshotRequest request,
  ) async =>
      ImportLocalSnapshotResult(
        snapshot: snapshot,
        imported: false,
        skippedReceiptCount: 0,
      );

  @override
  Future<FinanceSnapshot> createTransaction(
    CreateFinanceTransactionRequest request,
  ) async {
    createCalls++;
    lastCreateRequest = request;
    if (mutationError != null) throw mutationError!;
    return snapshot;
  }

  @override
  Future<FinanceSnapshot> deleteTransaction(String clientId) =>
      Future.value(snapshot);

  @override
  Future<FinanceSnapshot> updateSettings(
    UpdateFinanceSettingsRequest request,
  ) => Future.value(snapshot);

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
  ) => Future.value(snapshot);

  @override
  Future<ByteData> downloadReceipt(String transactionClientId) =>
      throw UnimplementedError();
}
