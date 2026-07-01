// lib/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/statistics_screen.dart';
import 'package:flutter_application_1/profile_screen.dart' show buildProfileScreen, notifState;
import 'package:flutter_application_1/budget_screen.dart';

// ════════════════════════════════════════════════════════
// HOME SCREEN
// ════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _filterMonth;

  List<Transaction> get _filteredTxs {
    if (_filterMonth == null) return appState.transactions;
    return appState.txOfMonth(_filterMonth!.year, _filterMonth!.month);
  }

  double get _filteredIncome  => _filteredTxs.where((t) => t.type == TransactionType.income).fold(0.0, (s, t) => s + t.amount);
  double get _filteredExpense => _filteredTxs.where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount);
  double get _filteredBalance => _filteredIncome - _filteredExpense;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, notifState]),
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            _HomeAppBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(children: [
                  _buildBalanceCard(),
                  _buildActionRow(),
                  const SizedBox(height: 16),
                  if (notifState.tips) _TipsCard(),
                  _buildSummarySection(),
                  const SizedBox(height: 4),
                  _buildMonthFilter(),
                  _buildTransactionList(),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ]),
        ),
        bottomNavigationBar: const _BottomNav(currentIndex: 0),
      ),
    );
  }

  Widget _buildBalanceCard() {
    final inc = _filterMonth == null ? appState.totalIncome  : _filteredIncome;
    final exp = _filterMonth == null ? appState.totalExpense : _filteredExpense;
    final bal = _filterMonth == null ? appState.balance      : _filteredBalance;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.darkNavy, AppColors.navy, AppColors.blue]),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          _filterMonth == null ? 'TOTAL SALDO' : 'SALDO ${formatMonth(_filterMonth!).toUpperCase()}',
          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11,
              letterSpacing: 1.0, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Text(formatRupiah(bal), style: const TextStyle(color: Colors.white,
            fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _BalChip(label: 'Pemasukan',
              dotColor: const Color(0xFF4CAF50), value: formatRupiah(inc))),
          const SizedBox(width: 12),
          Expanded(child: _BalChip(label: 'Pengeluaran',
              dotColor: const Color(0xFFF44336), value: formatRupiah(exp))),
        ]),
      ]),
    );
  }

  Widget _buildActionRow() => Padding(
  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
  child: Row(children: [
    Expanded(child: _ActionBtn(label: 'Masuk',
        icon: Icons.arrow_downward_rounded,
        bg: AppColors.incomeBg, fg: AppColors.incomeGreen,
        onTap: () => _openSheet(context, TransactionType.income))),
    const SizedBox(width: 10),
    Expanded(child: _ActionBtn(label: 'Keluar',
        icon: Icons.arrow_upward_rounded,
        bg: AppColors.expenseBg, fg: AppColors.expenseRed,
        onTap: () => _openSheet(context, TransactionType.expense))),
  ]),
);

  void _openSheet(BuildContext ctx, TransactionType type) {
    showModalBottomSheet(context: ctx, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTransactionSheet(initialType: type));
  }

  Widget _buildSummarySection() {
    final pct     = appState.savingPct;
    final top     = appState.topExpense;
    final now     = DateTime.now();
    final last    = DateTime(now.year, now.month - 1);
    final lastBal = appState.balanceOfMonth(last.year, last.month);
    final thisBal = appState.balanceOfMonth(now.year, now.month);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text('Ringkasan Bulan Ini',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          Expanded(child: _SummCard(label: 'Saldo Bulan Ini',
              value: formatRupiah(thisBal),
              sub: 'Bulan lalu: ${formatRupiah(lastBal)}',
              valueColor: thisBal >= 0 ? AppColors.incomeGreen : AppColors.expenseRed)),
          const SizedBox(width: 10),
          Expanded(child: _SummCard(label: 'Tabungan',
              value: '${pct.toStringAsFixed(0)}%',
              sub: 'dari pemasukan',
              valueColor: pct >= 0 ? AppColors.incomeGreen : AppColors.expenseRed)),
        ]),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          Expanded(child: _SummCard(label: 'Pengeluaran Terbesar',
              value: top != null ? formatRupiah(top.amount) : '-',
              sub: top != null ? '${top.category.emoji} ${top.category.label}' : '-',
              valueColor: AppColors.expenseRed)),
          const SizedBox(width: 10),
          Expanded(child: _SummCard(label: 'Total Transaksi',
              value: '${appState.txCount}',
              sub: 'semua waktu',
              valueColor: const Color(0xFF1565C0))),
        ]),
      ),
    ]);
  }

  Widget _buildMonthFilter() {
    final months = appState.monthsWithData;
    if (months.isEmpty) return const SizedBox();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Row(children: [
          Text('Filter Bulan', style: TextStyle(fontSize: 13,
              fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const Spacer(),
          if (_filterMonth != null)
            GestureDetector(
              onTap: () => setState(() => _filterMonth = null),
              child: Text('Lihat Semua', style: TextStyle(
                  fontSize: 12, color: AppColors.blue, fontWeight: FontWeight.w500)),
            ),
        ]),
      ),
      SizedBox(height: 36, child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: months.map((m) {
          final isActive = _filterMonth?.year == m.year && _filterMonth?.month == m.month;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _filterMonth = isActive ? null : m),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.darkNavy : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: isActive ? AppColors.darkNavy : AppColors.border, width: 1),
                ),
                child: Text(formatMonth(m), style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isActive ? Colors.white : AppColors.textSec)),
              ),
            ),
          );
        }).toList(),
      )),
      const SizedBox(height: 8),
    ]);
  }

  Widget _buildTransactionList() {
    final txs = _filteredTxs;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Riwayat Transaksi', style: TextStyle(fontSize: 15,
              fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          if (txs.isNotEmpty)
            Text('${txs.length} transaksi',
                style: TextStyle(fontSize: 12, color: AppColors.textSec)),
        ]),
      ),
      if (txs.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(children: [
            const Text('🧾', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            Text(
              _filterMonth == null
                  ? 'Belum ada transaksi.\nTambahkan transaksi pertama!'
                  : 'Tidak ada transaksi di ${formatMonth(_filterMonth!)}',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textHint, fontSize: 13, height: 1.6)),
          ]),
        )
      else
        ...txs.take(50).map((tx) => _TxItem(tx: tx)),
    ]);
  }
}

