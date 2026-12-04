import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/finance_store.dart';
import '../../../core/formatters/vnd_currency.dart';

class RecurringPaymentsScreen extends StatelessWidget {
  const RecurringPaymentsScreen({super.key, required this.store});

  final FinanceStore store;

  Future<void> _openEditor(
    BuildContext context, {
    RecurringPayment? payment,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xfff8fafc),
      builder: (sheetContext) =>
          _RecurringPaymentEditorSheet(store: store, payment: payment),
    );
  }

  Future<void> _delete(BuildContext context, RecurringPayment payment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa khoản định kỳ?'),
        content: Text(
          'Lịch “${payment.name}” sẽ ngừng áp dụng từ những tháng sau. '
          'Giao dịch đã tạo trước đó vẫn được giữ lại.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) await store.removeRecurring(payment.id);
  }

  DateTime _nextDue(RecurringPayment payment) {
    final now = DateTime.now();
    final thisMonth = _scheduledDate(now.year, now.month, payment.day);
    if (!thisMonth.isBefore(DateTime(now.year, now.month, now.day))) {
      return thisMonth;
    }
    return _scheduledDate(now.year, now.month + 1, payment.day);
  }

  DateTime _scheduledDate(int year, int month, int day) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > lastDay ? lastDay : day);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final enabledTotal = store.recurringPayments
          .where((item) => item.enabled)
          .fold<double>(0, (sum, item) => sum + item.amount);
      final history = store.transactions
          .where((transaction) => transaction.id.startsWith('rec_'))
          .take(5)
          .toList();
      return Scaffold(
        backgroundColor: const Color(0xfff8fafc),
        appBar: AppBar(
          title: const Text(
            'Hóa đơn định kỳ',
            style: TextStyle(
              color: Color(0xff0f766e),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: store.isOffline ? null : () => _openEditor(context),
          backgroundColor: const Color(0xff0f766e),
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            const Text('Tổng chi cố định tháng này'),
            const SizedBox(height: 4),
            Text(
              formatMoney(enabledTotal),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 22),
            if (store.recurringPayments.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.event_repeat_outlined,
                      size: 42,
                      color: Color(0xff94a3b8),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Chưa có hóa đơn định kỳ. Nhấn + để tạo lịch đầu tiên.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...store.recurringPayments.map((payment) {
                final next = _nextDue(payment);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                    onTap: store.isOffline
                        ? null
                        : () => _openEditor(context, payment: payment),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xffdbeafe),
                      child: const Icon(
                        Icons.autorenew,
                        color: Color(0xff2563eb),
                      ),
                    ),
                    title: Text(
                      payment.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${formatMoney(payment.amount)} • Kỳ tiếp: '
                      '${next.day}/${next.month}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch.adaptive(
                          value: payment.enabled,
                          onChanged: store.isOffline
                              ? null
                              : (_) => store.toggleRecurring(payment.id),
                        ),
                        PopupMenuButton<String>(
                          enabled: !store.isOffline,
                          onSelected: (value) {
                            if (value == 'edit') {
                              _openEditor(context, payment: payment);
                            } else {
                              _delete(context, payment);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Sửa')),
                            PopupMenuItem(value: 'delete', child: Text('Xóa')),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            if (history.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                'Lịch sử trừ tiền tự động',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ...history.map(
                (transaction) => Card(
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Icons.verified_outlined),
                    title: Text(transaction.note),
                    subtitle: Text(
                      '${transaction.occurredAt.day}/${transaction.occurredAt.month}/${transaction.occurredAt.year}',
                    ),
                    trailing: const Chip(label: Text('Đã ghi nhận')),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _RecurringPaymentEditorSheet extends StatefulWidget {
  const _RecurringPaymentEditorSheet({required this.store, this.payment});

  final FinanceStore store;
  final RecurringPayment? payment;

  @override
  State<_RecurringPaymentEditorSheet> createState() =>
      _RecurringPaymentEditorSheetState();
}

class _RecurringPaymentEditorSheetState
    extends State<_RecurringPaymentEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _categoryController;
  late final TextEditingController _dayController;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final payment = widget.payment;
    _nameController = TextEditingController(text: payment?.name ?? '');
    _amountController = TextEditingController(
      text: payment == null ? '' : formatVndInput(payment.amount),
    );
    _categoryController = TextEditingController(
      text: payment?.category ?? 'Định kỳ',
    );
    _dayController = TextEditingController(
      text: '${payment?.day ?? DateTime.now().day}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên khoản chi.';
    }
    return null;
  }

  String? _validateAmount(String? value) {
    final amount = parseVndInput(value ?? '');
    if (amount == null || amount <= 0) {
      return 'Số tiền phải lớn hơn 0.';
    }
    return null;
  }

  String? _validateDay(String? value) {
    final day = int.tryParse(value ?? '');
    if (day == null || day < 1 || day > 31) {
      return 'Ngày trừ phải từ 1 đến 31.';
    }
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _saveError = null);
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final amount = parseVndInput(_amountController.text)!;
    final category = _categoryController.text.trim().isEmpty
        ? 'Định kỳ'
        : _categoryController.text.trim();
    final day = int.parse(_dayController.text);

    setState(() => _saving = true);
    try {
      final payment = widget.payment;
      if (payment == null) {
        await widget.store.addRecurring(name, amount, category, day);
      } else {
        await widget.store.updateRecurring(
          payment.copyWith(
            name: name,
            amount: amount,
            category: category,
            day: day,
          ),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = 'Không thể lưu hóa đơn. Vui lòng thử lại.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.payment == null
                          ? 'Thêm hóa đơn định kỳ'
                          : 'Sửa hóa đơn định kỳ',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('recurringNameField'),
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.sentences,
                      autocorrect: true,
                      enableSuggestions: true,
                      textInputAction: TextInputAction.next,
                      validator: _validateName,
                      decoration: const InputDecoration(
                        labelText: 'Tên khoản chi',
                        prefixIcon: Icon(Icons.receipt_long_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('recurringAmountField'),
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: const [VndCurrencyInputFormatter()],
                      validator: _validateAmount,
                      decoration: const InputDecoration(
                        labelText: 'Số tiền',
                        suffixText: 'đ',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('recurringCategoryField'),
                      controller: _categoryController,
                      textCapitalization: TextCapitalization.sentences,
                      autocorrect: true,
                      enableSuggestions: true,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Danh mục',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('recurringDayField'),
                      controller: _dayController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      validator: _validateDay,
                      onFieldSubmitted: (_) => _saving ? null : _save(),
                      decoration: const InputDecoration(
                        labelText: 'Ngày trừ (1–31)',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    if (_saveError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _saveError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text('Hủy'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Lưu'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
