/// 代表一筆收支交易記錄。
///
/// [type] 必須為 `'income'`（收入）或 `'expense'`（支出）之一。
/// [id] 為資料庫自動產生的主鍵，新建時為 `null`。
class Transaction {
  /// 資料庫主鍵，新增前為 `null`。
  final int? id;

  /// 交易金額，單位為新台幣，必須大於 0。
  final double amount;

  /// 交易類型，值為 `'income'` 或 `'expense'`。
  final String type;

  /// 交易分類名稱，對應 [kCategories] 中的項目。
  final String category;

  /// 交易發生日期。
  final DateTime date;

  /// 備註說明，預設為空字串。
  final String note;

  /// 建立一筆 [Transaction]。
  ///
  /// [amount]、[type]、[category]、[date] 為必填。
  /// [id] 與 [note] 為選填，[note] 預設為空字串。
  const Transaction({
    this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  /// 將此物件序列化為可存入 SQLite 的 [Map]。
  ///
  /// [date] 以 ISO 8601 字串格式儲存。
  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'type': type,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
      };

  /// 從 SQLite 查詢結果 [map] 反序列化為 [Transaction]。
  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
        id: map['id'] as int?,
        amount: (map['amount'] as num).toDouble(),
        type: map['type'] as String,
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
        note: (map['note'] as String?) ?? '',
      );

  /// 回傳一個以指定欄位取代後的新 [Transaction]，未指定的欄位保留原值。
  Transaction copyWith({
    int? id,
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? note,
  }) =>
      Transaction(
        id: id ?? this.id,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        category: category ?? this.category,
        date: date ?? this.date,
        note: note ?? this.note,
      );
}