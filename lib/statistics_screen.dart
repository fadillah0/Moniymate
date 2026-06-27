import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'shared.dart';
import 'budget_screen.dart' show BudgetScreen;
import 'main.dart' show appState, TransactionType, Transaction;
import 'profile_screen.dart' show buildProfileScreen;

// ─── Period Enum ──────────────────────────────────────────────────────────────
enum StatPeriod { week, month, threeMonth, year }

extension StatPeriodExt on StatPeriod {
  String get label {
    switch (this) {
      case StatPeriod.week:       return '7H';
      case StatPeriod.month:      return '1B';
      case StatPeriod.threeMonth: return '3B';
      case StatPeriod.year:       return '1T';
    }
  }
}

// ─── Helper: filter transaksi berdasarkan periode ─────────────────────────────
List<Transaction> _filterByPeriod(StatPeriod period) {
  final now   = DateTime.now();
  final txs   = appState.transactions;
  DateTime from;
  switch (period) {
    case StatPeriod.week:       from = now.subtract(const Duration(days: 7));  break;
    case StatPeriod.month:      from = DateTime(now.year, now.month, 1);       break;
    case StatPeriod.threeMonth: from = DateTime(now.year, now.month - 2, 1);   break;
    case StatPeriod.year:       from = DateTime(now.year, 1, 1);               break;
  }
  return txs.where((t) => t.date.isAfter(from)).toList();
}

// ─── Helper: total per kategori dari transaksi nyata ─────────────────────────
class _CatResult {
  final String id, emoji, label;
  final double amount;
  final Color color;
  _CatResult({required this.id, required this.emoji, required this.label,
               required this.amount, required this.color});
}

const _catColors = {
  'food':      Color(0xFFF87171),
  'transport': Color(0xFF60A5FA),
  'college':   Color(0xFFA78BFA),
  'entertain': Color(0xFFFBBF24),
  'shopping':  Color(0xFFFB7185),
  'health':    Color(0xFF34D399),
  'bills':     Color(0xFFF97316),
  'other_ex':  Color(0xFF94A3B8),
};

List<_CatResult> _calcCategories(List<Transaction> txs) {
  final expenses = txs.where((t) => t.type == TransactionType.expense).toList();
  final total    = expenses.fold(0.0, (s, t) => s + t.amount);
  if (total == 0) return [];

  final Map<String, double> byId = {};
  final Map<String, Transaction> sample = {};
  for (final t in expenses) {
    byId[t.category.id] = (byId[t.category.id] ?? 0) + t.amount;
    sample[t.category.id] = t;
  }

  final result = byId.entries.map((e) {
    final tx = sample[e.key]!;
    return _CatResult(
      id:     e.key,
      emoji:  tx.category.emoji,
      label:  tx.category.label,
      amount: e.value,
      color:  _catColors[e.key] ?? const Color(0xFF94A3B8),
    );
  }).toList()
    ..sort((a, b) => b.amount.compareTo(a.amount));

  return result;
}

// ─── Helper: bar chart per hari/minggu/bulan/kuartal ─────────────────────────
class _ChartData {
  final List<String> labels;
  final List<double> expenseValues;
  final List<double> incomeValues;
  _ChartData({required this.labels, required this.expenseValues, required this.incomeValues});
}

