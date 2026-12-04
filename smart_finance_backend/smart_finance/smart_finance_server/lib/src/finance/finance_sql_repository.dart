import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'finance_money.dart';
import 'recurring_schedule.dart';

class FinanceSqlRepository {
  FinanceSqlRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  Future<bool> transactionExists(
    Session session,
    UuidValue userId,
    String clientId,
  ) async {
    final rows = await session.db.unsafeQuery(
      '''
SELECT 1
FROM finance_transaction
WHERE user_id = @userId AND client_id = @clientId
''',
      parameters: QueryParameters.named({
        'userId': userId.uuid,
        'clientId': clientId,
      }),
    );
    return rows.isNotEmpty;
  }

  Future<void> attachReceipt(
    Session session,
    UuidValue userId,
    String clientId,
    String path,
  ) async {
    final updated = await session.db.unsafeExecute(
      '''
UPDATE finance_transaction
SET receipt_path = @path, updated_at = @updatedAt
WHERE user_id = @userId AND client_id = @clientId
''',
      parameters: QueryParameters.named({
        'userId': userId.uuid,
        'clientId': clientId,
        'path': path,
        'updatedAt': _clock().toUtc(),
      }),
    );
    if (updated != 1) {
      throw StateError('Transaction not found');
    }
  }

  Future<String?> getReceiptPath(
    Session session,
    UuidValue userId,
    String clientId,
  ) async {
    final rows = await session.db.unsafeQuery(
      '''
SELECT receipt_path
FROM finance_transaction
WHERE user_id = @userId AND client_id = @clientId
''',
      parameters: QueryParameters.named({
        'userId': userId.uuid,
        'clientId': clientId,
      }),
    );
    if (rows.isEmpty) throw StateError('Transaction not found');
    return rows.single.first as String?;
  }

  Future<void> createTransaction(
    Session session,
    UuidValue userId,
    CreateFinanceTransactionRequest request,
    DateTime occurredAt,
    DateTime updatedAt,
  ) async {
    final amount = validateVndAmount(request.amount);
    final roundUp = validateVndAmount(request.roundUp, fieldName: 'roundUp');
    await session.db.transaction((transaction) async {
      await session.db.unsafeExecute(
        '''
INSERT INTO finance_transaction (
  user_id, client_id, amount, type, category, note,
  occurred_at, updated_at, round_up
)
VALUES (
  @userId, @clientId, CAST(@amount AS numeric)::money, @type, @category, @note,
  @occurredAt, @updatedAt, CAST(@roundUp AS numeric)::money
)
''',
        parameters: QueryParameters.named({
          'userId': userId.uuid,
          'clientId': request.clientId,
          'amount': amount,
          'type': request.type,
          'category': request.category,
          'note': request.note,
          'occurredAt': occurredAt,
          'updatedAt': updatedAt,
          'roundUp': roundUp,
        }),
        transaction: transaction,
      );
      if (roundUp > 0) {
        await session.db.unsafeExecute(
          '''
INSERT INTO finance_settings (user_id, savings_balance, updated_at)
VALUES (
  @userId,
  CAST(@roundUp AS numeric)::money,
  @updatedAt
)
ON CONFLICT (user_id) DO UPDATE SET
  savings_balance = (
    finance_settings.savings_balance::numeric + @roundUp
  )::money,
  updated_at = @updatedAt
''',
          parameters: QueryParameters.named({
            'userId': userId.uuid,
            'roundUp': roundUp,
            'updatedAt': updatedAt,
          }),
          transaction: transaction,
        );
      }
    });
  }

