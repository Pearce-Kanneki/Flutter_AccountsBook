import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import '../models/transaction.dart';

/// 負責 [Transaction] 資料的持久化，以 SQLite 作為底層儲存。
///
/// 使用單例模式（Singleton），整個應用程式共用同一個資料庫連線。
/// 資料庫檔案名稱為 `budget.db`，資料表名稱為 `transactions`。
class TransactionRepository {
  static final TransactionRepository _instance =
      TransactionRepository._internal();

  /// 取得 [TransactionRepository] 的單例實例。
  factory TransactionRepository() => _instance;

  TransactionRepository._internal();

  Database? _db;

  /// 取得已初始化的資料庫實例，首次呼叫時會自動建立資料庫與資料表。
  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  /// 初始化 SQLite 資料庫，並在首次建立時執行 DDL 建立 `transactions` 資料表。
  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'budget.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          type TEXT NOT NULL,
          category TEXT NOT NULL,
          date TEXT NOT NULL,
          note TEXT
        )
      '''),
    );
  }

  /// 取得所有交易記錄，依日期由新到舊排序。
  Future<List<Transaction>> getAll() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC');
    return maps.map(Transaction.fromMap).toList();
  }

  /// 新增一筆交易記錄 [t] 至資料庫，[t.id] 由資料庫自動產生。
  Future<void> insert(Transaction t) async {
    final db = await database;
    final map = Map<String, dynamic>.from(t.toMap())..remove('id');
    await db.insert('transactions', map);
  }

  /// 以 [t.id] 為條件，更新資料庫中對應的交易記錄。
  Future<void> update(Transaction t) async {
    final db = await database;
    final map = Map<String, dynamic>.from(t.toMap())..remove('id');
    await db.update('transactions', map, where: 'id = ?', whereArgs: [t.id]);
  }

  /// 刪除資料庫中 id 為 [id] 的交易記錄。
  Future<void> delete(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}