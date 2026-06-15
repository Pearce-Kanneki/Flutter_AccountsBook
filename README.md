# 記帳本 — Flutter MVVM 範例

以 MVVM 架構實作的記帳 App，用於學習 Flutter 架構分層。

---

## 架構圖

```
┌──────────────────────────────────────────────────────┐
│  View（UI 層）                                        │
│  views/home_view.dart                                │
│  views/transaction_form_view.dart                    │
│  views/widgets/monthly_summary_card.dart             │
│  views/widgets/filter_bar.dart                       │
│  views/widgets/transaction_list_item.dart            │
│                                                      │
│  說明：只負責顯示資料，透過 context.watch / context.read  │
│        讀取 ViewModel，使用者操作呼叫 ViewModel 方法。    │
└──────────────────────┬───────────────────────────────┘
                       │ Provider (ChangeNotifier)
                       ▼
┌──────────────────────────────────────────────────────┐
│  ViewModel（邏輯層）                                  │
│  viewmodels/transaction_viewmodel.dart               │
│                                                      │
│  說明：繼承 ChangeNotifier，持有應用程式狀態。            │
│        封裝商業邏輯（篩選、統計），呼叫 Repository 取資料。  │
│        資料變動時 notifyListeners() 通知 View 重繪。     │
└──────────────────────┬───────────────────────────────┘
                       │ Dart call
                       ▼
┌──────────────────────────────────────────────────────┐
│  Repository（資料層）                                 │
│  repositories/transaction_repository.dart            │
│                                                      │
│  說明：唯一與 sqflite 互動的地方。                       │
│        對外只暴露 getAll / insert / update / delete。   │
│        使用 Singleton 確保只開一個資料庫連線。            │
└──────────────────────┬───────────────────────────────┘
                       │ sqflite
                       ▼
┌──────────────────────────────────────────────────────┐
│  Model（資料模型）                                    │
│  models/transaction.dart                            │
│  models/categories.dart                             │
│                                                      │
│  說明：純 Dart class，不依賴任何 Flutter/套件。           │
│        提供 toMap() / fromMap() 供 DB 序列化使用。       │
└──────────────────────────────────────────────────────┘
```

### 資料流向

```
使用者操作
    │
    ▼
View.onTap / onSubmit
    │  呼叫 ViewModel 方法（如 addTransaction）
    ▼
ViewModel
    │  呼叫 Repository（await _repo.insert）
    ▼
Repository（sqflite 寫入）
    │  完成後 ViewModel 重新 loadTransactions()
    ▼
ViewModel.notifyListeners()
    │
    ▼
View 自動重繪（Provider watch）
```

---

## 實作功能

| 功能 | 說明 |
|------|------|
| **新增交易** | 填寫金額、類型（收入/支出）、分類、日期、備註 |
| **交易清單** | 依日期分組顯示，支援日期排序 |
| **編輯交易** | 點擊任意交易項目進入編輯頁面 |
| **刪除交易** | 編輯頁上方刪除按鈕，或長按清單項目 |
| **本月總結** | 顯示本月總收入、總支出、結餘 |
| **月份切換** | 左右箭頭切換月份，摘要同步更新 |
| **分類篩選** | 橫向 FilterChip 篩選特定分類的交易 |
| **本地儲存** | 使用 sqflite 存入手機，重開 App 不消失 |

### 分類選項

- **收入**：薪水、投資、獎金、其他收入
- **支出**：飲食、交通、娛樂、購物、醫療、教育、其他支出

---

## 技術棧

- Flutter 3.x + Dart 3.x
- [provider](https://pub.dev/packages/provider) — ChangeNotifier 狀態管理
- [sqflite](https://pub.dev/packages/sqflite) — 本地 SQLite 資料庫
- [path](https://pub.dev/packages/path) — 資料庫路徑處理

## 啟動方式

```bash
flutter pub get
flutter run
```