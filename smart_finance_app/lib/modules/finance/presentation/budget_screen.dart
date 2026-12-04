import 'package:flutter/material.dart';

import '../../../core/data/finance_store.dart';
import '../../../core/formatters/vnd_currency.dart';
import 'recurring_payments_screen.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key, required this.store});

  final FinanceStore store;

  Future<void> _openSettings(BuildContext context) async {
    var balanceValue = store.openingBalance == 0
        ? ''
        : formatVndInput(store.openingBalance);
    var budgetValue = store.monthlyBudget == 0
        ? ''
        : formatVndInput(store.monthlyBudget);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thiết lập Ví & Ngân sách'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: balanceValue,
              onChanged: (value) => balanceValue = value,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndCurrencyInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Số dư ban đầu',
                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                suffixText: 'đ',
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: budgetValue,
              onChanged: (value) => budgetValue = value,
              keyboardType: TextInputType.number,
              inputFormatters: const [VndCurrencyInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Ngân sách chi mỗi tháng',
                prefixIcon: Icon(Icons.pie_chart_outline),
                suffixText: 'đ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              await store.setSettings(
                balance: parseVndInput(balanceValue) ?? 0,
                budget: parseVndInput(budgetValue) ?? 0,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roundUpHistory = store.transactions
        .where((transaction) => transaction.roundUp > 0)
        .take(5)
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fd),
      appBar: AppBar(
        backgroundColor: const Color(0xfff7f8fd),
        title: const Text(
          'Ví & Hũ vàng',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Thiết lập số dư và ngân sách',
            onPressed: store.isOffline ? null : () => _openSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff3cc4b7), Color(0xff0f766e)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xff0f766e).withValues(alpha: .22),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ví Chi Tiêu Hằng Ngày',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatMoney(store.balance),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.wallet_outlined, color: Colors.white),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Icon(Icons.keyboard_arrow_down, color: Color(0xffcbd5e1)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff9b76ec), Color(0xff6d44c5)],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quỹ Tiết Kiệm (Hũ vàng)',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatMoney(store.savingsBalance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.savings_outlined, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xff0f766e)),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Tiết kiệm tự động\n(Round-up)',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: store.roundUpEnabled,
                      onChanged: store.isOffline
                          ? null
                          : (value) => store.setSettings(roundUp: value),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tự động làm tròn khoản chi và chuyển phần tiền lẻ vào Hũ vàng.',
                  style: TextStyle(color: Color(0xff475569), height: 1.4),
                ),
                if (store.roundUpEnabled) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'MỨC ĐỘ LÀM TRÒN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xff475569),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final unit in const [10000, 50000, 100000])
                        ChoiceChip(
                          label: Text('Làm tròn ${formatMoney(unit)}'),
                          selected: store.roundUpUnit == unit,
                          onSelected: store.isOffline
                              ? null
                              : (_) => store.setSettings(unit: unit),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            leading: const CircleAvatar(
              backgroundColor: Color(0xffe0f2fe),
              child: Icon(Icons.event_repeat, color: Color(0xff0369a1)),
            ),
            title: const Text(
              'Hóa đơn định kỳ',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${store.recurringPayments.length} lịch đã thiết lập',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RecurringPaymentsScreen(store: store),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Lịch sử làm tròn gần đây',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (roundUpHistory.isEmpty)
            const Text(
              'Chưa có giao dịch làm tròn nào.',
              style: TextStyle(color: Color(0xff64748b)),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < roundUpHistory.length;
                    index++
                  ) ...[
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xffede9fe),
                        child: Icon(
                          Icons.savings_outlined,
                          color: Color(0xff7c3aed),
                        ),
                      ),
                      title: Text(
                        roundUpHistory[index].note.isEmpty
                            ? roundUpHistory[index].category
                            : roundUpHistory[index].note,
                      ),
                      subtitle: const Text('Chuyển từ Ví Chi Tiêu'),
                      trailing: Text(
                        '+${formatMoney(roundUpHistory[index].roundUp)}',
                        style: const TextStyle(
                          color: Color(0xff047857),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (index < roundUpHistory.length - 1)
                      const Divider(height: 1, indent: 72),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
