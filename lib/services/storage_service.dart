// lib/storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/models/app_models.dart'
  show
    Transaction,
    TransactionType,
    TransactionCategory,
    kIncomeCategories,
    kExpenseCategories;

class StorageService {
  static const _txKey = 'transactions'; // ← key ASLI, jangan diganti

  // ── Simpan semua transaksi ──────────────────────────────
  static Future<void> saveTransactions(List<Transaction> txs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list  = txs.map(_txToMap).toList();
      await prefs.setString(_txKey, jsonEncode(list));
    } catch (e) {
      // ignore: avoid_print
      print('[StorageService] Error saat save: $e');
    }
  }

  // ── Load semua transaksi ────────────────────────────────
  static Future<List<Transaction>> loadTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw   = prefs.getString(_txKey);
      if (raw == null || raw.isEmpty) return [];

      final list   = jsonDecode(raw) as List<dynamic>;
      final result = <Transaction>[];

      for (final item in list) {
        try {
          result.add(_mapToTx(item as Map<String, dynamic>));
        } catch (e) {
          // Item rusak dilewati, sisanya tetap muncul
          // ignore: avoid_print
          print('[StorageService] Item dilewati: $e');
        }
      }
      return result;
    } catch (e) {
      // ignore: avoid_print
      print('[StorageService] Error saat load: $e');
      return [];
    }
  }

  // ── Hapus semua data ────────────────────────────────────
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_txKey);
  }

  // ── Transaction → Map ───────────────────────────────────
  static Map<String, dynamic> _txToMap(Transaction t) => {
    'id':          t.id,
    'type':        t.type.name,
    'amount':      t.amount,
    'description': t.description,
    'categoryId':  t.category.id,
    'date':        t.date.toIso8601String(),
  };

  // ── Map → Transaction ───────────────────────────────────
  static Transaction _mapToTx(Map<String, dynamic> m) {
    final type = m['type'] == 'income'
        ? TransactionType.income
        : TransactionType.expense;

    // Cari dari list sesuai type dulu supaya tidak salah ambil
    final cats = type == TransactionType.income
        ? kIncomeCategories
        : kExpenseCategories;

    final cat = cats.firstWhere(
      (c) => c.id == m['categoryId'],
      orElse: () => type == TransactionType.income
          ? kIncomeCategories.last
          : kExpenseCategories.last,
    );

    return Transaction(
      type:        type,
      amount:      (m['amount'] as num).toDouble(),
      description: m['description'] as String,
      category:    cat,
      date:        DateTime.parse(m['date'] as String),
    );
  }
}