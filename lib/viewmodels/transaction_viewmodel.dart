import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

/// 管理交易記錄的狀態與業務邏輯，供 UI 層透過 Provider 監聽。
///
/// 維護所有交易的快取清單，並依 [selectedMonth] 與 [selectedCategory]
/// 提供篩選後的子集。摘要數字（收入、支出、結餘）只依月份計算，
/// 不受分類篩選影響。
class TransactionViewModel extends ChangeNotifier {
  final _repo = TransactionRepository();

  List<Transaction> _allTransactions = [];

  /// 目前選取的月份，用於篩選與摘要計算，預設為當月。
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  /// 目前選取的分類篩選條件，`null` 表示顯示全部分類。
  String? _selectedCategory;

  /// 目前選取的月份。
  DateTime get selectedMonth => _selectedMonth;

  /// 目前選取的分類，`null` 代表未套用分類篩選。
  String? get selectedCategory => _selectedCategory;

  /// 同時符合 [selectedMonth] 與 [selectedCategory] 的交易清單，
  /// 依日期由新到舊排序。
  List<Transaction> get filteredTransactions {
    return _allTransactions.where((t) {
      final sameMonth = t.date.year == _selectedMonth.year &&
          t.date.month == _selectedMonth.month;
      final sameCategory =
          _selectedCategory == null || t.category == _selectedCategory;
      return sameMonth && sameCategory;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// [selectedMonth] 當月的總收入金額，忽略分類篩選。
  double get monthlyIncome => _allTransactions
      .where((t) =>
          t.type == 'income' &&
          t.date.year == _selectedMonth.year &&
          t.date.month == _selectedMonth.month)
      .fold(0.0, (sum, t) => sum + t.amount);

  /// [selectedMonth] 當月的總支出金額，忽略分類篩選。
  double get monthlyExpense => _allTransactions
      .where((t) =>
          t.type == 'expense' &&
          t.date.year == _selectedMonth.year &&
          t.date.month == _selectedMonth.month)
      .fold(0.0, (sum, t) => sum + t.amount);

  /// [selectedMonth] 當月結餘（收入減支出），可為負值。
  double get balance => monthlyIncome - monthlyExpense;

  /// 從資料庫載入所有交易記錄並通知監聽者。
  Future<void> loadTransactions() async {
    _allTransactions = await _repo.getAll();
    notifyListeners();
  }

  /// 新增一筆交易 [t] 並重新載入清單。
  Future<void> addTransaction(Transaction t) async {
    await _repo.insert(t);
    await loadTransactions();
  }

  /// 更新交易 [t]（以 [Transaction.id] 識別）並重新載入清單。
  Future<void> updateTransaction(Transaction t) async {
    await _repo.update(t);
    await loadTransactions();
  }

  /// 刪除 id 為 [id] 的交易並重新載入清單。
  Future<void> deleteTransaction(int id) async {
    await _repo.delete(id);
    await loadTransactions();
  }

  /// 將 [selectedMonth] 切換至上一個月並通知監聽者。
  void previousMonth() {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month - 1,
    );
    notifyListeners();
  }

  /// 將 [selectedMonth] 切換至下一個月並通知監聽者。
  void nextMonth() {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
    );
    notifyListeners();
  }

  /// 設定分類篩選條件為 [category]，傳入 `null` 則清除篩選。
  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }
}