  Future<void> deleteTransaction(
    Session session,
    UuidValue userId,
    String clientId,
  ) async {
    await session.db.transaction((transaction) async {
      final deleted = await session.db.unsafeQuery(
        '''
DELETE FROM finance_transaction
WHERE user_id = @userId AND client_id = @clientId
RETURNING round_up::numeric
''',
        parameters: QueryParameters.named({
          'userId': userId.uuid,
          'clientId': clientId,
        }),
        transaction: transaction,
      );
      if (deleted.isEmpty) return;
      final roundUp = validateVndAmount(
        vndNumericToDouble(deleted.first.first),
      );
      if (roundUp == 0) return;
      await session.db.unsafeExecute(
        '''
UPDATE finance_settings
SET
  savings_balance = GREATEST(
    0,
    savings_balance::numeric - @roundUp
  )::money,
  updated_at = @updatedAt
WHERE user_id = @userId
''',
        parameters: QueryParameters.named({
          'userId': userId.uuid,
          'roundUp': roundUp,
          'updatedAt': _clock().toUtc(),
        }),
        transaction: transaction,
      );
    });
  }

  Future<void> updateSettings(
    Session session,
    UuidValue userId,
    UpdateFinanceSettingsRequest request,
  ) async {
    final monthlyBudget = validateVndAmount(
      request.monthlyBudget,
      fieldName: 'monthlyBudget',
    );
    final openingBalance = validateVndAmount(
      request.openingBalance,
      fieldName: 'openingBalance',
    );
    final savingsBalance = validateVndAmount(
      request.savingsBalance,
      fieldName: 'savingsBalance',
    );
    final roundUpUnit = validateVndAmount(
      request.roundUpUnit,
      fieldName: 'roundUpUnit',
    );
    await session.db.unsafeExecute(
      '''
INSERT INTO finance_settings (
  user_id, monthly_budget, opening_balance, savings_balance,
  round_up_enabled, round_up_unit, budget_alert_enabled,
  budget_alert_threshold, last_budget_alert_month, timezone, updated_at
)
VALUES (
  @userId,
  CAST(@monthlyBudget AS numeric)::money,
  CAST(@openingBalance AS numeric)::money,
  CAST(@savingsBalance AS numeric)::money,
  @roundUpEnabled,
  CAST(@roundUpUnit AS numeric)::money,
  @budgetAlertEnabled,
  @budgetAlertThreshold,
  @lastBudgetAlertMonth,
  @timezone,
  @updatedAt
)
ON CONFLICT (user_id) DO UPDATE SET
  monthly_budget = EXCLUDED.monthly_budget,
  opening_balance = EXCLUDED.opening_balance,
  savings_balance = EXCLUDED.savings_balance,
  round_up_enabled = EXCLUDED.round_up_enabled,
  round_up_unit = EXCLUDED.round_up_unit,
  budget_alert_enabled = EXCLUDED.budget_alert_enabled,
  budget_alert_threshold = EXCLUDED.budget_alert_threshold,
  last_budget_alert_month = EXCLUDED.last_budget_alert_month,
  timezone = EXCLUDED.timezone,
  updated_at = EXCLUDED.updated_at
''',
      parameters: QueryParameters.named({
        'userId': userId.uuid,
        'monthlyBudget': monthlyBudget,
        'openingBalance': openingBalance,
        'savingsBalance': savingsBalance,
        'roundUpEnabled': request.roundUpEnabled,
        'roundUpUnit': roundUpUnit,
        'budgetAlertEnabled': request.budgetAlertEnabled,
        'budgetAlertThreshold': request.budgetAlertThreshold,
        'lastBudgetAlertMonth': request.lastBudgetAlertMonth,
        'timezone': request.timezone,
        'updatedAt': _clock().toUtc(),
      }),
    );
  }

  Future<void> createRecurring(
    Session session,
    UuidValue userId,
    RecurringPaymentRequest request,
  ) async {
    await session.db.unsafeExecute(
      '''
INSERT INTO recurring_payment (
  user_id, client_id, name, amount, category, schedule_day, enabled, updated_at
)
VALUES (
  @userId, @clientId, @name, CAST(@amount AS numeric)::money,
  @category, @day, @enabled, @updatedAt
)
''',
      parameters: _recurringParameters(userId, request),
    );
  }

