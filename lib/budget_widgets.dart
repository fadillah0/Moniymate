// lib/budget_widgets.dart
//
// Berisi semua komponen UI halaman Anggaran:
// BudgetHeader, BudgetList, BudgetCard, AddButton, ClearAllButton, AddBudgetSheet.
// Logic data ada di budget_model.dart, widget perakit ada di budget_screen.dart.

import 'package:flutter/material.dart';
import 'budget_model.dart';
import 'main.dart' show TransactionCategory, kExpenseCategories;

// ════════════════════════════════════════════════════════
// HEADER
// ════════════════════════════════════════════════════════
class BudgetHeader extends StatelessWidget {
  final bool isDark;
  const BudgetHeader({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final limit  = budgetState.totalLimit;
    final spent  = budgetState.totalSpent;
    final sisa   = limit - spent;
    final pct    = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    final barClr = pct > 0.8 ? kRed : pct > 0.5 ? kOrange : kBlueAccent;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kNavyDark, kNavyMid],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Manajemen',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 11)),
            const Text('Anggaran 📊',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700)),
          ]),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: kBlueAccent.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: kBlueAccent.withOpacity(0.35), width: 0.5),
            ),
            child: const Text('Pantau Anggaran 🎯',
                style: TextStyle(
                    color: kBlueAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 16),
        const Text('TOTAL ANGGARAN BULAN INI',
            style: TextStyle(
                color: Color(0xFF8888AA),
                fontSize: 11,
                letterSpacing: 0.5)),
        const SizedBox(height: 4),
        Text(fmtRp(limit),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5)),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: Colors.white.withOpacity(0.12),
            valueColor: AlwaysStoppedAnimation<Color>(barClr),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          _chip('Terpakai', fmtRp(spent), kRed),
          const SizedBox(width: 12),
          _chip('Sisa', fmtRp(sisa.abs()), kGreen),
          const Spacer(),
          if (limit > 0)
            Text('${(pct * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                    color: Colors.white60, fontSize: 12)),
        ]),
      ]),
    );
  }

  Widget _chip(String label, String val, Color color) =>
      Row(children: [
        Container(
            width: 8,
            height: 8,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text('$label: $val',
            style: const TextStyle(
                color: Color(0xFF8888AA), fontSize: 11)),
      ]);
}

// ════════════════════════════════════════════════════════
// BUDGET LIST
// ════════════════════════════════════════════════════════
class BudgetList extends StatelessWidget {
  final bool isDark;
  const BudgetList({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final budgets = budgetState.budgets;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Row(children: [
          Text('ANGGARAN PER KATEGORI',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: kTextMuted,
                  letterSpacing: 0.8)),
          const Spacer(),
          Text('${budgets.length} kategori',
              style: const TextStyle(
                  fontSize: 11, color: kTextMuted)),
        ]),
      ),
      if (budgets.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Column(children: [
            Text('💼', style: TextStyle(fontSize: 40)),
            SizedBox(height: 10),
            Text(
              'Belum ada anggaran.\nTekan + Tambah Anggaran!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: kTextMuted, fontSize: 13, height: 1.6),
            ),
          ]),
        )
      else
        ...budgets.map((b) => BudgetCard(budget: b, isDark: isDark)),
    ]);
  }
}