_ChartData _buildChartData(StatPeriod period, List<Transaction> txs) {
  final now = DateTime.now();

  if (period == StatPeriod.week) {
    // 7 hari terakhir
    final labels = <String>[];
    final exp    = <double>[];
    final inc    = <double>[];
    const days   = ['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
    for (int i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      labels.add(days[d.weekday - 1]);
      final dayTxs = txs.where((t) =>
          t.date.year == d.year && t.date.month == d.month && t.date.day == d.day);
      exp.add(dayTxs.where((t) => t.type == TransactionType.expense)
          .fold(0.0, (s, t) => s + t.amount) / 1000);
      inc.add(dayTxs.where((t) => t.type == TransactionType.income)
          .fold(0.0, (s, t) => s + t.amount) / 1000);
    }
    return _ChartData(labels: labels, expenseValues: exp, incomeValues: inc);
  }

  if (period == StatPeriod.month) {
    // 4 minggu bulan ini
    final labels = ['M1','M2','M3','M4'];
    final exp    = [0.0, 0.0, 0.0, 0.0];
    final inc    = [0.0, 0.0, 0.0, 0.0];
    for (final t in txs) {
      final week = ((t.date.day - 1) / 7).floor().clamp(0, 3);
      if (t.type == TransactionType.expense) exp[week] += t.amount / 1000;
      else inc[week] += t.amount / 1000;
    }
    return _ChartData(labels: labels, expenseValues: exp, incomeValues: inc);
  }

  if (period == StatPeriod.threeMonth) {
    // 3 bulan terakhir (tiap bulan)
    final labels = <String>[];
    final exp    = <double>[];
    final inc    = <double>[];
    const bulan  = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    for (int i = 2; i >= 0; i--) {
      final m = now.month - i;
      final yr = now.year + (m <= 0 ? -1 : 0);
      final mn = m <= 0 ? m + 12 : m;
      labels.add(bulan[mn - 1]);
      final mTxs = txs.where((t) => t.date.year == yr && t.date.month == mn);
      exp.add(mTxs.where((t) => t.type == TransactionType.expense)
          .fold(0.0, (s, t) => s + t.amount) / 1000);
      inc.add(mTxs.where((t) => t.type == TransactionType.income)
          .fold(0.0, (s, t) => s + t.amount) / 1000);
    }
    return _ChartData(labels: labels, expenseValues: exp, incomeValues: inc);
  }

  // year: per kuartal
  final labels = ['Q1','Q2','Q3','Q4'];
  final exp    = [0.0, 0.0, 0.0, 0.0];
  final inc    = [0.0, 0.0, 0.0, 0.0];
  for (final t in txs) {
    final q = ((t.date.month - 1) / 3).floor().clamp(0, 3);
    if (t.type == TransactionType.expense) exp[q] += t.amount / 1000;
    else inc[q] += t.amount / 1000;
  }
  return _ChartData(labels: labels, expenseValues: exp, incomeValues: inc);
}

// ─── Statistics Screen ────────────────────────────────────────────────────────
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  StatPeriod _period = StatPeriod.month;
  int? _touchedDonutIndex;

  @override
  Widget build(BuildContext context) {
    // ✅ Listen ke appState → rebuild otomatis saat transaksi berubah
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final txs        = _filterByPeriod(_period);
        final totalIncome  = txs.where((t) => t.type == TransactionType.income)
            .fold(0.0, (s, t) => s + t.amount);
        final totalExpense = txs.where((t) => t.type == TransactionType.expense)
            .fold(0.0, (s, t) => s + t.amount);
        final balance    = totalIncome - totalExpense;
        final savingPct  = totalIncome > 0 ? (balance / totalIncome) * 100 : 0.0;
        final avgDaily   = totalExpense / 30;
        final cats       = _calcCategories(txs);
        final chart      = _buildChartData(_period, txs);
        final isHealthy  = savingPct >= 20;

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(children: [
                      _buildSummaryGrid(totalIncome, totalExpense, balance, savingPct, avgDaily),
                      const SizedBox(height: 4),
                      _buildBarSection(chart),
                      const SizedBox(height: 4),
                      _buildLineSection(chart),
                      const SizedBox(height: 4),
                      _buildCategorySection(cats, totalExpense),
                      const SizedBox(height: 4),
                      _buildInsightCard(savingPct, isHealthy, cats),
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────
  Widget _buildAppBar() => Container(
    width: double.infinity,
    color: AppColors.darkNavy,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Analisis keuangan',
            style: TextStyle(color: Color(0x80FFFFFF), fontSize: 11)),
        const SizedBox(height: 2),
        const Text('Statistik',
            style: TextStyle(color: Colors.white, fontSize: 17,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: StatPeriod.values.map((p) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _PeriodChip(
                label: p.label,
                isActive: _period == p,
                onTap: () => setState(() => _period = p),
              ),
            )).toList(),
          ),
        ),
      ],
    ),
  );

  // ── Summary Grid (data REAL) ───────────────────────────────────────────────
  Widget _buildSummaryGrid(double inc, double exp, double bal,
      double savPct, double avg) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(children: [
        Row(children: [
          Expanded(child: _SummCard(
            label: 'Total Pemasukan',
            value: formatRupiah(inc),
            valueColor: AppColors.incomeGreen,
          )),
          const SizedBox(width: 10),
          Expanded(child: _SummCard(
            label: 'Total Pengeluaran',
            value: formatRupiah(exp),
            valueColor: AppColors.expenseRed,
          )),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _SummCard(
            label: 'Tabungan',
            value: formatRupiah(bal),
            valueColor: AppColors.blue,
            sub: '${savPct.toStringAsFixed(0)}% dari pemasukan',
          )),
          const SizedBox(width: 10),
          Expanded(child: _SummCard(
            label: 'Rata-rata/hari',
            value: formatRupiah(avg),
            valueColor: AppColors.purple,
            sub: 'pengeluaran harian',
          )),
        ]),
      ]),
    );
  }

  // ── Bar Chart ──────────────────────────────────────────────────────────────
  Widget _buildBarSection(_ChartData chart) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Pengeluaran per Periode'),
        const SizedBox(height: 10),
        _StatCard(child: SizedBox(
          height: 180,
          child: chart.expenseValues.every((v) => v == 0)
              ? _emptyChart('Belum ada pengeluaran')
              : _WeeklyBarChart(
                  labels: chart.labels,
                  values: chart.expenseValues),
        )),
      ],
    ),
  );

  // ── Line Chart ─────────────────────────────────────────────────────────────
  Widget _buildLineSection(_ChartData chart) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Tren Arus Kas'),
        const SizedBox(height: 10),
        _StatCard(child: Column(children: [
          Row(children: [
            _LegendDot(color: AppColors.incomeGreen, label: 'Pemasukan'),
            const SizedBox(width: 14),
            _LegendDot(color: AppColors.expenseRed, label: 'Pengeluaran', dashed: true),
          ]),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: chart.incomeValues.every((v) => v == 0) &&
                   chart.expenseValues.every((v) => v == 0)
                ? _emptyChart('Belum ada data arus kas')
                : _CashFlowLineChart(
                    labels: chart.labels,
                    incomeValues: chart.incomeValues,
                    expenseValues: chart.expenseValues),
          ),
        ])),
      ],
    ),
  );

  // ── Category Section (data REAL) ───────────────────────────────────────────
  Widget _buildCategorySection(List<_CatResult> cats, double totalExp) {
    final top = cats.isNotEmpty ? cats.first : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Pengeluaran per Kategori'),
          const SizedBox(height: 10),
          _StatCard(child: cats.isEmpty
            ? _emptyChart('Belum ada pengeluaran')
            : Column(children: [
                Row(children: [
                  SizedBox(
                    width: 90, height: 90,
                    child: _DonutChart(
                      cats: cats,
                      total: totalExp,
                      touchedIndex: _touchedDonutIndex,
                      onTouch: (i) => setState(() => _touchedDonutIndex = i),
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (top != null) Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Terbesar',
                          style: TextStyle(fontSize: 11, color: AppColors.textHint)),
                      const SizedBox(height: 2),
                      Text('${top.emoji} ${top.label}',
                          style: TextStyle(fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      Text(formatRupiah(top.amount),
                          style: const TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.expenseRed)),
                      const SizedBox(height: 2),
                      Text('${totalExp > 0 ? (top.amount / totalExp * 100).toStringAsFixed(0) : 0}% dari total',
                          style: TextStyle(fontSize: 10, color: AppColors.textHint)),
                    ],
                  )),
                ]),
                const SizedBox(height: 14),
                ...cats.map((c) => _CategoryBar(
                  emoji: c.emoji,
                  label: c.label,
                  amount: c.amount,
                  pct: totalExp > 0 ? c.amount / totalExp * 100 : 0,
                  color: c.color,
                )),
              ]),
          ),
        ],
      ),
    );
  }

  // ── Insight Card (data REAL) ───────────────────────────────────────────────
  Widget _buildInsightCard(double savPct, bool isHealthy, List<_CatResult> cats) {
    final topCat = cats.isNotEmpty ? cats.first.label : 'pengeluaran';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isHealthy ? AppColors.incomeBg : AppColors.expenseBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isHealthy
                ? (AppColors.isDarkMode
                    ? const Color(0xFF1B5E20).withOpacity(0.5)
                    : const Color(0xFFC8E6C9))
                : (AppColors.isDarkMode
                    ? const Color(0xFFB71C1C).withOpacity(0.5)
                    : const Color(0xFFFFCDD2)),
            width: 0.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isHealthy ? Icons.lightbulb_outline : Icons.warning_amber_outlined,
              size: 20,
              color: isHealthy ? AppColors.incomeGreen : AppColors.expenseRed,
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHealthy ? 'Keuanganmu sehat!' : 'Perhatikan pengeluaran!',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isHealthy
                        ? (AppColors.isDarkMode
                            ? const Color(0xFF81C784)
                            : const Color(0xFF1B5E20))
                        : (AppColors.isDarkMode
                            ? const Color(0xFFE57373)
                            : const Color(0xFFB71C1C)),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isHealthy
                      ? 'Tabunganmu ${savPct.toStringAsFixed(0)}% dari pemasukan. Pengeluaran terbesar di $topCat.'
                      : cats.isEmpty
                          ? 'Belum ada transaksi pada periode ini. Mulai catat keuanganmu!'
                          : 'Pengeluaran terbesar di $topCat. Coba kurangi pengeluaran tidak penting.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isHealthy ? AppColors.incomeGreen : AppColors.expenseRed,
                    height: 1.5,
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }

  Widget _emptyChart(String msg) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('📊', style: TextStyle(fontSize: 30)),
        const SizedBox(height: 8),
        Text(msg, style: TextStyle(color: AppColors.textHint, fontSize: 12)),
      ],
    ),
  );

  Widget _buildBottomNav() => AppBottomNav(
    currentIndex: 1,
    onHomeTap: () => Navigator.popUntil(context, (r) => r.isFirst),
    onStatisticsTap: () {},
    onBudgetTap: () => Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const BudgetScreen())),
    onProfileTap: () => Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => buildProfileScreen())),
  );
}

