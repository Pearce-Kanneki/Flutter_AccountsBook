import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../models/categories.dart';
import '../viewmodels/transaction_viewmodel.dart';

/// 新增或編輯單筆交易的表單頁面。
///
/// 傳入 [transaction] 時進入編輯模式，AppBar 會顯示刪除按鈕；
/// 不傳入則為新增模式。表單驗證通過後，呼叫 [TransactionViewModel]
/// 對應的新增或更新方法，完成後自動 pop 返回。
class TransactionFormView extends StatefulWidget {
  /// 建立 [TransactionFormView]。
  ///
  /// [transaction] 不為 `null` 時進入編輯模式。
  const TransactionFormView({super.key, this.transaction});

  /// 欲編輯的交易，新增模式時為 `null`。
  final Transaction? transaction;

  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late String _type;
  late String _category;
  late DateTime _date;

  /// 是否為編輯模式（[widget.transaction] 不為 `null`）。
  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _type = t?.type ?? 'expense';
    _category = t?.category ?? kCategories[_type]!.first;
    _date = t?.date ?? DateTime.now();
    _amountController.text =
        t != null ? t.amount.toStringAsFixed(0) : '';
    _noteController.text = t?.note ?? '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// 切換交易類型為 [type]，並將分類重設為該類型的第一個選項。
  void _onTypeChanged(String type) {
    setState(() {
      _type = type;
      _category = kCategories[type]!.first;
    });
  }

  /// 開啟日期選擇器，允許選取 2000 年至 2100 年之間的日期。
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// 驗證表單並呼叫 ViewModel 執行新增或更新，完成後返回上一頁。
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());
    final vm = context.read<TransactionViewModel>();

    if (_isEditing) {
      await vm.updateTransaction(
        widget.transaction!.copyWith(
          amount: amount,
          type: _type,
          category: _category,
          date: _date,
          note: _noteController.text.trim(),
        ),
      );
    } else {
      await vm.addTransaction(
        Transaction(
          amount: amount,
          type: _type,
          category: _category,
          date: _date,
          note: _noteController.text.trim(),
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  /// 顯示確認對話框，確認後呼叫 ViewModel 刪除目前交易並返回上一頁。
  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('刪除交易'),
        content: const Text('確定要刪除這筆交易嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('刪除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context
          .read<TransactionViewModel>()
          .deleteTransaction(widget.transaction!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '編輯交易' : '新增交易'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type selector
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'expense', label: Text('支出')),
                ButtonSegment(value: 'income', label: Text('收入')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => _onTypeChanged(s.first),
            ),
            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: '金額',
                prefixText: 'NT\$ ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return '請輸入金額';
                final n = double.tryParse(v.trim());
                if (n == null) return '請輸入有效數字';
                if (n <= 0) return '金額必須大於 0';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category — key changes when type changes to force recreation with new initialValue
            DropdownButtonFormField<String>(
              key: ValueKey(_type),
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: '分類',
                border: OutlineInputBorder(),
              ),
              items: kCategories[_type]!
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),

            // Date
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '日期',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  '${_date.year}年${_date.month}月${_date.day}日',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Note
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: '備註（選填）',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            // Submit
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _isEditing ? '更新' : '儲存',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}