// ════════════════════════════════════════════════════════
// TIPS CARD
// ════════════════════════════════════════════════════════
const _kTips = [
  'Catat setiap pengeluaran sekecil apapun untuk kontrol keuangan lebih baik.',
  'Idealnya tabungan minimal 20% dari pemasukan tiap bulan.',
  'Buat anggaran per kategori untuk menghindari pengeluaran berlebihan.',
  'Aktifkan pengingat anggaran agar tidak melebihi batas pengeluaran.',
  'Kelola setiap transaksi, bangun setiap impian.',
  'Pisahkan kebutuhan dan keinginan sebelum membeli sesuatu.',
  'Evaluasi pengeluaran tiap akhir bulan untuk perbaikan ke depan.',
];

class _TipsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tip    = _kTips[DateTime.now().day % _kTips.length];
    final isDark = appState.isDarkMode;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E3A5F).withOpacity(0.5) : const Color(0xFFE8F4FD),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? const Color(0xFF3B82F6).withOpacity(0.3) : const Color(0xFF90CAF9),
            width: 0.5),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('💡', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tips Keuangan Hari Ini',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.3,
                color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1565C0))),
            const SizedBox(height: 4),
            Text(tip, style: TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.5)),
          ])),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// BOTTOM NAV
// ════════════════════════════════════════════════════════
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
        child: Row(children: [
          _NavBtn(icon: Icons.home_rounded, label: 'Beranda', active: currentIndex == 0,
              onTap: () { if (currentIndex != 0) Navigator.pop(context); }),
          _NavBtn(icon: Icons.bar_chart_rounded, label: 'Statistik', active: currentIndex == 1,
              onTap: () { if (currentIndex != 1) Navigator.push(context, MaterialPageRoute(builder: (_) => StatisticsScreen())); }),
          _NavBtn(icon: Icons.account_balance_wallet_outlined, label: 'Anggaran', active: currentIndex == 2,
              onTap: () { if (currentIndex != 2) Navigator.push(context, MaterialPageRoute(builder: (_) => BudgetScreen())); }),
          _NavBtn(icon: Icons.person_outline_rounded, label: 'Profil', active: currentIndex == 3,
              onTap: () { if (currentIndex != 3) Navigator.push(context, MaterialPageRoute(builder: (ctx) => buildProfileScreen())); }),
        ]),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.label,
      required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.blue : AppColors.textHint;
    return Expanded(
      child: GestureDetector(
        onTap: onTap, behavior: HitTestBehavior.opaque,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// HOME WIDGETS
// ════════════════════════════════════════════════════════
class _HomeAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.darkNavy,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(children: [
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hai, Intan 👋',
            style: TextStyle(color: Colors.white, fontSize: 16,
                fontWeight: FontWeight.w700)),
          SizedBox(height: 1),
          Text('MoneyMate 💰',
            style: TextStyle(color: Color.fromRGBO(255,255,255,0.50), fontSize: 11)),
        ],
      ),
      const Spacer(),
      ListenableBuilder(
        listenable: notifState,
        builder: (_, __) => GestureDetector(
          onTap: () => _showNotifPanel(context),
          child: Stack(children: [
            Container(width: 32, height: 32,
              decoration: const BoxDecoration(shape: BoxShape.circle,
                  color: Color.fromRGBO(255,255,255,0.15)),
              child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 18)),
            if (notifState.transaksi || notifState.anggaran)
              Positioned(right: 0, top: 0,
                child: Container(width: 8, height: 8,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF87171), shape: BoxShape.circle))),
          ]),
        ),
      ),
    ]),
  );

  void _showNotifPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border,
                borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 16),
          Text('Status Notifikasi', style: TextStyle(fontSize: 16,
              fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          _notifRow(context, '🔔', 'Notifikasi Transaksi',
              notifState.transaksi ? 'Aktif — diberi tahu saat transaksi dicatat.' : 'Nonaktif'),
          const SizedBox(height: 10),
          _notifRow(context, '💼', 'Peringatan Anggaran',
              notifState.anggaran ? 'Aktif — peringatan muncul saat anggaran hampir habis.' : 'Nonaktif'),
          const SizedBox(height: 10),
          _notifRow(context, '💡', 'Tips Keuangan',
              notifState.tips ? 'Aktif — tips muncul di beranda setiap hari.' : 'Nonaktif'),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => buildProfileScreen()));
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(color: AppColors.darkNavy,
                  borderRadius: BorderRadius.circular(12)),
              child: const Text('Atur Notifikasi di Profil →',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _notifRow(BuildContext context, String emoji, String title, String status) {
    final isActive = status.startsWith('Aktif');
    return Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 18)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 13,
            fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        Text(status, style: TextStyle(fontSize: 11,
            color: isActive ? const Color(0xFF4ADE80) : AppColors.textHint)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF4ADE80).withOpacity(0.12)
              : AppColors.border.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(isActive ? 'ON' : 'OFF',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                color: isActive ? const Color(0xFF4ADE80) : AppColors.textHint)),
      ),
    ]);
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bg, fg;
  final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.icon,
      required this.bg, required this.fg, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Icon(icon, color: fg, size: 22),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class _SummCard extends StatelessWidget {
  final String label, value;
  final String? sub;
  final Color valueColor;
  const _SummCard({required this.label, required this.value,
      required this.valueColor, this.sub});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSec)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
          color: valueColor), overflow: TextOverflow.ellipsis),
      if (sub != null) ...[
        const SizedBox(height: 2),
        Text(sub!, style: TextStyle(fontSize: 10, color: AppColors.textHint)),
      ],
    ]),
  );
}

