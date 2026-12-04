import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/data/finance_store.dart';
import '../../../core/formatters/vnd_currency.dart';

// --- Màn hình Thêm Giao dịch ---
// Cho phép người dùng nhập tay một giao dịch mới (Thu/Chi), chọn danh mục, ngày tháng.
// Đồng thời cho phép đính kèm ảnh hóa đơn nếu có truyền vào qua biến imageFile.
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.imageFile, required this.store});
  final File? imageFile;
  final FinanceStore store;
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final amount = TextEditingController(), note = TextEditingController();
  String category = 'Ăn uống', type = 'EXPENSE';
  bool saving = false;
  late DateTime occurredAt;

  @override
  void initState() {
    super.initState();
    occurredAt = DateUtils.dateOnly(widget.store.now);
  }

  String get occurredAtLabel =>
      '${occurredAt.day.toString().padLeft(2, '0')}/'
      '${occurredAt.month.toString().padLeft(2, '0')}/${occurredAt.year}';

  // --- Chọn ngày giao dịch ---
  // Sử dụng DatePicker của Flutter để người dùng không chọn ngày trong tương lai.
  Future<void> pickDate() async {
    final today = DateUtils.dateOnly(widget.store.now);
    final picked = await showDatePicker(
      context: context,
      initialDate: occurredAt,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Chọn ngày giao dịch',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
    );
    if (picked != null) setState(() => occurredAt = picked);
  }

  static const categories = [
    'Ăn uống',
    'Di chuyển',
    'Mua sắm',
    'Giải trí',
    'Hóa đơn',
    'Sức khỏe',
    'Giáo dục',
    'Lương',
    'Khác',
  ];
  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  /// The chosen day carries the current time of day so that several
  /// transactions backdated to the same day stay distinguishable.
  DateTime get resolvedOccurredAt {
    final now = widget.store.now;
    return DateTime(
      occurredAt.year,
      occurredAt.month,
      occurredAt.day,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
      now.microsecond,
    );
  }

  Future<void> save() async {
    final value = parseVndInput(amount.text);
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ.')),
      );
      return;
    }
    setState(() => saving = true);
    try {
      await widget.store.addTransaction(
        amount: value,
        category: category,
        note: note.text.trim(),
        type: type,
        imagePath: widget.imageFile?.path,
        date: resolvedOccurredAt,
      );
      if (!mounted) return;

      final alert = await widget.store.takePendingBudgetAlert();
      if (alert != null) {
        if (!mounted) return;
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Cảnh báo vượt ngân sách'),
            content: Text(
              'Chi tiêu tháng này đã vượt ${alert.percentage}% so với ngân sách '
              '(${(alert.expense / 1000000).toStringAsFixed(1)}M / ${(alert.budget / 1000000).toStringAsFixed(1)}M).',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ],
          ),
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Thêm giao dịch')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.imageFile != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              widget.imageFile!,
              height: 220,
              fit: BoxFit.cover,
            ),
          ),
        if (widget.imageFile != null) const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'EXPENSE',
              label: Text('Khoản chi'),
              icon: Icon(Icons.north_east),
            ),
            ButtonSegment(
              value: 'INCOME',
              label: Text('Khoản thu'),
              icon: Icon(Icons.south_west),
            ),
          ],
          selected: {type},
          onSelectionChanged: (v) => setState(() => type = v.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: amount,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: const [VndCurrencyInputFormatter()],
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            labelText: 'Số tiền',
            suffixText: 'đ',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Ngày giao dịch',
            border: OutlineInputBorder(),
          ),
          child: InkWell(
            onTap: pickDate,
            child: Row(
              children: [
                const Icon(Icons.event_outlined, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    occurredAtLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(onPressed: pickDate, child: const Text('Đổi ngày')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Danh mục một chạm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: categories
              .map(
                (e) => ChoiceChip(
                  label: Text(e),
                  selected: category == e,
                  onSelected: (_) => setState(() => category = e),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: note,
          hintLocales: const [Locale('vi', 'VN')],
          decoration: const InputDecoration(
            labelText: 'Ghi chú (không bắt buộc)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: saving || widget.store.isOffline ? null : save,
          icon: saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save),
          label: const Text('Lưu giao dịch'),
        ),
      ],
    ),
  );
}
