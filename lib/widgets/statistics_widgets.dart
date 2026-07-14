part of 'package:flutter_application_1/screens/statistics_screen.dart';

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