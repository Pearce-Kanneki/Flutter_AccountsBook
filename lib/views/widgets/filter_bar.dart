import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/categories.dart';
import '../../viewmodels/transaction_viewmodel.dart';

/// 水平可滾動的分類篩選列。
///
/// 列出「全部」及所有收支分類（來自 [kCategories]）的 [FilterChip]。
/// 選取分類後呼叫 [TransactionViewModel.setCategory] 更新篩選條件；
/// 再次點擊已選取的分類或點擊「全部」則清除篩選。
class FilterBar extends StatelessWidget {
  /// 建立 [FilterBar]。
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionViewModel>();
    final allCategories = [
      ...kCategories['income']!,
      ...kCategories['expense']!,
    ];

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: const Text('全部'),
              selected: vm.selectedCategory == null,
              onSelected: (_) => vm.setCategory(null),
            ),
          ),
          ...allCategories.map(
            (cat) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                label: Text(cat),
                selected: vm.selectedCategory == cat,
                onSelected: (_) =>
                    vm.setCategory(vm.selectedCategory == cat ? null : cat),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
