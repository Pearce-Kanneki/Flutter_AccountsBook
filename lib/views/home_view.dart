import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../viewmodels/transaction_viewmodel.dart';
import 'transaction_form_view.dart';
import 'widgets/monthly_summary_card.dart';
import 'widgets/filter_bar.dart';
import 'widgets/transaction_list_item.dart';

/// 應用程式首頁，顯示月份摘要、分類篩選列與交易清單。
///
/// 首次掛載時會透過 [TransactionViewModel.loadTransactions] 載入資料。
/// 右下角的 FAB 可導覽至 [TransactionFormView] 新增交易。
class HomeView extends StatefulWidget {
  /// 建立 [HomeView]。
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  /// 確保 [TransactionViewModel.loadTransactions] 僅在首次建構時呼叫一次。
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      context.read<TransactionViewModel>().loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('記帳本'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: const Column(
        children: [
          MonthlySummaryCard(),
          FilterBar(),
          Expanded(child: _TransactionList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TransactionFormView()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// 依日期分組顯示篩選後交易記錄的清單，每組顯示日期標題列。
class _TransactionList extends StatelessWidget {
  const _TransactionList();

  static const _weekdays = ['週一', '週二', '週三', '週四', '週五', '週六', '週日'];

  /// 將 [date] 格式化為「M月D日　週X」的可讀字串。
  String _formatDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    return '${date.month}月${date.day}日  $weekday';
  }

  /// 將 [date] 轉換為 `yyyy-MM-dd` 格式的字串，作為分組的鍵值。
  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final transactions =
        context.watch<TransactionViewModel>().filteredTransactions;

    if (transactions.isEmpty) {
      return const Center(
        child: Text('本月尚無交易記錄', style: TextStyle(color: Colors.grey)),
      );
    }

    // 依日期字串分組，並由新到舊排序日期鍵值
    final grouped = <String, List<Transaction>>{};
    for (final t in transactions) {
      grouped.putIfAbsent(_dateKey(t.date), () => []).add(t);
    }
    final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      itemCount: dates.length,
      itemBuilder: (context, index) {
        final dateKey = dates[index];
        final dayTransactions = grouped[dateKey]!;
        final date = DateTime.parse(dateKey);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                _formatDate(date),
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: Colors.grey[600]),
              ),
            ),
            ...dayTransactions
                .map((t) => TransactionListItem(transaction: t)),
            const Divider(height: 1),
          ],
        );
      },
    );
  }
}