// ─── Summary Card ─────────────────────────────────────────────────────────────
class _SummCard extends StatelessWidget {
  final String label, value;
  final Color valueColor;
  final String? sub;
  const _SummCard({required this.label, required this.value,
      required this.valueColor, this.sub});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border, width: 0.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, color: AppColors.textHint)),
      const SizedBox(height: 4),
      Text(value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
              color: valueColor),
          overflow: TextOverflow.ellipsis),
      if (sub != null) ...[
        const SizedBox(height: 2),
        Text(sub!, style: TextStyle(fontSize: 10, color: AppColors.textHint)),
      ],
    ]),
  );
}

// ─── Bar Chart ────────────────────────────────────────────────────────────────
class _WeeklyBarChart extends StatelessWidget {
  final List<String> labels;
  final List<double> values;
  const _WeeklyBarChart({required this.labels, required this.values});

  @override
  Widget build(BuildContext context) {
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    if (maxVal == 0) return const SizedBox();
    return BarChart(BarChartData(
      maxY: maxVal * 1.25,
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, _, rod, __) => BarTooltipItem(
            'Rp ${rod.toY.toStringAsFixed(0)}rb',
            const TextStyle(color: Colors.white,
                fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, _) {
            final i = value.toInt();
            if (i < 0 || i >= labels.length) return const SizedBox();
            return Padding(padding: const EdgeInsets.only(top: 6),
              child: Text(labels[i],
                  style: TextStyle(fontSize: 10, color: AppColors.textHint)));
          },
        )),
        leftTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 36,
          getTitlesWidget: (v, _) => v == 0 ? const SizedBox()
              : Text('${v.toInt()}rb',
                  style: TextStyle(fontSize: 9, color: AppColors.textHint)),
        )),
      ),
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        horizontalInterval: maxVal / 4,
        getDrawingHorizontalLine: (_) => FlLine(
          color: AppColors.isDarkMode
              ? const Color(0x1AFFFFFF) : const Color(0x0D000000),
          strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      barGroups: values.asMap().entries.map((e) => BarChartGroupData(
        x: e.key,
        barRods: [BarChartRodData(
          toY: e.value,
          color: AppColors.expenseRed,
          width: 16,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
        )],
      )).toList(),
    ));
  }
}

