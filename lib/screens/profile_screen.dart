// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/shared/shared.dart';
import 'package:flutter_application_1/app_state.dart' show appState;
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/screens/statistics_screen.dart' show StatisticsScreen;
import 'package:flutter_application_1/models/budget_model.dart' show budgetState;
import 'package:flutter_application_1/screens/budget_screen.dart' show BudgetScreen;
import '../models/profile_model.dart' as profileModel;

Widget buildProfileScreen() => const ProfileScreen();

// ════════════════════════════════════════════════════════
// THEME HELPER — akses warna dark/light lewat satu objek
// ════════════════════════════════════════════════════════
class _T {
  final bool dark;
  const _T(this.dark);

  Color get bg     => dark ? const Color(0xFF0D1117) : const Color(0xFFF2F4F8);
  Color get card   => dark ? const Color(0xFF161B22) : Colors.white;
  Color get txt    => dark ? Colors.white : const Color(0xFF111827);
  Color get sub    => dark ? const Color(0xFF8090A8) : const Color(0xFF9CA3AF);
  Color get border => dark ? const Color(0x1AFFFFFF) : const Color(0xFFE5E7EB);

  static const blue   = Color(0xFF4F8EF7);
  static const purple = Color(0xFF7C3AED);
  static const red    = Color(0xFFF87171);
  static const muted  = Color(0xFF8090A8);
  static const headerGrad = LinearGradient(
    colors: [Color(0xFF0B1736), Color(0xFF0F2554), Color(0xFF1E3A5F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

// ════════════════════════════════════════════════════════
// PROFILE SCREEN
// ════════════════════════════════════════════════════════
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, profileModel.profileState, budgetState]),
      builder: (context, _) {
        final t = _T(appState.isDarkMode);
        final p = profileModel.profileState.profile;
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(child: Column(children: [
            Expanded(child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(children: [
                _buildHeader(p, t),
                const SizedBox(height: 20),

                // ── PREFERENSI ───────────────────────────────────────
                _sectionLabel('PREFERENSI', t),
                _menuCard(t, [
                  ListenableBuilder(
                    listenable: appState,
                    builder: (_, __) => _switchTile(t,
                      icon: Icons.dark_mode_outlined,
                      iconColor: _T.blue,
                      title: 'Mode Gelap',
                      value: appState.isDarkMode,
                      onChanged: (v) => appState.toggleDarkMode(v)),
                  ),
                  _divider(t),
                  _menuTile(t,
                    icon: Icons.info_outline_rounded,
                    iconColor: _T.muted,
                    title: 'Tentang Aplikasi',
                    subtitle: 'MoneyMate v1.0.0',
                    onTap: () => _showAbout(context, t)),
                ]),

                const SizedBox(height: 24),

                // ── TOMBOL KELUAR ────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () => _showLogoutDialog(context, t),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: _T.red.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: _T.red.withOpacity(0.45), width: 1),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded, color: _T.red, size: 20),
                          SizedBox(width: 8),
                          Text('Keluar dari Akun',
                            style: TextStyle(color: _T.red, fontSize: 15,
                                fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Text('MoneyMate v1.0.0',
                    style: TextStyle(color: t.sub, fontSize: 11)),
                const SizedBox(height: 40),
              ]),
            )),
            _buildBottomNav(context),
          ])),
        );
      },
    );
  }

  // ══ Header dengan avatar & statistik ══
  Widget _buildHeader(profileModel.UserProfile p, _T t) {
    final initials = p.name.trim().isEmpty
        ? 'IF'
        : p.name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase();

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: _T.headerGrad),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(children: [
        // Judul halaman
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Akun saya',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 11)),
          const Text('Profil',
              style: TextStyle(color: Colors.white, fontSize: 22,
                  fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 24),

        // Avatar inisial
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
                colors: [_T.blue, _T.purple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            border: Border.all(
                color: Colors.white.withOpacity(0.25), width: 2.5),
            boxShadow: [BoxShadow(
                color: _T.blue.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6))],
          ),
          child: Center(child: Text(initials,
              style: const TextStyle(color: Colors.white, fontSize: 26,
                  fontWeight: FontWeight.w700))),
        ),
        const SizedBox(height: 12),

        Text(p.name,
            style: const TextStyle(color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(p.birthDate,
            style: TextStyle(
                color: Colors.white.withOpacity(0.55), fontSize: 12)),
        const SizedBox(height: 24),

        // Statistik ringkas
        ListenableBuilder(
          listenable: Listenable.merge([appState, budgetState]),
          builder: (_, __) => Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: Colors.white.withOpacity(0.1), width: 0.5),
            ),
            child: Row(children: [
              _statCell('${appState.txCount}', 'Transaksi'),
              Container(width: 0.5, height: 28,
                  color: Colors.white.withOpacity(0.12)),
              _statCell('${budgetState.budgets.length}', 'Anggaran'),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _statCell(String v, String l) => Expanded(
    child: Column(children: [
      Text(v, style: const TextStyle(color: Colors.white,
          fontWeight: FontWeight.w700, fontSize: 18)),
      const SizedBox(height: 3),
      Text(l, style: const TextStyle(color: Colors.white54, fontSize: 10)),
    ]),
  );

  // ══ Komponen UI kecil ══

  Widget _sectionLabel(String label, _T t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
    child: Align(alignment: Alignment.centerLeft,
      child: Text(label, style: TextStyle(color: t.sub, fontSize: 10,
          fontWeight: FontWeight.w700, letterSpacing: 1.0))),
  );

  Widget _menuCard(_T t, List<Widget> children) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.border, width: 0.5),
        boxShadow: t.dark ? [] : [BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(children: children)),
    ),
  );

  Widget _menuTile(_T t, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(width: 38, height: 38,
          decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, color: iconColor, size: 19)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(title, style: TextStyle(fontSize: 14,
              fontWeight: FontWeight.w600, color: t.txt)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 11, color: t.sub),
                overflow: TextOverflow.ellipsis),
          ],
        ])),
        Icon(Icons.chevron_right_rounded, size: 20, color: t.sub),
      ]),
    ),
  );

  Widget _switchTile(_T t, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(children: [
      Container(width: 38, height: 38,
        decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: iconColor, size: 19)),
      const SizedBox(width: 14),
      Expanded(child: Text(title, style: TextStyle(fontSize: 14,
          fontWeight: FontWeight.w600, color: t.txt))),
      Switch(value: value, onChanged: onChanged, activeColor: _T.blue),
    ]),
  );

  Widget _divider(_T t) => Divider(
      height: 1, thickness: 0.5,
      color: t.border, indent: 68, endIndent: 16);

  // ══ Dialog & navigasi ══

  void _showAbout(BuildContext context, _T t) => showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: t.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('MoneyMate 💰', style: TextStyle(color: t.txt,
          fontSize: 18, fontWeight: FontWeight.w700)),
      content: Text(
          'Versi 1.0.0\n\nAplikasi manajemen keuangan pribadi.\nDibuat dengan Flutter ❤️',
          style: TextStyle(color: t.sub, height: 1.7, fontSize: 13)),
      actions: [TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup',
              style: TextStyle(color: _T.blue)))],
    ));

  void _showLogoutDialog(BuildContext context, _T t) => showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: t.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
              color: _T.red.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.logout_rounded, color: _T.red, size: 30),
        ),
        const SizedBox(height: 12),
        Text('Keluar dari Akun?',
            textAlign: TextAlign.center,
            style: TextStyle(color: t.txt, fontSize: 17,
                fontWeight: FontWeight.w700)),
      ]),
      content: Text(
        'Semua data keuangan kamu tetap tersimpan.\nKamu perlu login kembali untuk masuk.',
        textAlign: TextAlign.center,
        style: TextStyle(color: t.sub, fontSize: 13, height: 1.6),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              foregroundColor: t.sub,
              side: BorderSide(color: t.border),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text('Batal',
                style: TextStyle(fontWeight: FontWeight.w600, color: t.sub)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _T.red,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('Ya, Keluar',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          ),
        ),
      ],
    ));

  Widget _buildBottomNav(BuildContext context) => AppBottomNav(
    currentIndex: 3,
    onHomeTap: () => Navigator.popUntil(context, (r) => r.isFirst),
    onStatisticsTap: () => Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const StatisticsScreen())),
    onBudgetTap: () => Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const BudgetScreen())),
    onProfileTap: () {},
  );
}