// ════════════════════════════════════════════════════════
// BUDGET CARD
// ════════════════════════════════════════════════════════
class BudgetCard extends StatelessWidget {
  final Budget budget;
  final bool isDark;
  const BudgetCard({super.key, required this.budget, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final spent  = budgetState.spentFor(budget.categoryId);
    final sisa   = budget.limit - spent;
    final pct    = budget.limit > 0
        ? (spent / budget.limit).clamp(0.0, 1.0)
        : 0.0;
    final over   = spent > budget.limit;
    final pctInt = (pct * 100).toStringAsFixed(0);
    final card   = isDark ? kCardDark : Colors.white;
    final border = isDark ? kBorderDark : const Color(0xFFE5E7EB);
    final txt    = isDark ? Colors.white : const Color(0xFF111827);
    final Color barColor = over ? kRed : pct > 0.8 ? kOrange : kGreen;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Dismissible(
        key: Key(budget.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async => await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: card,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Text('Hapus Anggaran?',
                style: TextStyle(
                    color: txt, fontWeight: FontWeight.w700)),
            content: Text(
              'Anggaran ${budget.category.label} akan dihapus permanen.',
              style: const TextStyle(
                  color: kTextMuted, fontSize: 13)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal',
                    style: TextStyle(color: kTextMuted)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kRed,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Hapus',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ?? false,
        onDismissed: (_) async {
          await budgetState.deleteBudget(budget.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text('Anggaran ${budget.category.label} dihapus'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: kNavyDark,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ));
          }
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: kRed.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_outline, color: kRed, size: 24),
              SizedBox(height: 4),
              Text('Hapus',
                  style: TextStyle(
                      color: kRed,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        child: GestureDetector(
          onTap: () => _showEditSheet(context, budget, isDark),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: over ? kRed.withOpacity(0.4) : border,
                width: 0.5,
              ),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6)
                    ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: barColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(budget.category.emoji,
                      style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(budget.category.label,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: txt)),
                        Text(
                            'Limit Rp ${addDots(budget.limit.toStringAsFixed(0))}',
                            style: const TextStyle(
                                fontSize: 11, color: kTextMuted)),
                      ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(over ? 'Melebihi!' : fmtRp(sisa),
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: barColor)),
                  Text(over ? 'batas limit' : 'tersisa',
                      style: const TextStyle(
                          fontSize: 10, color: kTextMuted)),
                ]),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 6,
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.08)
                      : const Color(0xFFE5E7EB),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: barColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$pctInt% terpakai',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: barColor)),
                ),
                const Spacer(),
                Text(
                  'Rp ${addDots(spent.toStringAsFixed(0))} / Rp ${addDots(budget.limit.toStringAsFixed(0))}',
                  style: const TextStyle(
                      fontSize: 11, color: kTextMuted),
                ),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: const [
                Icon(Icons.swipe_left_alt_rounded,
                    size: 12, color: kTextMuted),
                SizedBox(width: 3),
                Text('Geser kiri untuk hapus',
                    style:
                        TextStyle(fontSize: 10, color: kTextMuted)),
                SizedBox(width: 10),
                Icon(Icons.touch_app_outlined,
                    size: 12, color: kTextMuted),
                SizedBox(width: 3),
                Text('Tap untuk edit',
                    style:
                        TextStyle(fontSize: 10, color: kTextMuted)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  // ── Edit limit sheet ───────────────────────────────────────────────────
  void _showEditSheet(BuildContext ctx, Budget b, bool isDark) {
    final ctrl = TextEditingController(
        text: addDots(b.limit.toStringAsFixed(0)));
    final card = isDark ? kCardDark : Colors.white;
    final txt  = isDark ? Colors.white : const Color(0xFF111827);

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: card,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child:
              Column(mainAxisSize: MainAxisSize.min, children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white24
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Text(b.category.emoji,
                  style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Text('Edit Anggaran ${b.category.label}',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: txt)),
            ]),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandFormatter()],
              autofocus: true,
              style: TextStyle(color: txt),
              decoration: InputDecoration(
                labelText: 'Limit Baru (Rp)',
                labelStyle:
                    const TextStyle(color: kTextMuted),
                hintText: 'Contoh: 500.000',
                hintStyle:
                    const TextStyle(color: kTextMuted),
                prefixText: 'Rp ',
                prefixStyle: TextStyle(color: txt),
                filled: true,
                fillColor: isDark
                    ? kBorderDark
                    : const Color(0xFFF9FAFB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF2A2A4A)
                          : const Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF2A2A4A)
                          : const Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: kBlueAccent),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isDark
                              ? const Color(0xFF2A2A4A)
                              : const Color(0xFFE5E7EB)),
                    ),
                    child: const Text('Batal',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: kTextMuted,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final newLimit = double.tryParse(
                        ctrl.text.replaceAll('.', ''));
                    if (newLimit == null || newLimit <= 0) {
                      ScaffoldMessenger.of(ctx)
                          .showSnackBar(const SnackBar(
                        content: Text(
                            'Masukkan limit yang valid!'),
                      ));
                      return;
                    }
                    await budgetState.updateLimit(b.id, newLimit);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(ctx)
                          .showSnackBar(SnackBar(
                        content: Text(
                            'Limit ${b.category.label} diperbarui ✅'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: kNavyDark,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12)),
                      ));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 13),
                    decoration: BoxDecoration(
                      color: kBlueAccent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color:
                              kBlueAccent.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: const Text('Simpan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// TOMBOL TAMBAH
// ════════════════════════════════════════════════════════
class AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const AddButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: kBlueAccent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: kBlueAccent.withOpacity(0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Tambah Anggaran',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}

// ════════════════════════════════════════════════════════
// TOMBOL HAPUS SEMUA
// ════════════════════════════════════════════════════════
class ClearAllButton extends StatelessWidget {
  final VoidCallback onTap;
  const ClearAllButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: kRed.withOpacity(0.4), width: 0.5),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_sweep_outlined,
                    color: kRed, size: 18),
                SizedBox(width: 8),
                Text('Hapus Semua Anggaran',
                    style: TextStyle(
                        color: kRed,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
}

// ════════════════════════════════════════════════════════
// ADD BUDGET SHEET
// ════════════════════════════════════════════════════════
class AddBudgetSheet extends StatefulWidget {
  final bool isDark;
  const AddBudgetSheet({super.key, required this.isDark});
  @override
  State<AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<AddBudgetSheet> {
  final _limitCtrl = TextEditingController();
  TransactionCategory? _selectedCat;
  bool _saving = false;

  @override
  void dispose() {
    _limitCtrl.dispose();
    super.dispose();
  }

  List<TransactionCategory> get _availableCats => kExpenseCategories
      .where((c) => !budgetState.hasCategory(c.id))
      .toList();

  Future<void> _save() async {
    final limit = double.tryParse(
        _limitCtrl.text.replaceAll('.', ''));
    if (limit == null || limit <= 0) {
      _snack('Masukkan limit yang valid!');
      return;
    }
    if (_selectedCat == null) {
      _snack('Pilih kategori dulu!');
      return;
    }
    setState(() => _saving = true);
    await budgetState.addBudget(
        Budget(categoryId: _selectedCat!.id, limit: limit));
    setState(() => _saving = false);
    if (mounted) {
      Navigator.pop(context);
      _snack(
          'Anggaran ${_selectedCat!.label} berhasil ditambahkan! ✅');
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kNavyDark,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ));

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final card   = isDark ? kCardDark : Colors.white;
    final txt    = isDark ? Colors.white : const Color(0xFF111827);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final cats   = _availableCats;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.15)
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Tambah Anggaran',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: txt)),
              const SizedBox(height: 16),
              TextField(
                controller: _limitCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandFormatter()],
                style: TextStyle(color: txt),
                decoration: InputDecoration(
                  labelText: 'Batas Anggaran (Rp)',
                  labelStyle:
                      const TextStyle(color: kTextMuted),
                  hintText: 'Contoh: 500.000',
                  hintStyle:
                      const TextStyle(color: kTextMuted),
                  prefixText: 'Rp ',
                  prefixStyle: TextStyle(color: txt),
                  filled: true,
                  fillColor: isDark
                      ? kBorderDark
                      : const Color(0xFFF9FAFB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF2A2A4A)
                            : const Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF2A2A4A)
                            : const Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: kBlueAccent),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Pilih Kategori',
                  style: TextStyle(
                      fontSize: 12,
                      color: kTextMuted,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              if (cats.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: kGreen.withOpacity(0.3)),
                  ),
                  child: const Row(children: [
                    Icon(Icons.check_circle_outline,
                        color: kGreen, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Semua kategori sudah punya anggaran.',
                        style: TextStyle(
                            fontSize: 13, color: kGreen),
                      ),
                    ),
                  ]),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 1.0,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: cats.length,
                  itemBuilder: (_, i) {
                    final cat = cats[i];
                    final sel = _selectedCat?.id == cat.id;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCat = cat),
                      child: Container(
                        decoration: BoxDecoration(
                          color: sel
                              ? kBlueAccent.withOpacity(0.15)
                              : (isDark
                                  ? const Color(0xFF1A1A30)
                                  : const Color(0xFFF9FAFB)),
                          borderRadius:
                              BorderRadius.circular(10),
                          border: Border.all(
                            color: sel
                                ? kBlueAccent
                                : (isDark
                                    ? const Color(0xFF2A2A4A)
                                    : const Color(0xFFE5E7EB)),
                            width: sel ? 1.5 : 0.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Text(cat.emoji,
                                style: const TextStyle(
                                    fontSize: 20)),
                            const SizedBox(height: 2),
                            Text(cat.label,
                                overflow:
                                    TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: sel
                                      ? kBlueAccent
                                      : (isDark
                                          ? Colors.white60
                                          : const Color(
                                              0xFF9CA3AF)),
                                  fontWeight: sel
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: (cats.isEmpty || _saving) ? null : _save,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: (cats.isEmpty || _saving)
                        ? kBlueAccent.withOpacity(0.3)
                        : kBlueAccent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: cats.isEmpty
                        ? []
                        : [
                            BoxShadow(
                                color: kBlueAccent
                                    .withOpacity(0.3),
                                blurRadius: 8)
                          ],
                  ),
                  child: _saving
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2),
                          ),
                        )
                      : const Text('Simpan Anggaran',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: isDark
                            ? const Color(0xFF2A2A4A)
                            : const Color(0xFFE5E7EB)),
                  ),
                  child: Text('Batal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: kTextMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}