  Future<void> updateRecurring(
    Session session,
    UuidValue userId,
    RecurringPaymentRequest request,
  ) async {
    await session.db.unsafeExecute(
      '''
UPDATE recurring_payment
SET
  name = @name,
  amount = CAST(@amount AS numeric)::money,
  category = @category,
  schedule_day = @day,
  enabled = @enabled,
  updated_at = @updatedAt
WHERE user_id = @userId AND client_id = @clientId
''',
      parameters: _recurringParameters(userId, request),
    );
  }

  Future<void> toggleRecurring(
    Session session,
    UuidValue userId,
    String clientId,
    bool enabled,
  ) async {
    await session.db.unsafeExecute(
      '''
UPDATE recurring_payment
SET enabled = @enabled, updated_at = @updatedAt
WHERE user_id = @userId AND client_id = @clientId
''',
      parameters: QueryParameters.named({
        'userId': userId.uuid,
        'clientId': clientId,
        'enabled': enabled,
        'updatedAt': _clock().toUtc(),
      }),
    );
  }

  Future<void> deleteRecurring(
    Session session,
    UuidValue userId,
    String clientId,
  ) async {
    await session.db.unsafeExecute(
      '''
DELETE FROM recurring_payment
WHERE user_id = @userId AND client_id = @clientId
''',
      parameters: QueryParameters.named({
        'userId': userId.uuid,
        'clientId': clientId,
      }),
    );
  }

