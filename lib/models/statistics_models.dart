part of 'package:flutter_application_1/screens/statistics_screen.dart';

// ─── Period Enum ─────────────────────────────────────────────────────────────
enum StatPeriod { week, month, threeMonth, year }

extension StatPeriodExt on StatPeriod {
  String get label {
    switch (this) {
      case StatPeriod.week:       return 'Minggu Ini';
      case StatPeriod.month:      return 'Bulan Ini';
      case StatPeriod.threeMonth: return '3 Bulan';
      case StatPeriod.year:       return 'Tahun Ini';
    }
  }
}

// ─── Chart Data ───────────────────────────────────────────────────────────────
class _ChartData {
  final List<String> labels;
  final List<double> incomeValues;
  final List<double> expenseValues;
  _ChartData({required this.labels, required this.incomeValues, required this.expenseValues});
}

// ─── Category Result ──────────────────────────────────────────────────────────
class _CatResult {
  final String emoji;
  final String label;
  final double amount;
  final Color color;
  _CatResult({required this.emoji, required this.label, required this.amount, required this.color});
}

// ─── State Extension Methods ──────────────────────────────────────────────────
extension _StatMethods on _StatisticsScreenState {
  List<Transaction> _filterByPeriod(StatPeriod period) {
    final now = DateTime.now();
    DateTime from;
    switch (period) {
      case StatPeriod.week:
        from = now.subtract(const Duration(days: 7)); break;
      case StatPeriod.month:
        from = DateTime(now.year, now.month, 1); break;
      case StatPeriod.threeMonth:
        from = DateTime(now.year, now.month - 2, 1); break;
      case StatPeriod.year:
        from = DateTime(now.year, 1, 1); break;
    }
    return appState.transactions.where((t) => t.date.isAfter(from)).toList();
  }

  List<_CatResult> _calcCategories(List<Transaction> txs) {
    final map = <String, double>{};
    for (final t in txs.where((t) => t.type == TransactionType.expense)) {
      map[t.category.id] = (map[t.category.id] ?? 0) + t.amount;
    }
    const colors = [
      Color(0xFFF44336), Color(0xFF2196F3), Color(0xFF4CAF50),
      Color(0xFFFF9800), Color(0xFF9C27B0), Color(0xFF00BCD4),
      Color(0xFFE91E63), Color(0xFF8BC34A),
    ];
    int i = 0;
    final results = <_CatResult>[];
    for (final entry in map.entries) {
      final cat = kExpenseCategories.firstWhere((c) => c.id == entry.key,
          orElse: () => kExpenseCategories.first);
      results.add(_CatResult(
        emoji: cat.emoji, label: cat.label,
        amount: entry.value, color: colors[i % colors.length],
      ));
      i++;
    }
    results.sort((a, b) => b.amount.compareTo(a.amount));
    return results;
  }

  _ChartData _buildChartData(StatPeriod period, List<Transaction> txs) {
    final now = DateTime.now();
    List<String> labels;
    List<double> incomeValues;
    List<double> expenseValues;

    if (period == StatPeriod.week) {
      labels = List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        return ['Sen','Sel','Rab','Kam','Jum','Sab','Min'][d.weekday - 1];
      });
      incomeValues = List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        return txs.where((t) => t.type == TransactionType.income &&
          t.date.year == d.year && t.date.month == d.month && t.date.day == d.day)
          .fold(0.0, (s, t) => s + t.amount);
      });
      expenseValues = List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        return txs.where((t) => t.type == TransactionType.expense &&
          t.date.year == d.year && t.date.month == d.month && t.date.day == d.day)
          .fold(0.0, (s, t) => s + t.amount);
      });
    } else if (period == StatPeriod.month) {
      labels = ['M1', 'M2', 'M3', 'M4'];
      incomeValues = List.generate(4, (i) {
        final start = DateTime(now.year, now.month, 1 + i * 7);
        final end   = DateTime(now.year, now.month, 1 + (i + 1) * 7);
        return txs.where((t) => t.type == TransactionType.income &&
          !t.date.isBefore(start) && t.date.isBefore(end))
          .fold(0.0, (s, t) => s + t.amount);
      });
      expenseValues = List.generate(4, (i) {
        final start = DateTime(now.year, now.month, 1 + i * 7);
        final end   = DateTime(now.year, now.month, 1 + (i + 1) * 7);
        return txs.where((t) => t.type == TransactionType.expense &&
          !t.date.isBefore(start) && t.date.isBefore(end))
          .fold(0.0, (s, t) => s + t.amount);
      });
    } else {
      final months = period == StatPeriod.threeMonth ? 3 : 12;
      const mn = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
      labels = List.generate(months, (i) {
        final m = DateTime(now.year, now.month - (months - 1 - i));
        return mn[m.month - 1];
      });
      incomeValues = List.generate(months, (i) {
        final m = DateTime(now.year, now.month - (months - 1 - i));
        return txs.where((t) => t.type == TransactionType.income &&
          t.date.year == m.year && t.date.month == m.month)
          .fold(0.0, (s, t) => s + t.amount);
      });
      expenseValues = List.generate(months, (i) {
        final m = DateTime(now.year, now.month - (months - 1 - i));
        return txs.where((t) => t.type == TransactionType.expense &&
          t.date.year == m.year && t.date.month == m.month)
          .fold(0.0, (s, t) => s + t.amount);
      });
    }
    return _ChartData(labels: labels, incomeValues: incomeValues, expenseValues: expenseValues);
  }
}