import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_finance_client/smart_finance_client.dart' as server;

import 'finance_cache.dart';
import 'finance_repository.dart';

enum TimeFilter { day, week, month, quarter, year, custom, all }

class FinanceTransaction {
  final String id;
  final double amount;
  final String category;
  final String note;
  final String type;
  final String? imagePath;
  final DateTime occurredAt;
  final DateTime updatedAt;
  final double roundUp;

  const FinanceTransaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.type,
    this.imagePath,
    required this.occurredAt,
    required this.updatedAt,
    this.roundUp = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'category': category,
    'note': note,
    'type': type,
    'imagePath': imagePath,
    'occurredAt': occurredAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'roundUp': roundUp,
  };
  factory FinanceTransaction.fromJson(Map<String, dynamic> j) =>
      FinanceTransaction(
        id: j['id'],
        amount: (j['amount'] as num).toDouble(),
        category: j['category'],
        note: j['note'] ?? '',
        type: j['type'],
        imagePath: j['imagePath'],
        occurredAt: DateTime.parse(j['occurredAt']),
        updatedAt: DateTime.parse(j['updatedAt']),
        roundUp: (j['roundUp'] as num?)?.toDouble() ?? 0,
      );
}

class RecurringPayment {
  final String id;
  final String name;
  final double amount;
  final String category;
  final int day;
  final bool enabled;
  const RecurringPayment({
    required this.id,
    required this.name,
    required this.amount,
    required this.category,
    required this.day,
    this.enabled = true,
  });

  RecurringPayment copyWith({
    String? id,
    String? name,
    double? amount,
    String? category,
    int? day,
    bool? enabled,
  }) => RecurringPayment(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    day: day ?? this.day,
    enabled: enabled ?? this.enabled,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amount': amount,
    'category': category,
    'day': day,
    'enabled': enabled,
  };
  factory RecurringPayment.fromJson(Map<String, dynamic> j) => RecurringPayment(
    id: j['id'],
    name: j['name'],
    amount: (j['amount'] as num).toDouble(),
    category: j['category'],
    day: j['day'],
    enabled: j['enabled'] ?? true,
  );
}

class BudgetAlert {
  const BudgetAlert({
    required this.monthKey,
    required this.expense,
    required this.budget,
    required this.threshold,
  });

  final String monthKey;
  final double expense;
  final double budget;
  final double threshold;

  double get ratio => budget <= 0 ? 0 : expense / budget;
  int get percentage => (ratio * 100).round();
}

typedef FinanceStorePersistWriter =
    Future<void> Function(Map<String, dynamic> data);

class FinanceStore extends ChangeNotifier {
  factory FinanceStore(
    String userKey, {
    Future<File> Function()? fileProvider,
    DateTime Function()? clock,
    FinanceStorePersistWriter? persistWriter,
    FinanceRepository? repository,
    FinanceCache? cache,
  }) => FinanceStore._(
    userKey,
    fileProvider,
    clock,
    persistWriter,
    repository,
    cache,
  );

  FinanceStore._(
    this.userKey,
    this._fileProvider,
    this._clock,
    this._persistWriter,
    this._repository,
    FinanceCache? cache,
  ) : _cache =
          cache ??
          (_repository == null ? null : FinanceCache(userKey: userKey));

  final String userKey;
  final Future<File> Function()? _fileProvider;
  final DateTime Function()? _clock;
  final FinanceStorePersistWriter? _persistWriter;
  final FinanceRepository? _repository;
  final FinanceCache? _cache;
  final List<FinanceTransaction> transactions = [];
  final List<RecurringPayment> recurringPayments = [];
  double monthlyBudget = 0;
  double openingBalance = 0;
  double savingsBalance = 0;
  bool roundUpEnabled = true;
  int roundUpUnit = 10000;
  bool budgetAlertEnabled = true;
  double budgetAlertThreshold = .8;
  String? lastBudgetAlertMonth;
  bool loaded = false;
  bool isOffline = false;
  DateTime? lastSyncedAt;
  Object? loadError;

  BudgetAlert? _pendingBudgetAlert;

  /// Legacy UI state. New code should use [takePendingBudgetAlert].
  @Deprecated('Use takePendingBudgetAlert instead.')
  bool budgetWarningShown = false;

