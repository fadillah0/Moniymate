import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_application_1/shared/shared.dart';
import 'package:flutter_application_1/screens/budget_screen.dart' show BudgetScreen;
import 'package:flutter_application_1/app_state.dart' show appState;
import 'package:flutter_application_1/models/app_models.dart' show TransactionType, Transaction, kExpenseCategories;
import 'package:flutter_application_1/screens/profile_screen.dart' show buildProfileScreen;
part 'package:flutter_application_1/widgets/statistics_widgets.dart';
part 'package:flutter_application_1/models/statistics_models.dart';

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
      ]),
    );
  }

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