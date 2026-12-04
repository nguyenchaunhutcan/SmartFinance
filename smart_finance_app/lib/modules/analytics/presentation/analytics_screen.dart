import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/data/finance_store.dart';
import '../../../core/formatters/vnd_currency.dart';

// --- Màn hình Phân tích & Báo cáo (Analytics) ---
// Màn hình này chịu trách nhiệm hiển thị các biểu đồ thống kê (Dòng tiền, Chi tiêu theo danh mục)
// theo các mốc thời gian khác nhau (Hôm nay, Tuần, Tháng, Quý, Năm, Tùy chọn).
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key, required this.store});

  final FinanceStore store;

  String _getFilterLabel(TimeFilter filter) {
    switch (filter) {
      case TimeFilter.day:
        return 'Hôm nay';
      case TimeFilter.week:
        return 'Tuần này';
      case TimeFilter.month:
        return 'Tháng này';
      case TimeFilter.quarter:
        return 'Quý này';
      case TimeFilter.year:
        return 'Năm nay';
      case TimeFilter.custom:
        return 'Tùy chọn';
      case TimeFilter.all:
        return 'Tất cả';
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  String get _customRangeLabel =>
      '${_formatDate(store.customAnalyticsStart!)} → '
      '${_formatDate(store.customAnalyticsEnd!)}';

  // Hàm mở hộp thoại (Dialog) chọn khoảng thời gian tùy chỉnh (Custom Range).
  // Sử dụng showDateRangePicker tích hợp sẵn của Flutter.
  Future<void> _openCustomRangePicker(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final monthStart = DateTime(today.year, today.month);
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: DateTimeRange(
        start: store.customAnalyticsStart ?? monthStart,
        end: store.customAnalyticsEnd ?? today,
      ),
      helpText: 'Chọn khoảng ngày',
      cancelText: 'Hủy',
      confirmText: 'Áp dụng',
      saveText: 'Áp dụng',
    );
    if (selected != null) {
      store.setCustomAnalyticsRange(selected.start, selected.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f8fd),
      appBar: AppBar(
        backgroundColor: const Color(0xfff7f8fd),
        title: const Text(
          'Phân tích & Báo cáo',
          style: TextStyle(
            color: Color(0xff0f766e),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final hasCustomRange =
              store.analyticsFilter == TimeFilter.custom &&
              store.customAnalyticsStart != null &&
              store.customAnalyticsEnd != null;
          final emptyCustomRange =
              hasCustomRange && store.analyticsTransactions.isEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                // --- Thanh cuộn ngang chứa các nút Filter (Bộ lọc thời gian) ---
                child: Row(
                  children: TimeFilter.values
                      .where((filter) => filter != TimeFilter.all)
                      .map((filter) {
                        final isSelected = store.analyticsFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_getFilterLabel(filter)),
                            selected: isSelected,
                            onSelected: (selected) async {
                              if (!selected) return;
                              if (filter == TimeFilter.custom) {
                                await _openCustomRangePicker(context);
                              } else {
                                store.setAnalyticsFilter(filter);
                              }
                            },
                            selectedColor: const Color(0xff0d9488),
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xff64748b),
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.transparent
                                    : const Color(0xffe2e8f0),
                              ),
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),
              ),
              if (hasCustomRange) ...[
                const SizedBox(height: 10),
                _RangeBadge(label: _customRangeLabel),
              ],
              if (emptyCustomRange) ...[
                const SizedBox(height: 16),
                // Hiển thị thông báo nếu khoảng thời gian tùy chỉnh không có giao dịch nào.
                _CustomRangeEmptyCard(
                  message:
                      'Không có giao dịch từ '
                      '${_formatDate(store.customAnalyticsStart!)} đến '
                      '${_formatDate(store.customAnalyticsEnd!)}.',
                  onChooseAgain: () => _openCustomRangePicker(context),
                ),
                const SizedBox(height: 16),
                _CashFlowCard(store: store),
              ] else ...[
                const SizedBox(height: 10),
                _MonthComparisonCard(store: store),
                const SizedBox(height: 16),
                _CategoryCard(store: store),
                const SizedBox(height: 16),
                _CashFlowCard(store: store),
                const SizedBox(height: 16),
                _SpendingTrendCard(store: store),
                const SizedBox(height: 16),
                _HealthCard(store: store),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.store});

  final FinanceStore store;

  static const colors = [
    Color(0xff8b5cf6),
    Color(0xff2dd4bf),
    Color(0xffffb45c),
    Color(0xff38bdf8),
    Color(0xfff472b6),
    Color(0xff94a3b8),
  ];

  @override
  Widget build(BuildContext context) {
    final categories = store.analyticsCategoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = categories.fold<double>(0, (sum, item) => sum + item.value);
    return _Panel(
      title: 'Chi tiêu theo danh mục',
      child: categories.isEmpty
          ? const _EmptyAnalytics(
              message: 'Nhập giao dịch chi để xem biểu đồ danh mục.',
            )
          : Column(
              children: [
                SizedBox(
                  height: 190,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          centerSpaceRadius: 58,
                          sectionsSpace: 3,
                          sections: [
                            for (var i = 0; i < categories.length; i++)
                              PieChartSectionData(
                                value: categories[i].value,
                                color: colors[i % colors.length],
                                radius: 35,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Tổng chi',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xff64748b),
                            ),
                          ),
                          Text(
                            formatMoney(total),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < categories.length; i++)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: colors[i % colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${categories[i].key} '
                            '${(categories[i].value / total * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({required this.store});

  final FinanceStore store;

  @override
  Widget build(BuildContext context) => _Panel(
    title: 'Dòng tiền',
    child: Row(
      children: [
        Expanded(
          child: _MetricBox(
            label: 'Thu nhập',
            value: store.analyticsIncome,
            color: const Color(0xff0f766e),
            background: const Color(0xffccfbf1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              _MetricBox(
                label: 'Chi tiêu',
                value: store.analyticsExpense,
                color: const Color(0xffb91c1c),
                background: const Color(0xffffe4e6),
              ),
              const SizedBox(height: 10),
              _MetricBox(
                label: 'Hũ vàng hiện tại',
                value: store.savingsBalance,
                color: const Color(0xff6d28d9),
                background: const Color(0xffede9fe),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SpendingTrendCard extends StatelessWidget {
  const _SpendingTrendCard({required this.store});

  final FinanceStore store;

  @override
  Widget build(BuildContext context) {
    final entries = store.analyticsSpendingTrend.entries.toList();
    final labelStep = entries.length <= 7 ? 1 : (entries.length / 6).ceil();
    final maxValue = entries.fold<double>(0, (max, item) {
      return item.value > max ? item.value : max;
    });
    return _Panel(
      title: 'Biến động chi tiêu',
      child: SizedBox(
        height: 190,
        child: BarChart(
          BarChartData(
            maxY: maxValue <= 0 ? 1 : maxValue * 1.2,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(enabled: true),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, _) {
                    final index = value.toInt();
                    if (index < 0 || index >= entries.length) {
                      return const SizedBox.shrink();
                    }
                    if (index != entries.length - 1 && index % labelStep != 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(entries[index].key),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < entries.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: entries[i].value,
                      width: 17,
                      color: const Color(0xff0d9488),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RangeBadge extends StatelessWidget {
  const _RangeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xffccfbf1),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.date_range_outlined,
          size: 18,
          color: Color(0xff0f766e),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xff0f766e),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _CustomRangeEmptyCard extends StatelessWidget {
  const _CustomRangeEmptyCard({
    required this.message,
    required this.onChooseAgain,
  });

  final String message;
  final VoidCallback onChooseAgain;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xfff0fdfa),
      border: Border.all(color: const Color(0xff99f6e4)),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.event_busy_outlined,
          color: Color(0xff0f766e),
          size: 32,
        ),
        const SizedBox(height: 10),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onChooseAgain,
          icon: const Icon(Icons.date_range_outlined),
          label: const Text('Chọn khoảng khác'),
        ),
      ],
    ),
  );
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.store});

  final FinanceStore store;

  @override
  Widget build(BuildContext context) {
    final score = store.financialScore;
    final label = score >= 800
        ? 'Rất tốt'
        : score >= 600
        ? 'Tốt'
        : score >= 400
        ? 'Trung bình'
        : 'Cần cải thiện';
    return _Panel(
      title: 'Sức khỏe tài chính',
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: score / 1000,
                  strokeWidth: 8,
                  color: const Color(0xff0284c7),
                  backgroundColor: const Color(0xffe0f2fe),
                ),
                Center(
                  child: Text(
                    '$score',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Điểm tham khảo 0–1000',
                  style: TextStyle(
                    color: Color(0xff0369a1),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Chỉ số nội bộ được tính từ ngân sách, dòng tiền và thói quen ghi nhận giao dịch; không phải điểm của ngân hàng.',
                  style: TextStyle(color: Color(0xff64748b), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: Colors.blueGrey.withValues(alpha: .05),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final double value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 12)),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatMoney(value),
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class _MonthComparisonCard extends StatefulWidget {
  const _MonthComparisonCard({required this.store});

  final FinanceStore store;

  @override
  State<_MonthComparisonCard> createState() => _MonthComparisonCardState();
}

class _MonthComparisonCardState extends State<_MonthComparisonCard> {
  static const _currentColor = Color(0xff0284c7);
  static const _selectedColor = Color(0xff0d9488);
  static const _idleColor = Color(0xffe2e8f0);

  /// Index into the month list, or null before the first build resolves it to
  /// the month right before the current one.
  int? _selectedIndex;

  int _resolveSelectedIndex(int monthCount) {
    final fallback = monthCount >= 2 ? monthCount - 2 : 0;
    final index = _selectedIndex;
    if (index == null || index < 0 || index >= monthCount) return fallback;
    return index;
  }

  Future<void> _pickMonth(
    List<({String label, double expense})> months,
    int selectedIndex,
  ) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Chọn tháng để so sánh'),
        children: [
          for (var i = 0; i < months.length; i++)
            ListTile(
              title: Text(months[i].label),
              subtitle: Text(formatMoney(months[i].expense)),
              trailing: i == selectedIndex
                  ? const Icon(Icons.check, color: _selectedColor)
                  : null,
              onTap: () => Navigator.pop(dialogContext, i),
            ),
        ],
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedIndex = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final months = widget.store.last6MonthsExpense();
    if (months.isEmpty) {
      return const _Panel(
        title: 'So sánh chi tiêu',
        child: _EmptyAnalytics(message: 'Chưa có dữ liệu để so sánh.'),
      );
    }

    final currentIndex = months.length - 1;
    final selectedIndex = _resolveSelectedIndex(months.length);
    final current = months[currentIndex];
    final selected = months[selectedIndex];
    final maxValue = months.fold<double>(
      0,
      (max, item) => item.expense > max ? item.expense : max,
    );

    return _Panel(
      title: 'So sánh chi tiêu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '6 tháng gần nhất, chạm vào cột để chọn tháng so sánh',
            style: TextStyle(fontSize: 12, color: Color(0xff64748b)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                maxY: maxValue <= 0 ? 1 : maxValue * 1.2,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xff334155),
                    getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                      '${months[group.x].label}\n${formatMoney(rod.toY)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  touchCallback: (event, response) {
                    if (!event.isInterestedForInteractions) return;
                    final index = response?.spot?.touchedBarGroupIndex;
                    if (index == null || index == currentIndex) return;
                    setState(() => _selectedIndex = index);
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index < 0 || index >= months.length) {
                          return const SizedBox.shrink();
                        }
                        final isHighlighted =
                            index == currentIndex || index == selectedIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            months[index].label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isHighlighted
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isHighlighted
                                  ? const Color(0xff334155)
                                  : const Color(0xff94a3b8),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < months.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: months[i].expense,
                          width: 18,
                          color: i == currentIndex
                              ? _currentColor
                              : i == selectedIndex
                              ? _selectedColor
                              : _idleColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ComparisonTile(
                  label: 'Tháng này (${current.label})',
                  value: formatMoney(current.expense),
                  background: const Color(0xffe0f2fe),
                  foreground: const Color(0xff075985),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _pickMonth(months, selectedIndex),
                  child: _ComparisonTile(
                    label: 'So sánh với',
                    value: selected.label,
                    background: const Color(0xfff0fdfa),
                    foreground: const Color(0xff0f766e),
                    border: const Color(0xff99f6e4),
                    trailing: const Icon(
                      Icons.expand_more,
                      size: 18,
                      color: Color(0xff0f766e),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ChangeBanner(
            currentExpense: current.expense,
            baselineExpense: selected.expense,
            baselineLabel: selected.label,
          ),
        ],
      ),
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  const _ComparisonTile({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    this.border,
    this.trailing,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final Color? border;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(16),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xff64748b)),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ],
    ),
  );
}

class _ChangeBanner extends StatelessWidget {
  const _ChangeBanner({
    required this.currentExpense,
    required this.baselineExpense,
    required this.baselineLabel,
  });

  final double currentExpense;
  final double baselineExpense;
  final String baselineLabel;

  @override
  Widget build(BuildContext context) {
    if (baselineExpense <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xfff1f5f9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'Tháng $baselineLabel chưa có chi tiêu nên không tính được mức thay đổi.',
          style: const TextStyle(color: Color(0xff64748b), height: 1.35),
        ),
      );
    }

    final change = (currentExpense - baselineExpense) / baselineExpense * 100;
    final isIncreased = change > 0;
    final color = isIncreased
        ? const Color(0xffb91c1c)
        : const Color(0xff0f766e);
    final background = isIncreased
        ? const Color(0xffffe4e6)
        : const Color(0xffccfbf1);
    final verb = isIncreased
        ? 'Tăng'
        : change < 0
        ? 'Giảm'
        : 'Không đổi';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            isIncreased
                ? Icons.trending_up
                : change < 0
                ? Icons.trending_down
                : Icons.trending_flat,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$verb ${change.abs().toStringAsFixed(1)}% so với $baselineLabel',
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyAnalytics extends StatelessWidget {
  const _EmptyAnalytics({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xff64748b)),
      ),
    ),
  );
}
