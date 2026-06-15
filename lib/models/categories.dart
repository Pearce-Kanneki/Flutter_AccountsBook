import 'package:flutter/material.dart';

/// 各交易類型對應的分類名稱清單。
///
/// 鍵值為交易類型（`'income'` 或 `'expense'`），
/// 值為該類型下可選的分類名稱陣列。
const Map<String, List<String>> kCategories = {
  'income': ['薪水', '投資', '獎金', '其他收入'],
  'expense': ['飲食', '交通', '娛樂', '購物', '醫療', '教育', '其他支出'],
};

/// 各分類名稱對應的 Material icon。
///
/// 鍵值為分類名稱，必須與 [kCategories] 中的值一致。
/// 若分類不在此表中，顯示時應使用預設圖示 [Icons.category]。
const Map<String, IconData> kCategoryIcons = {
  '薪水': Icons.work,
  '投資': Icons.trending_up,
  '獎金': Icons.emoji_events,
  '其他收入': Icons.attach_money,
  '飲食': Icons.restaurant,
  '交通': Icons.commute,
  '娛樂': Icons.sports_esports,
  '購物': Icons.shopping_bag,
  '醫療': Icons.local_hospital,
  '教育': Icons.school,
  '其他支出': Icons.category,
};