// ─── Line Chart ───────────────────────────────────────────────────────────────
class _CashFlowLineChart extends StatelessWidget {
  final List<String> labels;
  final List<double> incomeValues, expenseValues;
  const _CashFlowLineChart({required this.labels,
      required this.incomeValues, required this.expenseValues});

  @override
  Widget build(BuildContext context) {
    final all    = [...incomeValues, ...expenseValues];
    final maxVal = all.reduce((a, b) => a > b ? a : b);
    final minVal = all.reduce((a, b) => a < b ? a : b);
    final pad    = (maxVal - minVal) * 0.15 + 1;

    return LineChart(LineChartData(
      minY: minVal - pad,
      maxY: maxVal + pad,
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
            '${s.y.toStringAsFixed(0)}rb',
            const TextStyle(color: Colors.white, fontSize: 11),
          )).toList(),
        ),
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (v, _) {
            final i = v.toInt();
            if (i < 0 || i >= labels.length) return const SizedBox();
            return Padding(padding: const EdgeInsets.only(top: 4),
              child: Text(labels[i],
                  style: TextStyle(fontSize: 9, color: AppColors.textHint)));
          },
        )),
        leftTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 38,
          getTitlesWidget: (v, _) => Text('${v.toInt()}rb',
              style: TextStyle(fontSize: 9, color: AppColors.textHint)),
        )),
      ),
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(
          color: AppColors.isDarkMode
              ? const Color(0x1AFFFFFF) : const Color(0x0D000000),
          strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: incomeValues.asMap().entries
              .map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
          isCurved: true,
          color: AppColors.incomeGreen,
          barWidth: 2,
          belowBarData: BarAreaData(show: true,
              color: const Color.fromRGBO(46, 125, 50, 0.08)),
          dotData: FlDotData(getDotPainter: (_, __, ___, ____) =>
              FlDotCirclePainter(radius: 3,
                  color: AppColors.incomeGreen, strokeWidth: 0)),
        ),
        LineChartBarData(
          spots: expenseValues.asMap().entries
              .map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
          isCurved: true,
          color: AppColors.expenseRed,
          barWidth: 2,
          dashArray: [4, 3],
          belowBarData: BarAreaData(show: true,
              color: const Color.fromRGBO(198, 40, 40, 0.06)),
          dotData: FlDotData(getDotPainter: (_, __, ___, ____) =>
              FlDotCirclePainter(radius: 3,
                  color: AppColors.expenseRed, strokeWidth: 0)),
        ),
      ],
    ));
  }
}

