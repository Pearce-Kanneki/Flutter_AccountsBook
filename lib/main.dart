import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/transaction_viewmodel.dart';
import 'views/home_view.dart';

/// 應用程式進入點，初始化並啟動 Flutter app。
void main() {
  runApp(const MyApp());
}

/// 應用程式根 Widget，負責設定 Provider 與全域主題。
///
/// 以 [ChangeNotifierProvider] 注入 [TransactionViewModel]，
/// 使整個 Widget 樹皆可存取交易狀態。
class MyApp extends StatelessWidget {
  /// 建立 [MyApp]。
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TransactionViewModel(),
      child: MaterialApp(
        title: '記帳本',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomeView(),
      ),
    );
  }
}