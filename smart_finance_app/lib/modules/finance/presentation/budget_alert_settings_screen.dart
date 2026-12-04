import 'package:flutter/material.dart';

import '../../../core/data/finance_store.dart';

class BudgetAlertSettingsScreen extends StatefulWidget {
  const BudgetAlertSettingsScreen({super.key, required this.store});

  final FinanceStore store;

  @override
  State<BudgetAlertSettingsScreen> createState() =>
      _BudgetAlertSettingsScreenState();
}

class _BudgetAlertSettingsScreenState extends State<BudgetAlertSettingsScreen> {
  late bool enabled = widget.store.budgetAlertEnabled;
  late double threshold = widget.store.budgetAlertThreshold;
  bool saving = false;

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      await widget.store.setBudgetAlert(enabled: enabled, threshold: threshold);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu cấu hình cảnh báo ngân sách.')),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff8fafc),
    appBar: AppBar(title: const Text('Cảnh báo Ngân sách')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: enabled,
                  onChanged: (value) => setState(() => enabled = value),
                  secondary: const CircleAvatar(
                    backgroundColor: Color(0xffffedd5),
                    child: Icon(
                      Icons.notifications_active_outlined,
                      color: Color(0xffea580c),
                    ),
                  ),
                  title: const Text(
                    'Bật cảnh báo ngân sách',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Nhắc một lần trong tháng khi chi tiêu chạm ngưỡng.',
                  ),
                ),
                const Divider(height: 32),
                Opacity(
                  opacity: enabled ? 1 : .45,
                  child: IgnorePointer(
                    ignoring: !enabled,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Ngưỡng cảnh báo',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              '${(threshold * 100).round()}%',
                              style: const TextStyle(
                                color: Color(0xffea580c),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: threshold,
                          min: .7,
                          max: 1,
                          divisions: 6,
                          label: '${(threshold * 100).round()}%',
                          onChanged: (value) => setState(() {
                            threshold = value;
                          }),
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [Text('70%'), Text('100%')],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: saving || widget.store.isOffline ? null : _save,
          icon: saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('Lưu cấu hình'),
        ),
      ],
    ),
  );
}
