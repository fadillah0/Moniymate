// lib/budget_model.dart
//
// Berisi: warna, helper format Rupiah, model Budget, dan BudgetState
// (logic + penyimpanan data). Tidak ada widget UI di file ini.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/models/app_models.dart'
  show TransactionType, TransactionCategory, kExpenseCategories;
import 'package:flutter_application_1/app_state.dart' show appState;

// ════════════════════════════════════════════════════════
// WARNA
// ════════════════════════════════════════════════════════
const Color kBgDark     = Color(0xFF0D0D1A);
const Color kNavyDark   = Color(0xFF0B1736);
const Color kNavyMid    = Color(0xFF0F2554);
const Color kCardDark   = Color(0xFF141428);
const Color kBorderDark = Color(0xFF1E1E3A);
const Color kBlueAccent = Color(0xFF3B82F6);
const Color kGreen      = Color(0xFF4ADE80);
const Color kRed        = Color(0xFFF87171);
const Color kOrange     = Color(0xFFFBBF24);
const Color kTextMuted  = Color(0xFF8888AA);

// ════════════════════════════════════════════════════════
// HELPER FORMAT RUPIAH LOKAL (Rp 1.2jt / Rp 500rb)
// ════════════════════════════════════════════════════════
String fmtRp(double v) {
  if (v >= 1000000) return 'Rp ${(v / 1000000).toStringAsFixed(1)}jt';
  if (v >= 1000)    return 'Rp ${(v / 1000).toStringAsFixed(0)}rb';
  return 'Rp ${v.toStringAsFixed(0)}';
}

// ════════════════════════════════════════════════════════
// FORMAT TITIK RIBUAN (1000000 -> 1.000.000)
// ════════════════════════════════════════════════════════
String addDots(String value) {
  final digits = value.replaceAll('.', '');
  if (digits.isEmpty) return '';
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

class ThousandFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll('.', '');
    if (digits.isEmpty) return newValue.copyWith(text: '');
    final formatted = addDots(digits);
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// ════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════
class Budget {
  final String id;
  final String categoryId;
  final double limit;
  final DateTime createdAt;

  Budget({
    required this.categoryId,
    required this.limit,
    String? id,
    DateTime? createdAt,
  })  : id = id ?? '${DateTime.now().microsecondsSinceEpoch}_${_counter++}',
        createdAt = createdAt ?? DateTime.now();

  static int _counter = 0;

  TransactionCategory get category => kExpenseCategories.firstWhere(
    (c) => c.id == categoryId,
    orElse: () => kExpenseCategories.last,
  );

  Map<String, dynamic> toMap() => {
    'id':         id,
    'categoryId': categoryId,
    'limit':      limit,
    'createdAt':  createdAt.toIso8601String(),
  };

  factory Budget.fromMap(Map<String, dynamic> m) => Budget(
    id:         m['id'] as String?,
    categoryId: m['categoryId'] as String,
    limit:      (m['limit'] as num).toDouble(),
    createdAt:  DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
  );
}

// ════════════════════════════════════════════════════════
// BUDGET STATE — persisten dengan SharedPreferences
// ════════════════════════════════════════════════════════
class BudgetState extends ChangeNotifier {
  static const _kKey = 'budgets_v2';

  final List<Budget> _budgets = [];
  List<Budget> get budgets => List.unmodifiable(_budgets);

  BudgetState() {
    _load();
    appState.addListener(_onTxChanged);
  }

  void _onTxChanged() => notifyListeners();

  @override
  void dispose() {
    appState.removeListener(_onTxChanged);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw   = prefs.getString(_kKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        _budgets.clear();
        _budgets.addAll(
            list.map((e) => Budget.fromMap(e as Map<String, dynamic>)));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('BudgetState load error: $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _kKey, jsonEncode(_budgets.map((b) => b.toMap()).toList()));
    } catch (e) {
      debugPrint('BudgetState save error: $e');
    }
  }

  double spentFor(String categoryId) => appState.transactions
      .where((t) =>
          t.type == TransactionType.expense && t.category.id == categoryId)
      .fold(0.0, (s, t) => s + t.amount);

  bool hasCategory(String categoryId) =>
      _budgets.any((b) => b.categoryId == categoryId);

  double get totalLimit => _budgets.fold(0.0, (s, b) => s + b.limit);
  double get totalSpent =>
      _budgets.fold(0.0, (s, b) => s + spentFor(b.categoryId));

  Future<void> addBudget(Budget b) async {
    _budgets.add(b);
    notifyListeners();
    await _save();
  }

  Future<void> deleteBudget(String id) async {
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> updateLimit(String id, double newLimit) async {
    final idx = _budgets.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final old = _budgets[idx];
    _budgets[idx] = Budget(
      id: old.id, categoryId: old.categoryId,
      limit: newLimit, createdAt: old.createdAt,
    );
    notifyListeners();
    await _save();
  }

  Future<void> clearAll() async {
    _budgets.clear();
    notifyListeners();
    await _save();
  }
}

final budgetState = BudgetState();