  /// Imports legacy local JSON data atomically and idempotently.
  ///
  /// Returns `(imported: true, skippedReceipts: 0)` if the data was written,
  /// or `(imported: false, skippedReceipts: 0)` if the server already has data
  /// for this user (existing transactions, settings, or a completed import).
  ///
  /// Uses a PostgreSQL advisory lock keyed to the user's numeric hash so
  /// concurrent calls from the same account do not race.
  Future<({bool imported, int skippedReceipts})> importLocalSnapshot(
    Session session,
    UuidValue userId,
    ImportLocalSnapshotRequest request,
  ) async {
    // Validate every amount before acquiring any lock.
    validateVndAmount(request.settings.monthlyBudget, fieldName: 'monthlyBudget');
    validateVndAmount(request.settings.openingBalance, fieldName: 'openingBalance');
    validateVndAmount(request.settings.savingsBalance, fieldName: 'savingsBalance');
    validateVndAmount(request.settings.roundUpUnit, fieldName: 'roundUpUnit');
    for (final tx in request.transactions) {
      validateVndAmount(tx.amount, fieldName: 'transaction.${tx.clientId}.amount');
      validateVndAmount(tx.roundUp, fieldName: 'transaction.${tx.clientId}.roundUp');
    }
    for (final rec in request.recurring) {
      validateVndAmount(rec.amount, fieldName: 'recurring.${rec.clientId}.amount');
      if (rec.day < 1 || rec.day > 31) {
        throw ArgumentError.value(rec.day, 'recurring.${rec.clientId}.day');
      }
    }

    int skippedReceipts = 0;
    bool wasImported = false;

    await session.db.transaction((tx) async {
      // Advisory lock: bigint derived from user UUID hash to prevent
      // concurrent imports for the same user.
      final lockKey = userId.uuid.hashCode & 0x7FFFFFFFFFFFFFFF;
      await session.db.unsafeExecute(
        'SELECT pg_advisory_xact_lock(@lockKey)',
        parameters: QueryParameters.named({'lockKey': lockKey}),
        transaction: tx,
      );

      // Check if user already has server data (settings or transactions).
      final hasSettings = await session.db.unsafeQuery(
        'SELECT 1 FROM finance_settings WHERE user_id = @userId LIMIT 1',
        parameters: QueryParameters.named({'userId': userId.uuid}),
        transaction: tx,
      );
      final hasTransactions = await session.db.unsafeQuery(
        'SELECT 1 FROM finance_transaction WHERE user_id = @userId LIMIT 1',
        parameters: QueryParameters.named({'userId': userId.uuid}),
        transaction: tx,
      );

      if (hasSettings.isNotEmpty || hasTransactions.isNotEmpty) {
        // Server already has data – mark import as skipped (do not mix).
        // We still record the attempt so the client knows.
        // Returning without writing; the transaction will commit cleanly.
        return;
      }

      // Check if already imported (completed state).
      final importState = await session.db.unsafeQuery(
        '''
SELECT data_completed_at
FROM finance_import_state
WHERE user_id = @userId
''',
        parameters: QueryParameters.named({'userId': userId.uuid}),
        transaction: tx,
      );
      if (importState.isNotEmpty && importState.first.first != null) {
        // Already completed import – idempotent: nothing to do.
        // wasImported stays false.
        return;
      }

      // Upsert import state with source hash (marks in-progress).
      await session.db.unsafeExecute(
        '''
INSERT INTO finance_import_state (user_id, source_hash, updated_at)
VALUES (@userId, @sourceHash, @now)
ON CONFLICT (user_id) DO UPDATE SET
  source_hash = EXCLUDED.source_hash,
  updated_at = EXCLUDED.updated_at
''',
        parameters: QueryParameters.named({
          'userId': userId.uuid,
          'sourceHash': request.sourceHash,
          'now': _clock().toUtc(),
        }),
        transaction: tx,
      );

      // Import settings.
      final monthlyBudget = validateVndAmount(request.settings.monthlyBudget, fieldName: 'monthlyBudget');
      final openingBalance = validateVndAmount(request.settings.openingBalance, fieldName: 'openingBalance');
      final savingsBalance = validateVndAmount(request.settings.savingsBalance, fieldName: 'savingsBalance');
      final roundUpUnit = validateVndAmount(request.settings.roundUpUnit, fieldName: 'roundUpUnit');
      await session.db.unsafeExecute(
        '''
INSERT INTO finance_settings (
  user_id, monthly_budget, opening_balance, savings_balance,
  round_up_enabled, round_up_unit, budget_alert_enabled,
  budget_alert_threshold, timezone, updated_at
)
VALUES (
  @userId,
  CAST(@monthlyBudget AS numeric)::money,
  CAST(@openingBalance AS numeric)::money,
  CAST(@savingsBalance AS numeric)::money,
  @roundUpEnabled,
  CAST(@roundUpUnit AS numeric)::money,
  @budgetAlertEnabled,
  @budgetAlertThreshold,
  @timezone,
  @now
)
ON CONFLICT (user_id) DO NOTHING
''',
        parameters: QueryParameters.named({
          'userId': userId.uuid,
          'monthlyBudget': monthlyBudget,
          'openingBalance': openingBalance,
          'savingsBalance': savingsBalance,
          'roundUpEnabled': request.settings.roundUpEnabled,
          'roundUpUnit': roundUpUnit,
          'budgetAlertEnabled': request.settings.budgetAlertEnabled,
          'budgetAlertThreshold': request.settings.budgetAlertThreshold,
          'timezone': request.settings.timezone,
          'now': _clock().toUtc(),
        }),
        transaction: tx,
      );

      // Import transactions.
      for (final t in request.transactions) {
        final amount = validateVndAmount(t.amount, fieldName: 'tx.${t.clientId}.amount');
        final roundUp = validateVndAmount(t.roundUp, fieldName: 'tx.${t.clientId}.roundUp');
        // Skip receipt path validation – missing files counted separately.
        if (t.receiptPath != null) skippedReceipts++;
        await session.db.unsafeExecute(
          '''
INSERT INTO finance_transaction (
  user_id, client_id, amount, type, category, note,
  occurred_at, updated_at, round_up
)
VALUES (
  @userId, @clientId, CAST(@amount AS numeric)::money,
  @type, @category, @note, @occurredAt, @updatedAt,
  CAST(@roundUp AS numeric)::money
)
ON CONFLICT (user_id, client_id) DO NOTHING
''',
          parameters: QueryParameters.named({
            'userId': userId.uuid,
            'clientId': t.clientId,
            'amount': amount,
            'type': t.type,
            'category': t.category,
            'note': t.note,
            'occurredAt': t.occurredAt.toUtc(),
            'updatedAt': t.updatedAt.toUtc(),
            'roundUp': roundUp,
          }),
          transaction: tx,
        );
      }

      // Import recurring payments.
      for (final r in request.recurring) {
        final amount = validateVndAmount(r.amount, fieldName: 'rec.${r.clientId}.amount');
        await session.db.unsafeExecute(
          '''
INSERT INTO recurring_payment (
  user_id, client_id, name, amount, category, schedule_day, enabled, updated_at
)
VALUES (
  @userId, @clientId, @name, CAST(@amount AS numeric)::money,
  @category, @day, @enabled, @now
)
ON CONFLICT (user_id, client_id) DO NOTHING
''',
          parameters: QueryParameters.named({
            'userId': userId.uuid,
            'clientId': r.clientId,
            'name': r.name,
            'amount': amount,
            'category': r.category,
            'day': r.day,
            'enabled': r.enabled,
            'now': _clock().toUtc(),
          }),
          transaction: tx,
        );
      }

      // Mark data import as completed.
      await session.db.unsafeExecute(
        '''
UPDATE finance_import_state
SET data_completed_at = @now, updated_at = @now
WHERE user_id = @userId
''',
        parameters: QueryParameters.named({
          'userId': userId.uuid,
          'now': _clock().toUtc(),
        }),
        transaction: tx,
      );

      // Only set wasImported = true here, inside the success path.
      wasImported = true;
    });

    return (imported: wasImported, skippedReceipts: skippedReceipts);
  }

