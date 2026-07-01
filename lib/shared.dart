import 'package:flutter/material.dart';

// ── Palet warna aplikasi ──────────────────────────────────────────────────────
class AppColors {
  static bool Function()? isDarkModeProvider;
  static bool get isDarkMode => isDarkModeProvider?.call() ?? false;

  static const darkNavy    = Color(0xFF1A1A2E);
  static const navy        = Color(0xFF16213E);
  static const blue        = Color(0xFF0F3460);
  static const incomeGreen = Color(0xFF2E7D32);
  static const expenseRed  = Color(0xFFC62828);
  static const purple      = Color(0xFF7B1FA2);
  static const orange      = Color(0xFFF57C00);
  static const slate       = Color(0xFF546E7A);
  static const blueAccent  = Color(0xFF1E88E5);

  // ✅ Semua warna ikut dark mode
  static Color get incomeBg =>
      isDarkMode ? const Color(0xFF132D15) : const Color(0xFFE8F5E9);
  static Color get expenseBg =>
      isDarkMode ? const Color(0xFF3A1E1E) : const Color(0xFFFFEBEE);
  static Color get surface =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  static Color get bg =>
      isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA);
  static Color get border =>
      isDarkMode ? const Color(0xFF334155) : const Color(0xFFE0E4EE);
  static Color get textPrimary =>
      isDarkMode ? const Color(0xFFF8FAFC) : const Color(0xFF1A1A2E);
  static Color get textSec =>
      isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF888888);
  static Color get textHint =>
      isDarkMode ? const Color(0xFF64748B) : const Color(0xFFBBBBBB);

  // ✅ Warna card & nav ikut dark mode
  static Color get cardBg =>
      isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  static Color get navBg =>
      isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFFFFFFF);
  static Color get activeNav =>
      isDarkMode ? const Color(0xFF64B5F6) : const Color(0xFF0F3460);
  static Color get inactiveNav =>
      isDarkMode ? Colors.white30 : const Color(0xFFBBBBBB);
}

// ── Format Rupiah ─────────────────────────────────────────────────────────────
String formatRupiah(double v) {
  if (v == 0) return 'Rp 0';
  final a = v.abs();
  if (a >= 1e6) return 'Rp ${(a / 1e6).toStringAsFixed(1)}jt';
  if (a >= 1e3) return 'Rp ${(a / 1e3).toStringAsFixed(0)}rb';
  return 'Rp ${a.toStringAsFixed(0)}';
}

// ── Format Tanggal ────────────────────────────────────────────────────────────
String formatDate(DateTime d) {
  const m = ['Jan','Feb','Mar','Apr','Mei','Jun',
              'Jul','Agu','Sep','Okt','Nov','Des'];
  return '${d.day} ${m[d.month-1]}, '
         '${d.hour.toString().padLeft(2,'0')}:'
         '${d.minute.toString().padLeft(2,'0')}';
}

String formatMonth(DateTime d) {
  const m = ['Januari','Februari','Maret','April','Mei','Juni',
              'Juli','Agustus','September','Oktober','November','Desember'];
  return '${m[d.month-1]} ${d.year}';
}

// ── Snackbar ──────────────────────────────────────────────────────────────────
void showSnack(BuildContext ctx, String msg) =>
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.darkNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      duration: const Duration(milliseconds: 2000),
    ));

// ── Bottom Nav ────────────────────────────────────────────────────────────────
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final VoidCallback onHomeTap, onStatisticsTap, onBudgetTap, onProfileTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onHomeTap,
    required this.onStatisticsTap,
    required this.onBudgetTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (Icons.home_rounded,                   'Beranda',   onHomeTap),
      (Icons.bar_chart_rounded,              'Statistik', onStatisticsTap),
      (Icons.account_balance_wallet_outlined,'Anggaran',  onBudgetTap),
      (Icons.person_outline_rounded,         'Profil',    onProfileTap),
    ];

    // ✅ Pakai AppColors.isDarkMode langsung supaya ikut toggle
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navBg,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Row(
        children: List.generate(tabs.length, (i) => _NavBtn(
          icon:   tabs[i].$1,
          label:  tabs[i].$2,
          active: currentIndex == i,
          onTap:  tabs[i].$3,
        )),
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
    final color = active ? AppColors.activeNav : AppColors.inactiveNav;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(
                fontSize: 10, color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
