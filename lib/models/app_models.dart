import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/shared/shared.dart' as shared;

class AppColors {
  static bool Function()? isDarkModeProvider;
  static bool get isDarkMode => isDarkModeProvider?.call() ?? false;

  static const Color darkNavy = Color(0xFF1A1A2E);
  static const Color navy = Color(0xFF16213E);
  static const Color blue = Color(0xFF0F3460);
  static const Color incomeGreen = Color(0xFF2E7D32);
  static const Color expenseRed = Color(0xFFC62828);
  static const Color purple = Color(0xFF7B1FA2);
  static const Color orange = Color(0xFFF57C00);
  static const Color slate = Color(0xFF546E7A);
  static const Color blueAccent = Color(0xFF1E88E5);

  static Color get incomeBg => isDarkMode ? const Color(0xFF132D15) : const Color(0xFFE8F5E9);
  static Color get expenseBg => isDarkMode ? const Color(0xFF3A1E1E) : const Color(0xFFFFEBEE);
  static Color get surface => isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  static Color get bg => isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA);
  static Color get border => isDarkMode ? const Color(0xFF334155) : const Color(0xFFE0E4EE);
  static Color get textPrimary => isDarkMode ? const Color(0xFFF8FAFC) : const Color(0xFF1A1A2E);
  static Color get textSec => isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF888888);
  static Color get textHint => isDarkMode ? const Color(0xFF64748B) : const Color(0xFFBBBBBB);

  static Color get cardBg => shared.AppColors.cardBg;
  static Color get navBg => shared.AppColors.navBg;
  static Color get activeNav => shared.AppColors.activeNav;
  static Color get inactiveNav => shared.AppColors.inactiveNav;
}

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
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE0E4EE), width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE0E4EE), width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
    ),
    labelStyle: const TextStyle(color: Color(0xFF888888), fontSize: 13),
  ),
);

enum TransactionType { income, expense }

class TransactionCategory {
  final String id;
  final String label;
  final String emoji;
  final TransactionType type;

  const TransactionCategory({
    required this.id,
    required this.label,
    required this.emoji,
    required this.type,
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
    required this.type,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
  }) : id = '${DateTime.now().microsecondsSinceEpoch}_${_counter++}';
}

const List<TransactionCategory> kIncomeCategories = [
  TransactionCategory(id: 'college', label: 'Kuliah', emoji: '📚', type: TransactionType.income),
  TransactionCategory(id: 'work', label: 'Kerja', emoji: '💼', type: TransactionType.income),
  TransactionCategory(id: 'parents', label: 'Ortu', emoji: '👨‍👩‍👧', type: TransactionType.income),
  TransactionCategory(id: 'business', label: 'Bisnis', emoji: '🏪', type: TransactionType.income),
  TransactionCategory(id: 'shopping', label: 'Belanja', emoji: '🛍️', type: TransactionType.expense),
  TransactionCategory(id: 'freelance', label: 'Freelance', emoji: '💻', type: TransactionType.income),
  TransactionCategory(id: 'bills', label: 'Tagihan', emoji: '💡', type: TransactionType.expense),
  TransactionCategory(id: 'other_in', label: 'Lainnya', emoji: '✨', type: TransactionType.income),
];

const List<TransactionCategory> kExpenseCategories = [
  TransactionCategory(id: 'food', label: 'Makan', emoji: '🍜', type: TransactionType.expense),
  TransactionCategory(id: 'transport', label: 'Transport', emoji: '🚌', type: TransactionType.expense),
  TransactionCategory(id: 'college', label: 'Kuliah', emoji: '📚', type: TransactionType.expense),
  TransactionCategory(id: 'entertain', label: 'Hiburan', emoji: '🎮', type: TransactionType.expense),
  TransactionCategory(id: 'shopping', label: 'Belanja', emoji: '🛍️', type: TransactionType.expense),
  TransactionCategory(id: 'health', label: 'Kesehatan', emoji: '💊', type: TransactionType.expense),
  TransactionCategory(id: 'bills', label: 'Tagihan', emoji: '💡', type: TransactionType.expense),
  TransactionCategory(id: 'other_ex', label: 'Lainnya', emoji: '📦', type: TransactionType.expense),
];

String formatRupiah(double value) {
  if (value == 0) return 'Rp 0';
  final abs = value.abs();
  if (abs >= 1000000) return 'Rp ${(abs / 1000000).toStringAsFixed(1)}jt';
  if (abs >= 1000) return 'Rp ${(abs / 1000).toStringAsFixed(0)}rb';
  return 'Rp ${abs.toStringAsFixed(0)}';
}

String formatDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${date.day} ${months[date.month - 1]}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

String formatMonth(DateTime date) {
  const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  return '${months[date.month - 1]} ${date.year}';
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
