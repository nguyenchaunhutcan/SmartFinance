import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/data/finance_store.dart';
import '../../../core/formatters/vnd_currency.dart';
import '../../../core/profile/account_profile_controller.dart';
import 'transaction_history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.profileController,
    required this.onViewAllTransactions,
  });

  final FinanceStore store;
  final AccountProfileController profileController;
  final VoidCallback onViewAllTransactions;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff7f8fd),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([store.load(), profileController.load()]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          children: [
            // --- 1. Khu vực Lời chào (Greeting Area) ---
            // Sử dụng ListenableBuilder để tự động cập nhật UI khi profile (tên) thay đổi.
            ListenableBuilder(
              listenable: profileController,
              builder: (context, _) {
                final name = profileController.identity?.greetingName;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name == null ? 'Chào bạn,' : 'Chào $name,',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xff0f172a),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Hôm nay mình cùng quản lý tài chính thật tốt nhé!',
                      style: TextStyle(color: Color(0xff475569)),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            // --- 2. Thẻ Tổng Số Dư (Total Balance Card) ---
            // Hiển thị số dư hiện tại và tiền lẻ tích lũy (Round-up) trên nền gradient cực đẹp.
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff0788cc), Color(0xff0869a7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xff0788cc).withValues(alpha: .22),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tổng số dư',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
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
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Divider(color: Colors.white24, height: 1),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.savings_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Tiền lẻ tích lũy (Round-up)',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      Text(
                        '+${formatMoney(store.savingsBalance)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // --- 3. Biểu đồ Chi tiêu Tuần ---
            // Gọi ra widget _WeeklySpendingCard (được định nghĩa ở dưới) để vẽ Line Chart.
            _WeeklySpendingCard(store: store),
            const SizedBox(height: 20),
            // --- 4. Tiến độ Ngân sách ---
            // Gọi ra widget _BudgetProgressCard để hiển thị thanh ngân sách của tháng.
            _BudgetProgressCard(store: store),
            const SizedBox(height: 26),
            // --- 5. Danh sách Giao dịch Gần đây ---
            // Hiển thị tối đa 3 giao dịch mới nhất, nếu trống sẽ hiện thông báo hướng dẫn nhập liệu.
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Giao dịch gần đây',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: onViewAllTransactions,
                  child: const Text('Xem tất cả'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (store.transactions.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 36,
                      color: Color(0xff94a3b8),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Chưa có giao dịch. Nhấn nút + để nhập dữ liệu đầu tiên.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...store.transactions
                  .take(3)
                  .map(
                    (transaction) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TransactionTile(transaction: transaction),
                    ),
                  ),
          ],
        ),
      ),
    ),
  );
}

// Widget con: Hiển thị Biểu đồ dạng đường (Line Chart) mô tả chi tiêu trong 7 ngày qua.
// Sử dụng package fl_chart để vẽ đồ thị.
class _WeeklySpendingCard extends StatelessWidget {
  const _WeeklySpendingCard({required this.store});

  final FinanceStore store;

  @override
  Widget build(BuildContext context) {
    // 1. Lấy dữ liệu chi tiêu 7 ngày qua từ store, chuyển từ dạng Map sang List để vẽ.
    final entries = store.last7Days.entries.toList();
    // 2. Tìm ra ngày có mức chi tiêu cao nhất (maximum) để thiết lập trục Y của biểu đồ.
    final maximum = entries.fold<double>(0, (max, item) {
      return item.value > max ? item.value : max;
    });
    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(20, 20, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withValues(alpha: .06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phân tích chi tiêu tuần',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,
                // Trục Y lớn nhất bằng giá trị maximum * 1.2 (cộng thêm 20% khoảng trống phía trên)
                maxY: maximum <= 0 ? 1 : maximum * 1.2,
                // Ẩn các đường lưới (grid) và viền (border) để biểu đồ trông gọn gàng, hiện đại.
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= entries.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('${entries[index].key}'),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    // Biến đổi danh sách entries thành các điểm (FlSpot) trên tọa độ (X, Y).
                    spots: [
                      for (var i = 0; i < entries.length; i++)
                        FlSpot(i.toDouble(), entries[i].value),
                    ],
                    // isCurved: Làm mềm (bo tròn) đường vẽ thay vì gấp khúc gắt gao.
                    isCurved: true,
                    color: const Color(0xff0284c7),
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                    // Tô màu nền dưới đường vẽ bằng Gradient.
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xff38bdf8).withValues(alpha: .32),
                          const Color(0xffe0f2fe).withValues(alpha: .04),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget con: Hiển thị Thẻ Tiến độ Ngân sách (Budget Progress) của tháng.
class _BudgetProgressCard extends StatelessWidget {
  const _BudgetProgressCard({required this.store});

  final FinanceStore store;

  @override
  Widget build(BuildContext context) {
    // Tỷ lệ phần trăm ngân sách đã tiêu (Ví dụ: 0.8 = 80%).
    final ratio = store.budgetRatio;
    // Số tiền còn lại = Tổng ngân sách - Đã tiêu. Dùng clamp(0, infinity) để không bị âm.
    final remaining = (store.monthlyBudget - store.expense).clamp(
      0,
      double.infinity,
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ngân sách tháng này',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                store.monthlyBudget <= 0
                    ? 'Chưa đặt'
                    : '${(ratio * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color: ratio >= store.budgetAlertThreshold
                      ? const Color(0xfff97316)
                      : const Color(0xff0f766e),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // --- Thanh Tiến độ (Progress Bar) ---
          LinearProgressIndicator(
            value: ratio.clamp(0, 1), // Giá trị từ 0.0 đến 1.0
            minHeight: 12,
            borderRadius: BorderRadius.circular(12),
            backgroundColor: const Color(0xffdbeafe), // Màu nền mờ
            // Đổi màu thanh tiến độ sang Cam nếu vượt quá ngưỡng cảnh báo (vd: > 80%).
            color: ratio >= store.budgetAlertThreshold
                ? const Color(0xffffa64d)
                : const Color(0xff14b8a6),
          ),
          const SizedBox(height: 10),
          Text(
            store.monthlyBudget <= 0
                ? 'Mở tab Budget để thiết lập ngân sách.'
                : 'Còn ${formatMoney(remaining)} trong ngân sách tháng.',
            style: const TextStyle(color: Color(0xff475569)),
          ),
        ],
      ),
    );
  }
}