// ─── Donut Chart (data REAL) ──────────────────────────────────────────────────
class _DonutChart extends StatelessWidget {
  final List<_CatResult> cats;
  final double total;
  final int? touchedIndex;
  final ValueChanged<int?> onTouch;
  const _DonutChart({required this.cats, required this.total,
      required this.touchedIndex, required this.onTouch});

  @override
  Widget build(BuildContext context) => PieChart(PieChartData(
    pieTouchData: PieTouchData(
      touchCallback: (event, response) {
        if (!event.isInterestedForInteractions ||
            response?.touchedSection == null) { onTouch(null); return; }
        onTouch(response!.touchedSection!.touchedSectionIndex);
      },
    ),
    sectionsSpace: 2,
    centerSpaceRadius: 28,
    sections: cats.asMap().entries.map((e) {
      final isTouched = touchedIndex == e.key;
      return PieChartSectionData(
        color: e.value.color,
        value: total > 0 ? e.value.amount / total * 100 : 0,
        title: '',
        radius: isTouched ? 22 : 18,
        borderSide: isTouched
            ? BorderSide(color: e.value.color, width: 2)
            : BorderSide.none,
      );
    }).toList(),
  ));
}

// ─── Category Bar (data REAL) ─────────────────────────────────────────────────
class _CategoryBar extends StatelessWidget {
  final String emoji, label;
  final double amount, pct;
  final Color color;
  const _CategoryBar({required this.emoji, required this.label,
      required this.amount, required this.pct, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      SizedBox(width: 72,
        child: Text('$emoji $label',
            style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
            overflow: TextOverflow.ellipsis)),
      Expanded(child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: LinearProgressIndicator(
          value: (pct / 100).clamp(0.0, 1.0),
          backgroundColor: AppColors.border,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
        ),
      )),
      const SizedBox(width: 8),
      SizedBox(width: 32,
        child: Text('${pct.toInt()}%',
            style: TextStyle(fontSize: 11, color: AppColors.textHint),
            textAlign: TextAlign.right)),
      const SizedBox(width: 6),
      SizedBox(width: 64,
        child: Text(formatRupiah(amount),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
            textAlign: TextAlign.right)),
    ]),
  );
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(title.toUpperCase(),
    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
        color: AppColors.textHint, letterSpacing: 0.5));
}

class _StatCard extends StatelessWidget {
  final Widget child;
  const _StatCard({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border, width: 0.5),
    ),
    child: child,
  );
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _PeriodChip({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: isActive ? Colors.white : const Color.fromRGBO(255, 255, 255, 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(
        fontSize: 12, fontWeight: FontWeight.w600,
        color: isActive ? AppColors.darkNavy : const Color.fromRGBO(255, 255, 255, 0.65),
      )),
    ),
  );
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;
  const _LegendDot({required this.color, required this.label, this.dashed = false});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 10, height: 10,
          decoration: BoxDecoration(color: color,
              borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSec)),
      if (dashed) ...[
        const SizedBox(width: 2),
        Text('- -', style: TextStyle(fontSize: 9, color: AppColors.textHint)),
      ],
    ],
  );
}