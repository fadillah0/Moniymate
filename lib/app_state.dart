import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/models/app_models.dart';
import 'package:flutter_application_1/services/storage_service.dart';

class MoneyMateState extends ChangeNotifier {
  final List<Transaction> _transactions = [];
  bool _isDarkMode = false;
  bool _isLoading = true;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  double get totalIncome => _transactions.where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount);
  double get totalExpense => _transactions.where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount);
  double get balance => totalIncome - totalExpense;
  int get txCount => _transactions.length;
  double get savingPct => totalIncome > 0 ? (balance / totalIncome) * 100 : 0;
  double get avgDailyExpense => totalExpense / 30;

  Transaction? get topExpense {
    final exp = _transactions.where((t) => t.type == TransactionType.expense).toList();
    if (exp.isEmpty) return null;
    return exp.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  List<Transaction> txOfMonth(int year, int month) =>
      _transactions.where((t) => t.date.year == year && t.date.month == month).toList();

  double incomeOfMonth(int year, int month) => txOfMonth(year, month).where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount);
  double expenseOfMonth(int year, int month) => txOfMonth(year, month).where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount);
  double balanceOfMonth(int year, int month) => incomeOfMonth(year, month) - expenseOfMonth(year, month);

  List<DateTime> get monthsWithData {
    final set = <String>{};
    final result = <DateTime>[];
    for (final t in _transactions) {
      final key = '${t.date.year}-${t.date.month}';
      if (set.add(key)) result.add(DateTime(t.date.year, t.date.month));
    }
    result.sort((a, b) => b.compareTo(a));
    return result;
  }

  void toggleDarkMode(bool val) {
    _isDarkMode = val;
    notifyListeners();
  }

  Future<void> addTransaction(Transaction tx) async {
    _transactions.insert(0, tx);
    notifyListeners();
    await StorageService.saveTransactions(_transactions);
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
    await StorageService.saveTransactions(_transactions);
  }

  Future<void> loadFromStorage() async {
    final saved = await StorageService.loadTransactions();
    _transactions.clear();
    _transactions.addAll(saved);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _transactions.clear();
    await StorageService.clearAll();
    notifyListeners();
  }
}

final MoneyMateState appState = MoneyMateState();