class _BalChip extends StatelessWidget {
  final String label, value;
  final Color dotColor;
  const _BalChip({required this.label, required this.dotColor, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: const Color.fromRGBO(255,255,255,0.1),
        borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 7, height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(
            color: Color.fromRGBO(255,255,255,0.6), fontSize: 11)),
      ]),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(
          color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _TxItem extends StatelessWidget {
  final Transaction tx;
  const _TxItem({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == TransactionType.income;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Dismissible(
        key: Key(tx.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) {
          appState.deleteTransaction(tx.id);
          showSnack(context, 'Transaksi dihapus');
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(color: AppColors.expenseBg,
              borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.delete_outline, color: AppColors.expenseRed)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 0.5)),
          child: Row(children: [
            Container(width: 40, height: 40, alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: isIncome ? AppColors.incomeBg : AppColors.expenseBg,
                  borderRadius: BorderRadius.circular(12)),
              child: Text(tx.category.emoji, style: const TextStyle(fontSize: 20))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tx.description, style: TextStyle(fontSize: 14,
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  overflow: TextOverflow.ellipsis),
              Text('${tx.category.label} · ${formatDate(tx.date)}',
                  style: TextStyle(fontSize: 11, color: AppColors.textSec)),
            ])),
            Text('${isIncome ? '+' : '-'}${formatRupiah(tx.amount)}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                    color: isIncome ? AppColors.incomeGreen : AppColors.expenseRed)),
          ]),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// ADD TRANSACTION SHEET
// ════════════════════════════════════════════════════════
class _AddTransactionSheet extends StatefulWidget {
  final TransactionType initialType;
  const _AddTransactionSheet({required this.initialType});
  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  late TransactionType _type;
  final _amountCtrl = TextEditingController();
  final _descCtrl   = TextEditingController();
  TransactionCategory? _selectedCat;

  @override
  void initState() { super.initState(); _type = widget.initialType; }

  @override
  void dispose() { _amountCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  List<TransactionCategory> get _cats =>
      _type == TransactionType.income ? kIncomeCategories : kExpenseCategories;

  String _formatThousand(String raw) {
    if (raw.isEmpty) return '';
    final digits = raw.replaceAll('.', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  Future<void> _save() async {
    final clean = _amountCtrl.text.replaceAll('.', '').trim();
    final amt   = double.tryParse(clean);
    if (amt == null || amt <= 0) { showSnack(context, 'Masukkan jumlah yang valid!'); return; }
    if (_descCtrl.text.trim().isEmpty) { showSnack(context, 'Masukkan deskripsi!'); return; }
    if (_selectedCat == null) { showSnack(context, 'Pilih kategori!'); return; }

    await appState.addTransaction(Transaction(
        type: _type, amount: amt,
        description: _descCtrl.text.trim(),
        category: _selectedCat!, date: DateTime.now()));

    if (!mounted) return;
    Navigator.pop(context);

    if (notifState.transaksi) {
      final label = _type == TransactionType.income ? 'Pemasukan' : 'Pengeluaran';
      showSnack(context, '✅ $label ${formatRupiah(amt)} berhasil dicatat!');
    }

    if (_type == TransactionType.expense && notifState.anggaran) {
      final catId  = _selectedCat!.id;
      final budget = budgetState.budgets.where((b) => b.category.id == catId).firstOrNull;
      if (budget != null) {
        final spent = budgetState.spentFor(catId);
        final pct   = spent / budget.limit;
        final msg   = pct >= 1.0
            ? '🚨 Anggaran ${_selectedCat!.label} sudah melebihi batas!'
            : pct >= 0.8
                ? '⚠️ Anggaran ${_selectedCat!.label} sudah ${(pct * 100).toStringAsFixed(0)}% terpakai!'
                : null;
        if (msg != null) {
          Future.delayed(const Duration(milliseconds: 400), () {
            if (context.mounted) showSnack(context, msg);
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = _type == TransactionType.income;
    final bottom   = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        decoration: BoxDecoration(color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.border,
                    borderRadius: BorderRadius.circular(4)))),
            const SizedBox(height: 16),
            Text(isIncome ? 'Tambah Pemasukan' : 'Tambah Pengeluaran',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            Row(children: [
              _TypeTab(label: 'Pemasukan', icon: Icons.arrow_downward_rounded,
                  isActive: _type == TransactionType.income,
                  activeColor: AppColors.incomeGreen, activeBg: AppColors.incomeBg,
                  onTap: () => setState(() { _type = TransactionType.income; _selectedCat = null; })),
              const SizedBox(width: 8),
              _TypeTab(label: 'Pengeluaran', icon: Icons.arrow_upward_rounded,
                  isActive: _type == TransactionType.expense,
                  activeColor: AppColors.expenseRed, activeBg: AppColors.expenseBg,
                  onTap: () => setState(() { _type = TransactionType.expense; _selectedCat = null; })),
            ]),
            const SizedBox(height: 14),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(color: AppColors.textPrimary),
              onChanged: (val) {
                final formatted = _formatThousand(val);
                if (formatted != val) {
                  _amountCtrl.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(offset: formatted.length),
                  );
                }
              },
              decoration: InputDecoration(
                labelText: 'Jumlah (Rp)', hintText: '0', prefixText: 'Rp ',
                filled: true, fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border, width: 1.5)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColors.border, width: 1.5)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.blue, width: 1.5)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(controller: _descCtrl,
                style: TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Deskripsi', hintText: 'Misal: Uang makan siang',
                  filled: true, fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.border, width: 1.5)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.border, width: 1.5)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.blue, width: 1.5)),
                )),
            const SizedBox(height: 12),
            Text('Kategori', style: TextStyle(fontSize: 12, color: AppColors.textSec)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4, childAspectRatio: 1.0,
                  mainAxisSpacing: 8, crossAxisSpacing: 8),
              itemCount: _cats.length,
              itemBuilder: (_, i) {
                final cat   = _cats[i];
                final isSel = _selectedCat?.id == cat.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCat = cat),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSel ? const Color(0xFFE3F2FD) : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: isSel ? AppColors.blue : AppColors.border, width: 1.5)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 2),
                      Text(cat.label, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10,
                              color: isSel ? AppColors.blue : AppColors.textSec,
                              fontWeight: isSel ? FontWeight.w600 : FontWeight.w400)),
                    ]),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text('Simpan Transaksi')),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSec,
                side: BorderSide(color: AppColors.border, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 12)),
              child: const Text('Batal',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          ],
        )),
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final Color activeColor, activeBg;
  final VoidCallback onTap;
  const _TypeTab({required this.label, required this.icon, required this.isActive,
      required this.activeColor, required this.activeBg, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? activeBg : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isActive ? activeColor : Colors.transparent, width: 1.5)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 14, color: isActive ? activeColor : AppColors.textHint),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
              color: isActive ? activeColor : AppColors.textHint)),
        ]),
      ),
    ),
  );
}