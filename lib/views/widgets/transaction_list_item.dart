import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../models/categories.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../transaction_form_view.dart';

/// 顯示單筆 [Transaction] 的清單項目。
///
/// 點擊會導覽至 [TransactionFormView] 進行編輯；
/// 長按會顯示確認對話框以刪除該筆交易。
/// 收入以綠色標示，支出以紅色標示。
class TransactionListItem extends StatelessWidget {
  /// 建立 [TransactionListItem]。
  const TransactionListItem({super.key, required this.transaction});

  /// 要顯示的交易資料。
  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final icon = kCategoryIcons[transaction.category] ?? Icons.category;
    final color = isIncome ? Colors.green.shade700 : Colors.red.shade700;
    final bgColor = isIncome ? Colors.green.shade50 : Colors.red.shade50;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: bgColor,
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(transaction.category),
      subtitle: transaction.note.isNotEmpty ? Text(transaction.note) : null,
      trailing: Text(
        '${isIncome ? '+' : '-'}NT\$ ${transaction.amount.toStringAsFixed(0)}',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TransactionFormView(transaction: transaction),
        ),
      ),
      onLongPress: () => _confirmDelete(context),
    );
  }

  /// 顯示刪除確認對話框，確認後呼叫 [TransactionViewModel.deleteTransaction]。
  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('刪除交易'),
        content: const Text('確定要刪除這筆交易嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context
                  .read<TransactionViewModel>()
                  .deleteTransaction(transaction.id!);
              Navigator.pop(ctx);
            },
            child: const Text('刪除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}