  QueryParameters _recurringParameters(
    UuidValue userId,
    RecurringPaymentRequest request,
  ) {
    return QueryParameters.named({
      'userId': userId.uuid,
      'clientId': request.clientId,
      'name': request.name,
      'amount': validateVndAmount(request.amount),
      'category': request.category,
      'day': request.day,
      'enabled': request.enabled,
      'updatedAt': _clock().toUtc(),
    });
  }

  Future<void> _materializeDueRecurring(
    Session session,
    UuidValue userId,
  ) async {
    final localNow = _clock().toUtc().add(const Duration(hours: 7));
    final recurring = await session.db.unsafeQuery(
      '''
SELECT client_id, name, amount::numeric, category, schedule_day
FROM recurring_payment
WHERE user_id = @userId AND enabled = true
ORDER BY id
''',
      parameters: QueryParameters.named({'userId': userId.uuid}),
    );
    await session.db.transaction((transaction) async {
      for (final row in recurring) {
        final scheduled = scheduledLocalDate(
          localNow.year,
          localNow.month,
          row[4] as int,
        );
        final today = DateTime(localNow.year, localNow.month, localNow.day);
        if (today.isBefore(scheduled)) continue;

        final recurringClientId = row[0] as String;
        final amount = validateVndAmount(vndNumericToDouble(row[2]));
        final occurredAt = DateTime.utc(
          scheduled.year,
          scheduled.month,
          scheduled.day,
        ).subtract(const Duration(hours: 7));
        await session.db.unsafeExecute(
          '''
INSERT INTO finance_transaction (
  user_id, client_id, amount, type, category, note,
  occurred_at, updated_at, round_up, recurring_source_client_id
)
VALUES (
  @userId, @clientId, CAST(@amount AS numeric)::money, 'EXPENSE',
  @category, @note, @occurredAt, @updatedAt, 0::money, @recurringSourceClientId
)
ON CONFLICT (user_id, client_id) DO NOTHING
''',
          parameters: QueryParameters.named({
            'userId': userId.uuid,
            'clientId':
                'rec_${recurringClientId}_${localNow.year}_${localNow.month}',
            'amount': amount,
            'category': row[3] as String,
            'note': row[1] as String,
            'occurredAt': occurredAt,
            'updatedAt': _clock().toUtc(),
            'recurringSourceClientId': recurringClientId,
          }),
          transaction: transaction,
        );
      }
    });
  }

