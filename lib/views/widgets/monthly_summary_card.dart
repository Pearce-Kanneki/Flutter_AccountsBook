import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/transaction_viewmodel.dart';

/// 顯示當月收支摘要的卡片，包含月份切換控制項。
///
/// 從 [TransactionViewModel] 讀取 [TransactionViewModel.selectedMonth]、
/// [TransactionViewModel.monthlyIncome]、[TransactionViewModel.monthlyExpense]
/// 及 [TransactionViewModel.balance]，並以三欄並排方式呈現。
class MonthlySummaryCard extends StatelessWidget {
  /// 建立 [MonthlySummaryCard]。
  const MonthlySummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionViewModel>();
    final month = vm.selectedMonth;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Month navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: vm.previousMonth,
                ),
                Text(
                  '${month.year}年${month.month}月',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: vm.nextMonth,
                ),
              ],
            ),
            const Divider(),
            // Summary row
            Row(
              children: [
                _SummaryItem(
                  label: '收入',
                  amount: vm.monthlyIncome,
                  color: Colors.green.shade700,
                ),
                _SummaryItem(
                  label: '支出',
                  amount: vm.monthlyExpense,
                  color: Colors.red.shade700,
                ),
                _SummaryItem(
                  label: '結餘',
                  amount: vm.balance,
                  color: vm.balance >= 0
                      ? Colors.blue.shade700
                      : Colors.orange.shade700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 顯示單一摘要數字（標籤 + 金額）的欄位元件。
///
/// 在 [MonthlySummaryCard] 的水平列中使用，以 [Expanded] 均分寬度。
class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  /// 顯示於金額上方的標籤文字（例如「收入」、「支出」、「結餘」）。
  final String label;

  /// 要顯示的金額，以新台幣整數呈現。
  final double amount;

  /// 金額文字的顏色。
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            'NT\$ ${amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}