// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/login_screen.dart';
export 'package:flutter_application_1/home_screen.dart';
import 'package:flutter_application_1/shared.dart' as shared;
import 'package:flutter_application_1/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:device_preview/device_preview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  shared.AppColors.isDarkModeProvider = () => appState.isDarkMode;
  await appState.loadFromStorage();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MoneyMateApp(),
    ),
  );
}

// ════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════
enum TransactionType { income, expense }

class TransactionCategory {
  final String id;
  final String label;
  final String emoji;
  final TransactionType type;
  const TransactionCategory({
    required this.id, required this.label,
    required this.emoji, required this.type,
  });
}

class Transaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final TransactionCategory category;
  final DateTime date;
  static int _counter = 0;

  Transaction({
    required this.type, required this.amount,
    required this.description, required this.category, required this.date,
  }) : id = '${DateTime.now().microsecondsSinceEpoch}_${_counter++}';
}

// ════════════════════════════════════════════════════════
// CONSTANTS — PERBAIKAN: semua id unik, type benar
// ════════════════════════════════════════════════════════
const List<TransactionCategory> kIncomeCategories = [
  TransactionCategory(id: 'scholarship', label: 'Beasiswa',  emoji: '🎓', type: TransactionType.income),
  TransactionCategory(id: 'work',        label: 'Kerja',     emoji: '💼', type: TransactionType.income),
  TransactionCategory(id: 'parents',     label: 'Ortu',      emoji: '👨‍👩‍👧', type: TransactionType.income),
  TransactionCategory(id: 'business',    label: 'Bisnis',    emoji: '🏪', type: TransactionType.income),
  TransactionCategory(id: 'gift',        label: 'Hadiah',    emoji: '🎁', type: TransactionType.income),
  TransactionCategory(id: 'freelance',   label: 'Freelance', emoji: '💻', type: TransactionType.income),
  TransactionCategory(id: 'investment',  label: 'Investasi', emoji: '📈', type: TransactionType.income),
  TransactionCategory(id: 'other_in',    label: 'Lainnya',   emoji: '✨', type: TransactionType.income),
];

const List<TransactionCategory> kExpenseCategories = [
  TransactionCategory(id: 'food',      label: 'Makan',     emoji: '🍜', type: TransactionType.expense),
  TransactionCategory(id: 'transport', label: 'Transport', emoji: '🚌', type: TransactionType.expense),
  TransactionCategory(id: 'college',   label: 'Kuliah',    emoji: '📚', type: TransactionType.expense),
  TransactionCategory(id: 'entertain', label: 'Hiburan',   emoji: '🎮', type: TransactionType.expense),
  TransactionCategory(id: 'shopping',  label: 'Belanja',   emoji: '🛍️', type: TransactionType.expense),
  TransactionCategory(id: 'health',    label: 'Kesehatan', emoji: '💊', type: TransactionType.expense),
  TransactionCategory(id: 'bills',     label: 'Tagihan',   emoji: '💡', type: TransactionType.expense),
  TransactionCategory(id: 'other_ex',  label: 'Lainnya',   emoji: '📦', type: TransactionType.expense),
];

// ════════════════════════════════════════════════════════
// COLORS
// ════════════════════════════════════════════════════════
class AppColors {
  static const Color darkNavy    = Color(0xFF1A1A2E);
  static const Color navy        = Color(0xFF16213E);
  static const Color blue        = Color(0xFF0F3460);
  static const Color incomeGreen = Color(0xFF2E7D32);
  static const Color expenseRed  = Color(0xFFC62828);
  static const Color purple      = Color(0xFF7B1FA2);
  static const Color orange      = Color(0xFFF57C00);
  static const Color slate       = Color(0xFF546E7A);
  static const Color blueAccent  = Color(0xFF1E88E5);

  static Color get incomeBg    => shared.AppColors.incomeBg;
  static Color get expenseBg   => shared.AppColors.expenseBg;
  static Color get surface     => shared.AppColors.surface;
  static Color get bg          => shared.AppColors.bg;
  static Color get border      => shared.AppColors.border;
  static Color get textPrimary => shared.AppColors.textPrimary;
  static Color get textSec     => shared.AppColors.textSec;
  static Color get textHint    => shared.AppColors.textHint;
}

// ════════════════════════════════════════════════════════
// THEME
// ════════════════════════════════════════════════════════
ThemeData buildTheme(bool isDark) => ThemeData(
  useMaterial3: true,
  fontFamily: 'Roboto',
  scaffoldBackgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA),
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.darkNavy,
    brightness: isDark ? Brightness.dark : Brightness.light,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.darkNavy,
    foregroundColor: Colors.white,
    elevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.darkNavy,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF9F9F9),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE0E4EE), width: 1.5)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE0E4EE), width: 1.5)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.5)),
    labelStyle: const TextStyle(color: Color(0xFF888888), fontSize: 13),
  ),
);

// ════════════════════════════════════════════════════════
// STATE
// ════════════════════════════════════════════════════════
class MoneyMateState extends ChangeNotifier {
  final List<Transaction> _transactions = [];
  bool _isDarkMode = false;
  bool _isLoading  = true;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  bool get isDarkMode => _isDarkMode;
  bool get isLoading  => _isLoading;

  double get totalIncome  => _transactions.where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount);
  double get totalExpense => _transactions.where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount);
  double get balance      => totalIncome - totalExpense;
  int    get txCount      => _transactions.length;
  double get savingPct    => totalIncome > 0 ? (balance / totalIncome) * 100 : 0;
  double get avgDailyExpense => totalExpense / 30;

  Transaction? get topExpense {
    final exp = _transactions.where((t) => t.type == TransactionType.expense).toList();
    if (exp.isEmpty) return null;
    return exp.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  List<Transaction> txOfMonth(int year, int month) =>
      _transactions.where((t) => t.date.year == year && t.date.month == month).toList();

  double incomeOfMonth(int year, int month)  => txOfMonth(year, month).where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount);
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

  void toggleDarkMode(bool val) { _isDarkMode = val; notifyListeners(); }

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

// ════════════════════════════════════════════════════════
// HELPERS
// ════════════════════════════════════════════════════════
String formatRupiah(double value) {
  if (value == 0) return 'Rp 0';
  final abs = value.abs();
  if (abs >= 1000000) return 'Rp ${(abs / 1000000).toStringAsFixed(1)}jt';
  if (abs >= 1000)    return 'Rp ${(abs / 1000).toStringAsFixed(0)}rb';
  return 'Rp ${abs.toStringAsFixed(0)}';
}

String formatDate(DateTime date) {
  const m = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
  return '${date.day} ${m[date.month - 1]}, ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}';
}

String formatMonth(DateTime date) {
  const m = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
  return '${m[date.month - 1]} ${date.year}';
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.darkNavy,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    duration: const Duration(milliseconds: 2500),
  ));
}

// ════════════════════════════════════════════════════════
// APP ROOT
// ════════════════════════════════════════════════════════
class MoneyMateApp extends StatelessWidget {
  const MoneyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => MaterialApp(
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        debugShowCheckedModeBanner: false,
        title: 'MoneyMate',
        theme: buildTheme(appState.isDarkMode),
        home: const LoginScreen(),
      ),
    );
  }
}