  Future<FinanceSnapshot> getSnapshot(
    Session session,
    UuidValue userId,
  ) async {
    await _materializeDueRecurring(session, userId);
    final parameters = QueryParameters.named({'userId': userId.uuid});
    final settingsResult = await session.db.unsafeQuery(
      '''
SELECT
  monthly_budget::numeric,
  opening_balance::numeric,
  savings_balance::numeric,
  round_up_enabled,
  round_up_unit::numeric,
  budget_alert_enabled,
  budget_alert_threshold::double precision,
  last_budget_alert_month,
  timezone,
  updated_at
FROM finance_settings
WHERE user_id = @userId
''',
      parameters: parameters,
    );
    final transactionResult = await session.db.unsafeQuery(
      '''
SELECT
  client_id,
  amount::numeric,
  currency,
  type,
  category,
  note,
  occurred_at,
  updated_at,
  round_up::numeric,
  receipt_path,
  recurring_source_client_id
FROM finance_transaction
WHERE user_id = @userId
ORDER BY occurred_at DESC, id DESC
''',
      parameters: parameters,
    );
    final recurringResult = await session.db.unsafeQuery(
      '''
SELECT
  client_id,
  name,
  amount::numeric,
  currency,
  category,
  schedule_day,
  enabled,
  updated_at
FROM recurring_payment
WHERE user_id = @userId
ORDER BY id
''',
      parameters: parameters,
    );
    final syncedAt = _clock().toUtc();

    return FinanceSnapshot(
      settings: settingsResult.isEmpty
          ? _defaultSettings(syncedAt)
          : _settingsFromRow(settingsResult.first),
      transactions: transactionResult.map(_transactionFromRow).toList(),
      recurringPayments: recurringResult.map(_recurringFromRow).toList(),
      syncedAt: syncedAt,
    );
  }

  FinanceSettingsDto _defaultSettings(DateTime updatedAt) {
    return FinanceSettingsDto(
      monthlyBudget: 0,
      openingBalance: 0,
      savingsBalance: 0,
      roundUpEnabled: true,
      roundUpUnit: 10000,
      budgetAlertEnabled: true,
      budgetAlertThreshold: .8,
      timezone: 'Asia/Ho_Chi_Minh',
      updatedAt: updatedAt,
    );
  }

  FinanceSettingsDto _settingsFromRow(DatabaseResultRow row) {
    return FinanceSettingsDto(
      monthlyBudget: vndNumericToDouble(row[0]),
      openingBalance: vndNumericToDouble(row[1]),
      savingsBalance: vndNumericToDouble(row[2]),
      roundUpEnabled: row[3] as bool,
      roundUpUnit: vndNumericToDouble(row[4]),
      budgetAlertEnabled: row[5] as bool,
      budgetAlertThreshold: row[6] as double,
      lastBudgetAlertMonth: row[7] as String?,
      timezone: row[8] as String,
      updatedAt: row[9] as DateTime,
    );
  }

  FinanceTransactionDto _transactionFromRow(DatabaseResultRow row) {
    return FinanceTransactionDto(
      clientId: row[0] as String,
      amount: vndNumericToDouble(row[1]),
      currency: (row[2] as String).trim(),
      type: row[3] as String,
      category: row[4] as String,
      note: row[5] as String,
      occurredAt: row[6] as DateTime,
      updatedAt: row[7] as DateTime,
      roundUp: vndNumericToDouble(row[8]),
      receiptPath: row[9] as String?,
      recurringSourceClientId: row[10] as String?,
    );
  }

  RecurringPaymentDto _recurringFromRow(DatabaseResultRow row) {
    return RecurringPaymentDto(
      clientId: row[0] as String,
      name: row[1] as String,
      amount: vndNumericToDouble(row[2]),
      currency: (row[3] as String).trim(),
      category: row[4] as String,
      day: row[5] as int,
      enabled: row[6] as bool,
      updatedAt: row[7] as DateTime,
    );
  }
}