  bool get hasPendingBudgetAlert => _pendingBudgetAlert != null;

  DateTime _now() => _clock?.call() ?? DateTime.now();

  /// The store's notion of the current instant, honouring an injected clock.
  /// UI code needs this so date pickers stay consistent with stored data.
  DateTime get now => _now();

  Future<File> get _file async {
    if (_fileProvider != null) return _fileProvider();
    final dir = await getApplicationDocumentsDirectory();
    final safeKey = userKey.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File(
      '${dir.path}${Platform.pathSeparator}smart_finance_$safeKey.json',
    );
  }

  Future<void> load() async {
    try {
      transactions.clear();
      recurringPayments.clear();
      monthlyBudget = 0;
      openingBalance = 0;
      savingsBalance = 0;
      roundUpEnabled = true;
      roundUpUnit = 10000;
      budgetAlertEnabled = true;
      budgetAlertThreshold = .8;
      lastBudgetAlertMonth = null;
      _pendingBudgetAlert = null;
      budgetWarningShown = false;
      isOffline = false;
      lastSyncedAt = null;
      loadError = null;
      if (_repository != null) {
        try {
          final snapshot = await _repository.getSnapshot();
          // Attempt a one-time legacy import only when a file provider is
          // configured (production or explicit test). Without a file provider
          // `_file` would call getApplicationDocumentsDirectory() which may not
          // be available in unit-test environments.
          if (_fileProvider != null) {
            final legacyFile = await _file;
            if (await legacyFile.exists()) {
              // Back up the legacy file BEFORE contacting the server, so the
              // backup exists even if the import or app is interrupted.
              await _cache!.saveLegacyBackup(legacyFile);
              try {
                final request = await _buildImportRequest(legacyFile);
                if (request != null) {
                  await _repository.importLocalSnapshot(request);
                }
              } catch (_) {
                // Import errors are non-fatal: the server snapshot is still
                // applied below. Receipts that could not be uploaded are skipped.
              }
              // Re-fetch so the UI reflects any newly imported data.
              final refreshed = await _repository.getSnapshot();
              _applySnapshot(refreshed);
              await _cache.saveSnapshot(refreshed);
            } else {
              _applySnapshot(snapshot);
              await _cache!.saveSnapshot(snapshot);
            }
          } else {
            _applySnapshot(snapshot);
            await _cache!.saveSnapshot(snapshot);
          }
        } catch (error) {
          print('FINANCE_STORE_LOAD_ERROR: $error');
          isOffline = true;
          loadError = error;
          final snapshot = await _cache!.loadSnapshot();
          if (snapshot != null) {
            _applySnapshot(snapshot);
          }
        }
        _evaluateBudgetAlert();
        return;
      }
      final file = await _file;
      if (await file.exists()) {
        final j = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        monthlyBudget = (j['monthlyBudget'] as num?)?.toDouble() ?? 0;
        openingBalance = (j['openingBalance'] as num?)?.toDouble() ?? 0;
        savingsBalance = (j['savingsBalance'] as num?)?.toDouble() ?? 0;
        roundUpEnabled = j['roundUpEnabled'] ?? true;
        roundUpUnit = j['roundUpUnit'] ?? 10000;
        budgetAlertEnabled = j['budgetAlertEnabled'] is bool
            ? j['budgetAlertEnabled'] as bool
            : true;
        budgetAlertThreshold = _normalizeBudgetAlertThreshold(
          (j['budgetAlertThreshold'] as num?)?.toDouble() ?? .8,
        );
        final savedAlertMonth = j['lastBudgetAlertMonth'];
        lastBudgetAlertMonth =
            savedAlertMonth is String && savedAlertMonth.isNotEmpty
            ? savedAlertMonth
            : null;
        transactions.addAll(
          (j['transactions'] as List? ?? []).map(
            (e) => FinanceTransaction.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
        recurringPayments.addAll(
          (j['recurringPayments'] as List? ?? []).map(
            (e) => RecurringPayment.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      }
      final recurringChanged = _applyRecurringPayments();
      _evaluateBudgetAlert();
      if (recurringChanged) await _persist();
    } finally {
      loaded = true;
      notifyListeners();
    }
  }

  void _applySnapshot(server.FinanceSnapshot snapshot) {
    monthlyBudget = snapshot.settings.monthlyBudget;
    openingBalance = snapshot.settings.openingBalance;
    savingsBalance = snapshot.settings.savingsBalance;
    roundUpEnabled = snapshot.settings.roundUpEnabled;
    roundUpUnit = snapshot.settings.roundUpUnit.round();
    budgetAlertEnabled = snapshot.settings.budgetAlertEnabled;
    budgetAlertThreshold = snapshot.settings.budgetAlertThreshold;
    lastBudgetAlertMonth = snapshot.settings.lastBudgetAlertMonth;
    transactions
      ..clear()
      ..addAll(
        snapshot.transactions.map(
          (item) => FinanceTransaction(
            id: item.clientId,
            amount: item.amount,
            category: item.category,
            note: item.note,
            type: item.type,
            imagePath: item.receiptPath,
            occurredAt: item.occurredAt,
            updatedAt: item.updatedAt,
            roundUp: item.roundUp,
          ),
        ),
      );
    recurringPayments
      ..clear()
      ..addAll(
        snapshot.recurringPayments.map(
          (item) => RecurringPayment(
            id: item.clientId,
            name: item.name,
            amount: item.amount,
            category: item.category,
            day: item.day,
            enabled: item.enabled,
          ),
        ),
      );
    lastSyncedAt = snapshot.syncedAt;
  }

  Future<void> _acceptRemoteSnapshot(server.FinanceSnapshot snapshot) async {
    await _cache!.saveSnapshot(snapshot);
    _applySnapshot(snapshot);
    _evaluateBudgetAlert();
    notifyListeners();
  }

  /// Reads the legacy JSON file and converts it to an [ImportLocalSnapshotRequest].
  ///
  /// Returns `null` if the file cannot be parsed (e.g. empty or wrong format).
  Future<server.ImportLocalSnapshotRequest?> _buildImportRequest(
    File legacyFile,
  ) async {
    try {
      final content = await legacyFile.readAsString();
      if (content.trim().isEmpty) return null;
      final j = jsonDecode(content) as Map<String, dynamic>;

      // Build a simple hash from file content length + first 32 chars.
      final hashSource = '${content.length}:${content.substring(0, content.length.clamp(0, 32))}';
      final sourceHash = hashSource.hashCode.toRadixString(16);

      final settingsReq = server.ImportSettingsRequest(
        monthlyBudget: (j['monthlyBudget'] as num?)?.toDouble() ?? 0,
        openingBalance: (j['openingBalance'] as num?)?.toDouble() ?? 0,
        savingsBalance: (j['savingsBalance'] as num?)?.toDouble() ?? 0,
        roundUpEnabled: j['roundUpEnabled'] as bool? ?? true,
        roundUpUnit: (j['roundUpUnit'] as num?)?.toDouble() ?? 10000,
        budgetAlertEnabled: j['budgetAlertEnabled'] as bool? ?? true,
        budgetAlertThreshold:
            (j['budgetAlertThreshold'] as num?)?.toDouble() ?? 0.8,
        timezone: j['timezone'] as String? ?? 'Asia/Ho_Chi_Minh',
      );

      final txList = (j['transactions'] as List? ?? []).map((e) {
        final tx = Map<String, dynamic>.from(e as Map);
        return server.ImportTransactionRequest(
          clientId: tx['id'] as String,
          amount: (tx['amount'] as num).toDouble(),
          type: tx['type'] as String,
          category: tx['category'] as String,
          note: tx['note'] as String? ?? '',
          occurredAt: DateTime.parse(tx['occurredAt'] as String),
          updatedAt: DateTime.parse(tx['updatedAt'] as String),
          roundUp: (tx['roundUp'] as num?)?.toDouble() ?? 0,
          receiptPath: tx['imagePath'] as String?,
        );
      }).toList();

      final recList = (j['recurringPayments'] as List? ?? []).map((e) {
        final r = Map<String, dynamic>.from(e as Map);
        return server.ImportRecurringRequest(
          clientId: r['id'] as String,
          name: r['name'] as String,
          amount: (r['amount'] as num).toDouble(),
          category: r['category'] as String,
          day: r['day'] as int,
          enabled: r['enabled'] as bool? ?? true,
        );
      }).toList();

      return server.ImportLocalSnapshotRequest(
        sourceHash: sourceHash,
        settings: settingsReq,
        transactions: txList,
        recurring: recList,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() => load();

  Future<File?> receiptFor(String transactionClientId) async {
    if (_cache == null || _repository == null) {
      final transaction = transactions.firstWhere(
        (item) => item.id == transactionClientId,
      );
      final path = transaction.imagePath;
      return path == null ? null : File(path);
    }
    final cached = await _cache.cachedReceipt(transactionClientId);
    if (cached != null || isOffline) return cached;
    final bytes = await _repository.downloadReceipt(transactionClientId);
    return _cache.cacheReceipt(transactionClientId, bytes);
  }

  void _ensureOnline() {
    if (isOffline) {
      throw StateError(
        'Đang offline: chỉ có thể xem dữ liệu đã đồng bộ lần cuối.',
      );
    }
  }

  server.UpdateFinanceSettingsRequest _settingsRequest({
    double? budget,
    double? balance,
    double? savings,
    bool? roundUp,
    int? unit,
    bool? alertEnabled,
    double? alertThreshold,
    String? alertMonth,
  }) {
    return server.UpdateFinanceSettingsRequest(
      monthlyBudget: budget ?? monthlyBudget,
      openingBalance: balance ?? openingBalance,
      savingsBalance: savings ?? savingsBalance,
      roundUpEnabled: roundUp ?? roundUpEnabled,
      roundUpUnit: (unit ?? roundUpUnit).toDouble(),
      budgetAlertEnabled: alertEnabled ?? budgetAlertEnabled,
      budgetAlertThreshold: alertThreshold ?? budgetAlertThreshold,
      lastBudgetAlertMonth: alertMonth ?? lastBudgetAlertMonth,
      timezone: 'Asia/Ho_Chi_Minh',
    );
  }
  @Deprecated('Use server implementation instead. Retained for legacy mode.')
  Future<void> _persist() async {
    assert(_repository == null, 'Do not use local persistence when online');
    final data = <String, dynamic>{
      'monthlyBudget': monthlyBudget,
      'openingBalance': openingBalance,
      'savingsBalance': savingsBalance,
      'roundUpEnabled': roundUpEnabled,
      'roundUpUnit': roundUpUnit,
      'budgetAlertEnabled': budgetAlertEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      'lastBudgetAlertMonth': lastBudgetAlertMonth,
      'transactions': transactions.map((e) => e.toJson()).toList(),
      'recurringPayments': recurringPayments.map((e) => e.toJson()).toList(),
    };
    if (_persistWriter != null) {
      await _persistWriter(data);
      return;
    }
    final file = await _file;
    await file.writeAsString(jsonEncode(data), flush: true);
  }

  static double _normalizeBudgetAlertThreshold(double value) {
    if (!value.isFinite) return .8;
    return value.clamp(.7, 1.0).toDouble();
  }

  static String _monthKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';

  void _evaluateBudgetAlert() {
    final currentMonth = _monthKey(_now());
    if (!budgetAlertEnabled ||
        monthlyBudget <= 0 ||
        expense < monthlyBudget * budgetAlertThreshold ||
        lastBudgetAlertMonth == currentMonth) {
      _pendingBudgetAlert = null;
      return;
    }

    _pendingBudgetAlert = BudgetAlert(
      monthKey: currentMonth,
      expense: expense,
      budget: monthlyBudget,
      threshold: budgetAlertThreshold,
    );
  }

  /// Returns the current pending alert once and remembers it for this month.
  ///
  /// The month is persisted before this future completes, so reopening the app
  /// cannot show the same budget warning again.
  Future<BudgetAlert?> takePendingBudgetAlert() async {
    _evaluateBudgetAlert();
    final alert = _pendingBudgetAlert;
    if (alert == null) return null;
    if (_repository != null) {
      _ensureOnline();
      final snapshot = await _repository.updateSettings(
        _settingsRequest(alertMonth: alert.monthKey),
      );
      await _acceptRemoteSnapshot(snapshot);
      return alert;
    }

    final previousMonth = lastBudgetAlertMonth;
    _pendingBudgetAlert = null;
    lastBudgetAlertMonth = alert.monthKey;
    try {
      await _persist();
    } catch (_) {
      lastBudgetAlertMonth = previousMonth;
      _pendingBudgetAlert = alert;
      rethrow;
    }
    notifyListeners();
    return alert;
  }

  Future<void> setBudgetAlert({bool? enabled, double? threshold}) async {
    if (_repository != null) {
      _ensureOnline();
      final normalized = threshold == null
          ? budgetAlertThreshold
          : _normalizeBudgetAlertThreshold(threshold);
      final snapshot = await _repository.updateSettings(
        _settingsRequest(alertEnabled: enabled, alertThreshold: normalized),
      );
      await _acceptRemoteSnapshot(snapshot);
      return;
    }
    if (enabled != null) budgetAlertEnabled = enabled;
    if (threshold != null) {
      budgetAlertThreshold = _normalizeBudgetAlertThreshold(threshold);
    }
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<void> addTransaction({
    required double amount,
    required String category,
    required String note,
    required String type,
    String? imagePath,
    DateTime? date,
  }) async {
    final now = date ?? _now();
    double roundUp = 0;
    if (type == 'EXPENSE' && roundUpEnabled && roundUpUnit > 0) {
      final remainder = amount % roundUpUnit;
      if (remainder > 0) {
        roundUp = roundUpUnit - remainder;
      }
      if (balance < amount + roundUp) {
        throw StateError('Số dư ví không đủ cho giao dịch này.');
      }
    } else if (type == 'EXPENSE' && balance < amount) {
      throw StateError('Số dư ví không đủ cho giao dịch này.');
    }
    if (_repository != null) {
      _ensureOnline();
      final clientId = '${now.microsecondsSinceEpoch}';
      var snapshot = await _repository.createTransaction(
        server.CreateFinanceTransactionRequest(
          clientId: clientId,
          amount: amount,
          category: category,
          note: note,
          type: type,
          roundUp: roundUp,
          occurredAt: now.toUtc(),
        ),
      );
      await _acceptRemoteSnapshot(snapshot);
      if (imagePath != null) {
        snapshot = await _repository.uploadReceipt(clientId, File(imagePath));
        await _acceptRemoteSnapshot(snapshot);
      }
      return;
    }
    savingsBalance += roundUp;
    final savedImagePath = await _saveReceipt(imagePath, now);
    transactions.insert(
      0,
      FinanceTransaction(
        id: '${now.microsecondsSinceEpoch}',
        amount: amount,
        category: category,
        note: note,
        type: type,
        imagePath: savedImagePath,
        occurredAt: now,
        updatedAt: _now(),
        roundUp: roundUp,
      ),
    );
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<String?> _saveReceipt(String? sourcePath, DateTime now) async {
    if (sourcePath == null) return null;
    final source = File(sourcePath);
    if (!await source.exists()) return null;
    final dir = await getApplicationDocumentsDirectory();
    final extension = sourcePath.contains('.')
        ? sourcePath.substring(sourcePath.lastIndexOf('.'))
        : '.jpg';
    final target = File(
      '${dir.path}${Platform.pathSeparator}receipt_${now.microsecondsSinceEpoch}$extension',
    );
    await source.copy(target.path);
    return target.path;
  }

  Future<void> deleteTransaction(String id) async {
    if (_repository != null) {
      _ensureOnline();
      await _acceptRemoteSnapshot(await _repository.deleteTransaction(id));
      return;
    }
    final item = transactions.firstWhere((e) => e.id == id);
    if (item.roundUp > 0) savingsBalance -= item.roundUp;
    transactions.removeWhere((e) => e.id == id);
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<void> setSettings({
    double? budget,
    double? balance,
    bool? roundUp,
    int? unit,
  }) async {
    if (_repository != null) {
      _ensureOnline();
      await _acceptRemoteSnapshot(
        await _repository.updateSettings(
          _settingsRequest(
            budget: budget,
            balance: balance,
            roundUp: roundUp,
            unit: unit,
          ),
        ),
      );
      return;
    }
    if (budget != null) monthlyBudget = budget;
    if (balance != null) openingBalance = balance;
    if (roundUp != null) roundUpEnabled = roundUp;
    if (unit != null) roundUpUnit = unit;
    budgetWarningShown = false;
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<void> addRecurring(
    String name,
    double amount,
    String category,
    int day,
  ) async {
    if (_repository != null) {
      _ensureOnline();
      final id = '${_now().microsecondsSinceEpoch}';
      await _acceptRemoteSnapshot(
        await _repository.createRecurring(
          server.RecurringPaymentRequest(
            clientId: id,
            name: name,
            amount: amount,
            category: category,
            day: day.clamp(1, 31),
            enabled: true,
          ),
        ),
      );
      return;
    }
    recurringPayments.add(
      RecurringPayment(
        id: '${_now().microsecondsSinceEpoch}',
        name: name,
        amount: amount,
        category: category,
        day: day.clamp(1, 31),
      ),
    );
    _applyRecurringPayments();
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<void> removeRecurring(String id) async {
    if (_repository != null) {
      _ensureOnline();
      await _acceptRemoteSnapshot(await _repository.deleteRecurring(id));
      return;
    }
    recurringPayments.removeWhere((e) => e.id == id);
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<void> updateRecurring(RecurringPayment payment) async {
    if (_repository != null) {
      _ensureOnline();
      await _acceptRemoteSnapshot(
        await _repository.updateRecurring(
          server.RecurringPaymentRequest(
            clientId: payment.id,
            name: payment.name,
            amount: payment.amount,
            category: payment.category,
            day: payment.day.clamp(1, 31),
            enabled: payment.enabled,
          ),
        ),
      );
      return;
    }
    final index = recurringPayments.indexWhere((e) => e.id == payment.id);
    if (index < 0) {
      throw ArgumentError.value(
        payment.id,
        'payment.id',
        'Không tìm thấy hóa đơn định kỳ.',
      );
    }
    recurringPayments[index] = payment.copyWith(day: payment.day.clamp(1, 31));
    _applyRecurringPayments();
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  Future<void> toggleRecurring(String id, {bool? enabled}) async {
    if (_repository != null) {
      _ensureOnline();
      final payment = recurringPayments.firstWhere((item) => item.id == id);
      await _acceptRemoteSnapshot(
        await _repository.toggleRecurring(id, enabled ?? !payment.enabled),
      );
      return;
    }
    final index = recurringPayments.indexWhere((e) => e.id == id);
    if (index < 0) {
      throw ArgumentError.value(id, 'id', 'Không tìm thấy hóa đơn định kỳ.');
    }
    final payment = recurringPayments[index];
    recurringPayments[index] = payment.copyWith(
      enabled: enabled ?? !payment.enabled,
    );
    _applyRecurringPayments();
    _evaluateBudgetAlert();
    await _persist();
    notifyListeners();
  }

  @Deprecated('Use server implementation instead. Retained for legacy mode.')
  bool _applyRecurringPayments() {
    assert(_repository == null, 'Do not apply local recurring payments when online');
    final now = _now();
    var changed = false;
    for (final item in recurringPayments.where((e) => e.enabled)) {
      final lastDay = DateTime(now.year, now.month + 1, 0).day;
      final occurredDay = item.day > lastDay ? lastDay : item.day;
      if (occurredDay > now.day) continue;
      final id = 'rec_${item.id}_${now.year}_${now.month}';
      if (transactions.any((e) => e.id == id)) continue;
      transactions.add(
        FinanceTransaction(
          id: id,
          amount: item.amount,
          category: item.category,
          note: item.name,
          type: 'EXPENSE',
          occurredAt: DateTime(now.year, now.month, occurredDay),
          updatedAt: now,
        ),
      );
      changed = true;
    }
    return changed;
  }

  Iterable<FinanceTransaction> get currentMonthTransactions {
    final n = _now();
    return transactions.where(
      (e) => e.occurredAt.year == n.year && e.occurredAt.month == n.month,
    );
  }

  double get income => currentMonthTransactions
      .where((e) => e.type == 'INCOME')
      .fold(0, (a, e) => a + e.amount);
  double get expense => currentMonthTransactions
      .where((e) => e.type == 'EXPENSE')
      .fold(0, (a, e) => a + e.amount);
  double get balance =>
      openingBalance +
      transactions
          .where((e) => e.type == 'INCOME')
          .fold(0, (a, e) => a + e.amount) -
      transactions
          .where((e) => e.type == 'EXPENSE')
          .fold(0, (a, e) => a + e.amount) -
      transactions.fold(0, (a, e) => a + e.roundUp);
  double get budgetRatio => monthlyBudget <= 0 ? 0 : expense / monthlyBudget;
  Map<String, double> get categoryTotals {
    final result = <String, double>{};
    for (final e in currentMonthTransactions.where(
      (e) => e.type == 'EXPENSE',
    )) {
      result[e.category] = (result[e.category] ?? 0) + e.amount;
    }
    return result;
  }

  TimeFilter analyticsFilter = TimeFilter.month;
  DateTime? _customAnalyticsStart;
  DateTime? _customAnalyticsEnd;

  void setAnalyticsFilter(TimeFilter filter) {
    if (filter == TimeFilter.custom) {
      throw ArgumentError.value(
        filter,
        'filter',
        'Use setCustomAnalyticsRange for a custom range.',
      );
    }
    analyticsFilter = filter;
    _customAnalyticsStart = null;
    _customAnalyticsEnd = null;
    notifyListeners();
  }

  DateTime? get customAnalyticsStart => _customAnalyticsStart;
  DateTime? get customAnalyticsEnd => _customAnalyticsEnd;

  DateTime _localDate(DateTime value) {
    final local = _localInstant(value);
    return DateTime(local.year, local.month, local.day);
  }

  DateTime _localInstant(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

  void setCustomAnalyticsRange(DateTime start, DateTime end) {
    final normalizedStart = _localDate(start);
    final normalizedEnd = _localDate(end);
    if (normalizedEnd.isBefore(normalizedStart)) {
      throw ArgumentError('The custom analytics range is reversed.');
    }
    _customAnalyticsStart = normalizedStart;
    _customAnalyticsEnd = normalizedEnd;
    analyticsFilter = TimeFilter.custom;
    notifyListeners();
  }

  ({DateTime? start, DateTime? end}) get _analyticsBounds {
    final today = _localDate(_now());
    switch (analyticsFilter) {
      case TimeFilter.day:
        return (start: today, end: today.add(const Duration(days: 1)));
      case TimeFilter.week:
        final start = today.subtract(Duration(days: today.weekday - 1));
        return (start: start, end: start.add(const Duration(days: 7)));
      case TimeFilter.month:
        return (
          start: DateTime(today.year, today.month),
          end: DateTime(today.year, today.month + 1),
        );
      case TimeFilter.quarter:
        final startMonth = ((today.month - 1) ~/ 3) * 3 + 1;
        return (
          start: DateTime(today.year, startMonth),
          end: DateTime(today.year, startMonth + 3),
        );
      case TimeFilter.year:
        return (start: DateTime(today.year), end: DateTime(today.year + 1));
      case TimeFilter.custom:
        final start = _customAnalyticsStart;
        final end = _customAnalyticsEnd;
        if (start == null || end == null) {
          return (start: null, end: null);
        }
        return (start: start, end: end.add(const Duration(days: 1)));
      case TimeFilter.all:
        return (start: null, end: null);
    }
  }

  Iterable<FinanceTransaction> get analyticsTransactions {
    final bounds = _analyticsBounds;
    if (bounds.start == null || bounds.end == null) return transactions;
    return transactions.where((transaction) {
      final occurredAt = _localInstant(transaction.occurredAt);
      return !occurredAt.isBefore(bounds.start!) &&
          occurredAt.isBefore(bounds.end!);
    });
  }

  double get analyticsIncome => analyticsTransactions
      .where((e) => e.type == 'INCOME')
      .fold(0, (a, e) => a + e.amount);
  double get analyticsExpense => analyticsTransactions
      .where((e) => e.type == 'EXPENSE')
      .fold(0, (a, e) => a + e.amount);

  Map<String, double> get analyticsCategoryTotals {
    final result = <String, double>{};
    for (final e in analyticsTransactions.where((e) => e.type == 'EXPENSE')) {
      result[e.category] = (result[e.category] ?? 0) + e.amount;
    }
    return result;
  }

  Map<String, double> get analyticsSpendingTrend {
    final expenses = analyticsTransactions
        .where((item) => item.type == 'EXPENSE')
        .toList();
    var bounds = _analyticsBounds;
    if (bounds.start == null || bounds.end == null) {
      if (expenses.isEmpty) return {};
      final dates = expenses.map((item) => _localDate(item.occurredAt)).toList()
        ..sort();
      bounds = (
        start: dates.first,
        end: dates.last.add(const Duration(days: 1)),
      );
    }

    final start = bounds.start!;
    final end = bounds.end!;
    final groupByMonth = end.difference(start).inDays > 31;
    final result = <String, double>{};

    if (groupByMonth) {
      var cursor = DateTime(start.year, start.month);
      while (cursor.isBefore(end)) {
        result['${cursor.month.toString().padLeft(2, '0')}/${cursor.year}'] = 0;
        cursor = DateTime(cursor.year, cursor.month + 1);
      }
      for (final expense in expenses) {
        final occurredAt = _localInstant(expense.occurredAt);
        final key =
            '${occurredAt.month.toString().padLeft(2, '0')}/${occurredAt.year}';
        if (result.containsKey(key)) {
          result[key] = result[key]! + expense.amount;
        }
      }
      return result;
    }

    var cursor = start;
    while (cursor.isBefore(end)) {
      result['${cursor.day}/${cursor.month}'] = 0;
      cursor = cursor.add(const Duration(days: 1));
    }
    for (final expense in expenses) {
      final occurredAt = _localInstant(expense.occurredAt);
      final key = '${occurredAt.day}/${occurredAt.month}';
      if (result.containsKey(key)) {
        result[key] = result[key]! + expense.amount;
      }
    }
    return result;
  }

  Map<int, double> get last7Days {
    final today = _now();
    final result = <int, double>{};
    for (var i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      result[d.day] = 0;
    }
    for (final e in transactions.where((e) => e.type == 'EXPENSE')) {
      final age = DateTime(today.year, today.month, today.day)
          .difference(
            DateTime(e.occurredAt.year, e.occurredAt.month, e.occurredAt.day),
          )
          .inDays;
      if (age >= 0 && age < 7) {
        result[e.occurredAt.day] = (result[e.occurredAt.day] ?? 0) + e.amount;
      }
    }
    return result;
  }

  int get financialScore {
    var score = 500.0;
    if (monthlyBudget > 0) {
      score += budgetRatio <= .8
          ? 200
          : budgetRatio <= 1
          ? 50
          : -150;
    }
    final total = income + openingBalance;
    if (total > 0) {
      score += ((total - expense) / total * 250).clamp(0, 250);
    }
    score += (transactions.length * 5).clamp(0, 50);
    return score.clamp(0, 1000).round();
  }

  /// Total expense per month for the last six months, oldest first.
  /// The final entry is always the current month.
  List<({String label, double expense})> last6MonthsExpense() {
    final now = _localDate(_now());
    final buckets = <String, double>{};
    final months = <({int year, int month})>[];

    for (var i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i);
      months.add((year: date.year, month: date.month));
      buckets['${date.year}-${date.month}'] = 0;
    }

    for (final transaction in transactions.where((e) => e.type == 'EXPENSE')) {
      final occurredAt = _localInstant(transaction.occurredAt);
      final key = '${occurredAt.year}-${occurredAt.month}';
      if (buckets.containsKey(key)) {
        buckets[key] = buckets[key]! + transaction.amount;
      }
    }

    return [
      for (final month in months)
        (
          label:
              '${month.month.toString().padLeft(2, '0')}/'
              '${month.year.toString().substring(2)}',
          expense: buckets['${month.year}-${month.month}']!,
        ),
    ];
  }

  Future<File> exportCsv() async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}smart_finance_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    String esc(String v) => '"${v.replaceAll('"', '""')}"';
    final rows = <String>['Ngày,Loại,Danh mục,Ghi chú,Số tiền,Làm tròn'];
    for (final e in transactions) {
      rows.add(
        [
          e.occurredAt.toIso8601String(),
          e.type,
          esc(e.category),
          esc(e.note),
          e.amount,
          e.roundUp,
        ].join(','),
      );
    }
    return compute(_writeCsv, [file.path, '\uFEFF${rows.join('\n')}']);
  }
}

Future<File> _writeCsv(List<String> input) async =>
    File(input[0]).writeAsString(input[1], flush: true);
