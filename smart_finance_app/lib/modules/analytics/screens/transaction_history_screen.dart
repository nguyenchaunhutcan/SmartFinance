import 'package:flutter/material.dart';

import '../../../core/data/finance_store.dart';
import '../../../core/formatters/vnd_currency.dart';

// --- Màn hình Lịch sử Giao dịch ---
// Hiển thị danh sách tất cả các giao dịch đã nhập. Cho phép xem ảnh hóa đơn và xóa giao dịch.
class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key, required this.store});

  final FinanceStore store;

  // Hàm này được gọi khi người dùng bấm vào một giao dịch có đính kèm ảnh hóa đơn.
  // Nó sẽ mở một hộp thoại (Dialog) để hiển thị ảnh tải về từ server.
  Future<void> _showReceipt(
    BuildContext context,
    FinanceTransaction transaction,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ảnh hóa đơn'),
        content: FutureBuilder(
          future: store.receiptFor(transaction.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                width: 240,
                height: 240,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final file = snapshot.data;
            if (snapshot.hasError || file == null) {
              return const Text(
                'Ảnh này chưa được tải về thiết bị. Hãy kết nối mạng và thử lại.',
              );
            }
            return Image.file(file, fit: BoxFit.contain);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Giao dịch của tôi')),
      body: store.transactions.isEmpty
          ? const Center(child: Text('Chưa có giao dịch nào.'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 28),
              itemCount: store.transactions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final transaction = store.transactions[index];
                // Dismissible cho phép người dùng vuốt (swipe) để xóa giao dịch.
                return Dismissible(
                  key: ValueKey(transaction.id),
                  direction: store.isOffline
                      ? DismissDirection.none
                      : DismissDirection.endToStart,
                  confirmDismiss: (_) => showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Xóa giao dịch?'),
                      content: const Text(
                        'Số dư và tiền làm tròn liên quan sẽ được cập nhật lại.',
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
                  ),
                  onDismissed: (_) => store.deleteTransaction(transaction.id),
                  background: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                    ),
                  ),
                  child: Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: Colors.blueGrey.shade50),
                    ),
                    child: ListTile(
                      // Nếu giao dịch có imagePath (có ảnh), bấm vào sẽ gọi _showReceipt.
                      onTap: transaction.imagePath == null
                          ? null
                          : () => _showReceipt(context, transaction),
                      leading: CircleAvatar(
                        backgroundColor: transaction.type == 'INCOME'
                            ? const Color(0xffdcfce7)
                            : const Color(0xffffedd5),
                        foregroundColor: transaction.type == 'INCOME'
                            ? const Color(0xff15803d)
                            : const Color(0xffc2410c),
                        child: Icon(
                          transaction.type == 'INCOME'
                              ? Icons.south_west
                              : Icons.north_east,
                        ),
                      ),
                      title: Text(
                        transaction.note.isEmpty
                            ? transaction.category
                            : transaction.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${transaction.category} • '
                        '${transaction.occurredAt.day}/${transaction.occurredAt.month}/${transaction.occurredAt.year}'
                        '${transaction.roundUp > 0 ? ' • Hũ vàng ${formatMoney(transaction.roundUp)}' : ''}',
                      ),
                      trailing: Text(
                        '${transaction.type == 'INCOME' ? '+' : '-'}${formatMoney(transaction.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: transaction.type == 'INCOME'
                              ? const Color(0xff15803d)
                              : const Color(0xffb91c1c),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    ),
  );
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final FinanceTransaction transaction;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xffdbeafe)),
    ),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: transaction.type == 'INCOME'
              ? const Color(0xffdcfce7)
              : const Color(0xffffedd5),
          child: Icon(
            transaction.type == 'INCOME'
                ? Icons.trending_up
                : Icons.receipt_long_outlined,
            color: transaction.type == 'INCOME'
                ? const Color(0xff15803d)
                : const Color(0xffc2410c),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.note.isEmpty
                    ? transaction.category
                    : transaction.note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                transaction.category,
                style: const TextStyle(fontSize: 12, color: Color(0xff64748b)),
              ),
            ],
          ),
        ),
        Text(
          '${transaction.type == 'INCOME' ? '+' : '-'}${formatMoney(transaction.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: transaction.type == 'INCOME'
                ? const Color(0xff047857)
                : const Color(0xffb91c1c),
          ),
        ),
      ],
    ),
  );
}
