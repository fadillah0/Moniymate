// lib/profile_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'shared.dart';
import 'main.dart' show appState;
import 'login_screen.dart';
import 'statistics_screen.dart' show StatisticsScreen;
import 'budget_screen.dart' show BudgetScreen, budgetState;

Widget buildProfileScreen() => const ProfileScreen();

// ════════════════════════════════════════════════════════
// MODEL PROFIL
// ════════════════════════════════════════════════════════
class UserProfile {
  String name, email, phone, birthDate;
  UserProfile({
    this.name      = 'Intan Fadilah',
    this.email     = 'intan.fadilah@gmail.com',
    this.phone     = '+62 812-3456-7890',
    this.birthDate = '14 Februari 2003',
  });
  Map<String, dynamic> toMap() =>
      {'name': name, 'email': email, 'phone': phone, 'birthDate': birthDate};
  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
      name: m['name'] ?? 'Intan Fadilah',
      email: m['email'] ?? 'intan.fadilah@gmail.com',
      phone: m['phone'] ?? '+62 812-3456-7890',
      birthDate: m['birthDate'] ?? '14 Februari 2003');
}

// ════════════════════════════════════════════════════════
// PROFILE STATE
// ════════════════════════════════════════════════════════
class ProfileState extends ChangeNotifier {
  static const _kProfile = 'user_profile';
  UserProfile _profile = UserProfile();
  UserProfile get profile => _profile;

  ProfileState() { _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kProfile);
    if (raw != null) { _profile = UserProfile.fromMap(jsonDecode(raw)); notifyListeners(); }
  }

  Future<void> save(UserProfile p) async {
    _profile = p;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(p.toMap()));
    notifyListeners();
  }
}

final profileState = ProfileState();

// ════════════════════════════════════════════════════════
// PAYMENT STATE
// ════════════════════════════════════════════════════════
class PaymentState extends ChangeNotifier {
  static const _kPayment = 'payment_methods';

  List<Map<String, String>> _methods = [
    {'name': 'BCA',   'number': '1234 5678 9012',   'type': 'bank'},
    {'name': 'GoPay', 'number': '+62 812-3456-7890', 'type': 'ewallet'},
    {'name': 'OVO',   'number': '+62 812-3456-7890', 'type': 'ewallet'},
  ];

  List<Map<String, String>> get methods => List.unmodifiable(_methods);

  PaymentState() { _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kPayment);
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _methods = list.map((e) => Map<String, String>.from(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kPayment, jsonEncode(_methods));
  }

  Future<void> add(String name, String number, String type) async {
    _methods.add({'name': name, 'number': number, 'type': type});
    await _save(); notifyListeners();
  }

  Future<void> remove(int index) async {
    _methods.removeAt(index);
    await _save(); notifyListeners();
  }
}

final paymentState = PaymentState();

// ════════════════════════════════════════════════════════
// NOTIFICATION STATE
// ════════════════════════════════════════════════════════
class NotificationState extends ChangeNotifier {
  static const _kNotif = 'notif_settings';

  bool transaksi = true;
  bool anggaran  = true;
  bool bulanan   = false;
  bool tips      = true;

  NotificationState() { _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kNotif);
    if (raw != null) {
      final m = jsonDecode(raw);
      transaksi = m['transaksi'] ?? true;
      anggaran  = m['anggaran']  ?? true;
      bulanan   = m['bulanan']   ?? false;
      tips      = m['tips']      ?? true;
      notifyListeners();
    }
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kNotif, jsonEncode({
      'transaksi': transaksi, 'anggaran': anggaran,
      'bulanan': bulanan, 'tips': tips,
    }));
    notifyListeners();
  }

  void toggle(String key, bool val) {
    switch (key) {
      case 'transaksi': transaksi = val; break;
      case 'anggaran':  anggaran  = val; break;
      case 'bulanan':   bulanan   = val; break;
      case 'tips':      tips      = val; break;
    }
    save(); notifyListeners();
  }
}

final notifState = NotificationState();

// ════════════════════════════════════════════════════════
// THEME HELPER
// ════════════════════════════════════════════════════════
class _T {
  final bool dark;
  const _T(this.dark);
  Color get bg     => dark ? const Color(0xFF0D1117) : const Color(0xFFF2F4F8);
  Color get card   => dark ? const Color(0xFF161B22) : Colors.white;
  Color get txt    => dark ? Colors.white : const Color(0xFF111827);
  Color get sub    => dark ? const Color(0xFF8090A8) : const Color(0xFF9CA3AF);
  Color get border => dark ? const Color(0x1AFFFFFF) : const Color(0xFFE5E7EB);
  Color get field  => dark ? const Color(0xFF1E2330) : const Color(0xFFF9FAFB);

  static const blue   = Color(0xFF4F8EF7);
  static const purple = Color(0xFF7C3AED);
  static const green  = Color(0xFF34D399);
  static const orange = Color(0xFFFBBF24);
  static const red    = Color(0xFFF87171);
  static const teal   = Color(0xFF14B8A6);
  static const pink   = Color(0xFFEC4899);
  static const muted  = Color(0xFF8090A8);
  static const headerGrad = LinearGradient(
    colors: [Color(0xFF0B1736), Color(0xFF0F2554), Color(0xFF1E3A5F)],
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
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
      listenable: Listenable.merge([appState, profileState, budgetState]),
      builder: (context, _) {
        final t = _T(appState.isDarkMode);
        final p = profileState.profile;
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(child: Column(children: [
            Expanded(child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(children: [
                _buildHeader(context, p, t),
                const SizedBox(height: 20),

                _sectionLabel('AKUN', t),
                _menuCard(t, [
                  // ── Informasi Pribadi ────────────────────────────────
                  _menuTile(t, icon: Icons.person_outline_rounded,
                    iconColor: _T.blue, title: 'Informasi Pribadi',
                    subtitle: p.name,
                    onTap: () => _openEditSheet(context, t)),
                  _divider(t),

                  // ── BARU: Riwayat Transaksi → StatisticsScreen ───────
                  _menuTile(t, icon: Icons.receipt_long_outlined,
                    iconColor: _T.teal, title: 'Riwayat Transaksi',
                    subtitle: '${appState.txCount} transaksi tercatat',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const StatisticsScreen()))),
                  _divider(t),

                  // ── BARU: Laporan Anggaran → BudgetScreen ────────────
                  _menuTile(t, icon: Icons.pie_chart_outline_rounded,
                    iconColor: _T.pink, title: 'Laporan Anggaran',
                    subtitle: '${budgetState.budgets.length} anggaran aktif',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const BudgetScreen()))),
                  _divider(t),

                  _menuTile(t, icon: Icons.lock_outline_rounded,
                    iconColor: _T.purple, title: 'Keamanan',
                    subtitle: 'PIN & kata sandi',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const _SecurityScreen()))),
                  _divider(t),
                  
                  _menuTile(t, icon: Icons.credit_card_rounded,
                    iconColor: _T.green, title: 'Metode Pembayaran',
                    subtitle: 'Rekening & e-wallet',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const _PaymentScreen()))),
                ]),

                const SizedBox(height: 20),
                _sectionLabel('PREFERENSI', t),
                _menuCard(t, [
                  _menuTile(t, icon: Icons.notifications_none_rounded,
                    iconColor: _T.orange, title: 'Notifikasi',
                    subtitle: 'Pengingat & peringatan',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const _NotificationScreen()))),
                  _divider(t),
                  ListenableBuilder(
                    listenable: appState,
                    builder: (_, __) => _switchTile(t,
                      icon: Icons.dark_mode_outlined, iconColor: _T.blue,
                      title: 'Mode Gelap', value: appState.isDarkMode,
                      onChanged: (v) => appState.toggleDarkMode(v)),
                  ),
                  _divider(t),
                  _menuTile(t, icon: Icons.info_outline_rounded,
                    iconColor: _T.muted, title: 'Tentang Aplikasi',
                    subtitle: 'MoneyMate v1.0.0',
                    onTap: () => _showAbout(context, t)),
                ]),

                const SizedBox(height: 24),

                // ── Tombol Keluar ────────────────────────────────────────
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
                        border: Border.all(color: _T.red.withOpacity(0.45), width: 1),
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
                Text('MoneyMate v1.0.0', style: TextStyle(color: t.sub, fontSize: 11)),
                const SizedBox(height: 40),
              ]),
            )),
            _buildBottomNav(context),
          ])),
        );
      },
    );
  }

  // ══ Header — ikon pensil diganti ikon Notifikasi (lonceng) ══
  Widget _buildHeader(BuildContext context, UserProfile p, _T t) {
    final initials = p.name.trim().isEmpty ? 'IF'
        : p.name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase();
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: _T.headerGrad),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(children: [
        // ── Row judul + tombol Notifikasi (ganti dari ikon pensil) ──
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Akun saya',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
            const Text('Profil',
                style: TextStyle(color: Colors.white, fontSize: 22,
                    fontWeight: FontWeight.w700)),
          ]),

          // ── DIGANTI: ikon lonceng notifikasi → buka _NotificationScreen
          GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const _NotificationScreen())),
            child: Stack(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.5),
                  ),
                  child: const Icon(Icons.notifications_none_rounded,
                      color: Colors.white70, size: 18),
                ),
                // Dot merah kecil sebagai badge "ada notif"
                Positioned(
                  top: 6, right: 6,
                  child: Container(
                    width: 7, height: 7,
                    decoration: const BoxDecoration(
                        color: _T.red, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
        ]),

        const SizedBox(height: 24),
        // Avatar
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [_T.blue, _T.purple],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: Colors.white.withOpacity(0.25), width: 2.5),
            boxShadow: [BoxShadow(color: _T.blue.withOpacity(0.4),
                blurRadius: 16, offset: const Offset(0, 6))],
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
        Text(p.email,
            style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12)),
        const SizedBox(height: 14),

        // ── Tombol Edit Profil ───────────────────────────────────────
        GestureDetector(
          onTap: () => _openEditSheet(context, t),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.edit_outlined, color: Colors.white, size: 13),
              SizedBox(width: 6),
              Text('Edit Profil', style: TextStyle(color: Colors.white,
                  fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
        const SizedBox(height: 24),

        // Statistik ringkas
        ListenableBuilder(
          listenable: Listenable.merge([appState, budgetState]),
          builder: (_, __) => Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 0.5),
            ),
            child: Row(children: [
              _statCell('${appState.txCount}', 'Transaksi'),
              Container(width: 0.5, height: 28, color: Colors.white.withOpacity(0.12)),
              _statCell('${budgetState.budgets.length}', 'Anggaran'),
              Container(width: 0.5, height: 28, color: Colors.white.withOpacity(0.12)),
              _statCell('5', 'Bulan aktif'),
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
        color: t.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.border, width: 0.5),
        boxShadow: t.dark ? [] : [BoxShadow(
            color: Colors.black.withOpacity(0.05), blurRadius: 8,
            offset: const Offset(0, 2))],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(16),
          child: Column(children: children)),
    ),
  );

  Widget _menuTile(_T t, {
    required IconData icon, required Color iconColor, required String title,
    String? subtitle, Color? titleColor, bool showChevron = true, VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(width: 38, height: 38,
          decoration: BoxDecoration(color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, color: iconColor, size: 19)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
              color: titleColor ?? t.txt)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 11, color: t.sub),
                overflow: TextOverflow.ellipsis),
          ],
        ])),
        if (showChevron) Icon(Icons.chevron_right_rounded, size: 20, color: t.sub),
      ]),
    ),
  );

  Widget _switchTile(_T t, {
    required IconData icon, required Color iconColor, required String title,
    required bool value, required ValueChanged<bool> onChanged,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(children: [
      Container(width: 38, height: 38,
        decoration: BoxDecoration(color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: iconColor, size: 19)),
      const SizedBox(width: 14),
      Expanded(child: Text(title, style: TextStyle(fontSize: 14,
          fontWeight: FontWeight.w600, color: t.txt))),
      Switch(value: value, onChanged: onChanged, activeColor: _T.blue),
    ]),
  );

  Widget _divider(_T t) => Divider(height: 1, thickness: 0.5,
      color: t.border, indent: 68, endIndent: 16);

  void _openEditSheet(BuildContext context, _T t) => showModalBottomSheet(
    context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
    builder: (_) => _EditProfileSheet(current: profileState.profile));

  void _showAbout(BuildContext context, _T t) => showDialog(
    context: context, builder: (ctx) => AlertDialog(
      backgroundColor: t.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('MoneyMate 💰', style: TextStyle(color: t.txt, fontSize: 18,
          fontWeight: FontWeight.w700)),
      content: Text('Versi 1.0.0\n\nAplikasi manajemen keuangan pribadi.\nDibuat dengan Flutter ❤️',
          style: TextStyle(color: t.sub, height: 1.7, fontSize: 13)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup', style: TextStyle(color: _T.blue)))],
    ));

  void _showLogoutDialog(BuildContext context, _T t) {
    showDialog(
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
              child: Text('Batal', style: TextStyle(
                  fontWeight: FontWeight.w600, color: t.sub)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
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
      ),
    );
  }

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

// ════════════════════════════════════════════════════════
// NOTIFIKASI SCREEN
// ════════════════════════════════════════════════════════
class _NotificationScreen extends StatelessWidget {
  const _NotificationScreen();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, notifState]),
      builder: (context, _) {
        final t = _T(appState.isDarkMode);
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(child: Column(children: [
            _sharedHeader(context, '🔔 Notifikasi', 'Atur pengingat kamu', t),
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const SizedBox(height: 8),
                _notifCard(t, Icons.receipt_long_outlined, _T.blue,
                  'Transaksi Baru', 'Notif saat ada transaksi masuk/keluar',
                  notifState.transaksi, (v) => notifState.toggle('transaksi', v)),
                const SizedBox(height: 10),
                _notifCard(t, Icons.wallet_outlined, _T.orange,
                  'Batas Anggaran', 'Peringatan saat anggaran hampir habis',
                  notifState.anggaran, (v) => notifState.toggle('anggaran', v)),
                const SizedBox(height: 10),
                _notifCard(t, Icons.bar_chart_outlined, _T.purple,
                  'Laporan Bulanan', 'Ringkasan keuangan tiap akhir bulan',
                  notifState.bulanan, (v) => notifState.toggle('bulanan', v)),
                const SizedBox(height: 10),
                _notifCard(t, Icons.lightbulb_outline_rounded, _T.green,
                  'Tips Keuangan', 'Tips hemat dari MoneyMate',
                  notifState.tips, (v) => notifState.toggle('tips', v)),
                const SizedBox(height: 24),
                _primaryBtn('Simpan Pengaturan', _T.blue, () {
                  _showSnack(context, 'Pengaturan notifikasi disimpan ✅');
                  Navigator.pop(context);
                }),
              ]),
            )),
          ])),
        );
      },
    );
  }

  Widget _notifCard(_T t, IconData icon, Color color,
      String title, String sub, bool val, ValueChanged<bool> onChange) =>
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.border, width: 0.5),
        boxShadow: t.dark ? [] : [BoxShadow(
            color: Colors.black.withOpacity(0.04), blurRadius: 6)],
      ),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(title, style: TextStyle(color: t.txt, fontSize: 14,
              fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(sub, style: TextStyle(color: t.sub, fontSize: 11)),
        ])),
        Switch(value: val, onChanged: onChange, activeColor: _T.blue),
      ]),
    );
}

// ════════════════════════════════════════════════════════
// KEAMANAN SCREEN
// ════════════════════════════════════════════════════════
class _SecurityScreen extends StatefulWidget {
  const _SecurityScreen();
  @override State<_SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<_SecurityScreen> {
  bool _biometric = false;
  final _oldCtrl  = TextEditingController();
  final _newCtrl  = TextEditingController();
  final _confCtrl = TextEditingController();
  bool _o = true, _n = true, _c = true;

  @override
  void dispose() {
    _oldCtrl.dispose(); _newCtrl.dispose(); _confCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final t = _T(appState.isDarkMode);
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(child: Column(children: [
            _sharedHeader(context, '🔒 Keamanan', 'Kelola PIN & keamanan akun', t),
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: t.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: t.border, width: 0.5)),
                  child: Row(children: [
                    Container(width: 44, height: 44,
                      decoration: BoxDecoration(
                          color: _T.purple.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.fingerprint,
                          color: _T.purple, size: 24)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Sidik Jari / Face ID', style: TextStyle(
                          color: t.txt, fontSize: 14, fontWeight: FontWeight.w600)),
                      Text('Login lebih cepat dengan biometrik',
                          style: TextStyle(color: t.sub, fontSize: 11)),
                    ])),
                    Switch(value: _biometric,
                        onChanged: (v) => setState(() => _biometric = v),
                        activeColor: _T.blue),
                  ]),
                ),
                const SizedBox(height: 20),
                Text('GANTI PIN', style: TextStyle(color: t.sub, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                const SizedBox(height: 10),
                _pinField(t, 'PIN Lama', _oldCtrl, _o,
                    () => setState(() => _o = !_o)),
                const SizedBox(height: 10),
                _pinField(t, 'PIN Baru', _newCtrl, _n,
                    () => setState(() => _n = !_n)),
                const SizedBox(height: 10),
                _pinField(t, 'Konfirmasi PIN Baru', _confCtrl, _c,
                    () => setState(() => _c = !_c)),
                const SizedBox(height: 24),
                _primaryBtn('Simpan Perubahan', _T.blue, () {
                  if (_newCtrl.text != _confCtrl.text) {
                    _showSnack(context, 'PIN tidak cocok!'); return;
                  }
                  if (_newCtrl.text.length < 4) {
                    _showSnack(context, 'PIN minimal 4 digit!'); return;
                  }
                  _showSnack(context, 'PIN berhasil diperbarui ✅');
                  Navigator.pop(context);
                }),
              ]),
            )),
          ])),
        );
      },
    );
  }

  Widget _pinField(_T t, String label, TextEditingController ctrl,
      bool obs, VoidCallback toggle) =>
    TextField(
      controller: ctrl, obscureText: obs,
      keyboardType: TextInputType.number, maxLength: 6,
      style: TextStyle(color: t.txt),
      decoration: InputDecoration(
        labelText: label, counterText: '',
        labelStyle: TextStyle(color: t.sub),
        prefixIcon: Icon(Icons.lock_outline, color: t.sub, size: 20),
        suffixIcon: IconButton(
            icon: Icon(obs ? Icons.visibility_off_outlined
                : Icons.visibility_outlined, color: t.sub, size: 20),
            onPressed: toggle),
        filled: true, fillColor: t.field,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: t.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: t.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _T.blue)),
      ),
    );
}

// ════════════════════════════════════════════════════════
// METODE PEMBAYARAN
// ════════════════════════════════════════════════════════
class _PaymentScreen extends StatelessWidget {
  const _PaymentScreen();

  static const _icons = {
    'bank':    Icons.account_balance_outlined,
    'ewallet': Icons.account_balance_wallet_outlined,
  };
  static const _colors = {'bank': _T.blue, 'ewallet': _T.green};

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appState, paymentState]),
      builder: (context, _) {
        final t       = _T(appState.isDarkMode);
        final methods = paymentState.methods;
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(child: Column(children: [
            _sharedHeader(context, '💳 Metode Pembayaran',
                'Rekening & dompet digital', t),
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const SizedBox(height: 8),
                if (methods.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(children: [
                      Icon(Icons.credit_card_off_outlined, size: 48, color: t.sub),
                      const SizedBox(height: 12),
                      Text('Belum ada metode pembayaran',
                          style: TextStyle(color: t.sub, fontSize: 13)),
                    ]),
                  )
                else
                  ...methods.asMap().entries.map((e) {
                    final type  = e.value['type'] ?? 'bank';
                    final color = _colors[type] ?? _T.blue;
                    final icon  = _icons[type]  ?? Icons.account_balance_outlined;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: t.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: t.border, width: 0.5)),
                        child: Row(children: [
                          Container(width: 44, height: 44,
                            decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12)),
                            child: Icon(icon, color: color, size: 22)),
                          const SizedBox(width: 14),
                          Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(e.value['name'] ?? '',
                                style: TextStyle(color: t.txt, fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                            Text(e.value['number'] ?? '',
                                style: TextStyle(color: t.sub, fontSize: 12)),
                          ])),
                          GestureDetector(
                            onTap: () async {
                              final name = e.value['name'];
                              await paymentState.remove(e.key);
                              _showSnack(context, '$name dihapus');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: _T.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.delete_outline,
                                  color: _T.red, size: 18)),
                          ),
                        ]),
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                _primaryBtn('+ Tambah Metode', _T.blue,
                    () => _showAddPayment(context, t)),
              ]),
            )),
          ])),
        );
      },
    );
  }

  void _showAddPayment(BuildContext context, _T t) {
    final nameCtrl = TextEditingController();
    final numCtrl  = TextEditingController();
    String selectedType = 'bank';

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(color: t.card,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24))),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: t.border,
                      borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 16),
              Text('Tambah Metode', style: TextStyle(color: t.txt,
                  fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => setSt(() => selectedType = 'bank'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedType == 'bank' ? _T.blue : t.field,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: selectedType == 'bank' ? _T.blue : t.border)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                      Icon(Icons.account_balance_outlined, size: 16,
                          color: selectedType == 'bank'
                              ? Colors.white : t.sub),
                      const SizedBox(width: 6),
                      Text('Bank', style: TextStyle(fontWeight: FontWeight.w600,
                          color: selectedType == 'bank'
                              ? Colors.white : t.sub)),
                    ]),
                  ),
                )),
                const SizedBox(width: 10),
                Expanded(child: GestureDetector(
                  onTap: () => setSt(() => selectedType = 'ewallet'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedType == 'ewallet' ? _T.green : t.field,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: selectedType == 'ewallet'
                              ? _T.green : t.border)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                      Icon(Icons.account_balance_wallet_outlined, size: 16,
                          color: selectedType == 'ewallet'
                              ? Colors.white : t.sub),
                      const SizedBox(width: 6),
                      Text('E-wallet',
                          style: TextStyle(fontWeight: FontWeight.w600,
                              color: selectedType == 'ewallet'
                                  ? Colors.white : t.sub)),
                    ]),
                  ),
                )),
              ]),
              const SizedBox(height: 12),
              _themedTextField(t, nameCtrl, 'Nama Bank / E-wallet',
                  Icons.label_outline),
              const SizedBox(height: 10),
              _themedTextField(t, numCtrl, 'Nomor Rekening / HP',
                  Icons.numbers_outlined, keyboard: TextInputType.number),
              const SizedBox(height: 20),
              _primaryBtn('Simpan', _T.blue, () async {
                if (nameCtrl.text.trim().isEmpty) {
                  _showSnack(context, 'Nama tidak boleh kosong!'); return;
                }
                await paymentState.add(nameCtrl.text.trim(),
                    numCtrl.text.trim(), selectedType);
                Navigator.pop(ctx);
                _showSnack(context,
                    '${nameCtrl.text.trim()} berhasil ditambahkan ✅');
              }),
            ]),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// EDIT PROFILE SHEET
// ════════════════════════════════════════════════════════
class _EditProfileSheet extends StatefulWidget {
  final UserProfile current;
  const _EditProfileSheet({required this.current});
  @override State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name, _email, _phone, _birth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name  = TextEditingController(text: widget.current.name);
    _email = TextEditingController(text: widget.current.email);
    _phone = TextEditingController(text: widget.current.phone);
    _birth = TextEditingController(text: widget.current.birthDate);
  }

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _phone.dispose(); _birth.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      _showSnack(context, 'Nama tidak boleh kosong!'); return;
    }
    setState(() => _saving = true);
    await profileState.save(UserProfile(
      name: _name.text.trim(), email: _email.text.trim(),
      phone: _phone.text.trim(), birthDate: _birth.text.trim()));
    setState(() => _saving = false);
    if (mounted) {
      Navigator.pop(context);
      _showSnack(context, 'Profil diperbarui ✅');
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: DateTime(2003, 2, 14),
      firstDate: DateTime(1950), lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: _T.blue)),
        child: child!));
    if (picked != null) {
      const b = ['Januari','Februari','Maret','April','Mei','Juni',
                 'Juli','Agustus','September','Oktober','November','Desember'];
      setState(() =>
          _birth.text = '${picked.day} ${b[picked.month - 1]} ${picked.year}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _T(appState.isDarkMode);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(color: t.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min,
            children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: t.border,
                  borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 16),
          Text('Edit Profil', textAlign: TextAlign.center,
              style: TextStyle(color: t.txt, fontSize: 17,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          _themedTextField(t, _name, 'Nama Lengkap', Icons.person_outline),
          const SizedBox(height: 12),
          _themedTextField(t, _email, 'Email', Icons.email_outlined,
              keyboard: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _themedTextField(t, _phone, 'Nomor HP', Icons.phone_outlined,
              keyboard: TextInputType.phone),
          const SizedBox(height: 12),
          GestureDetector(onTap: _pickDate,
            child: AbsorbPointer(child: _themedTextField(t, _birth,
                'Tanggal Lahir', Icons.cake_outlined))),
          const SizedBox(height: 20),
          _saving
            ? Container(padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: _T.blue.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12)),
                child: const Center(child: SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))))
            : _primaryBtn('Simpan Perubahan', _T.blue, _save),
          const SizedBox(height: 8),
          GestureDetector(onTap: () => Navigator.pop(context),
            child: Container(padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.border)),
              child: Text('Batal', textAlign: TextAlign.center,
                  style: TextStyle(color: t.sub, fontSize: 14,
                      fontWeight: FontWeight.w600)))),
        ])),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// SHARED HELPERS
// ════════════════════════════════════════════════════════
Widget _sharedHeader(BuildContext context, String title, String subtitle, _T t) =>
  Container(
    width: double.infinity,
    decoration: const BoxDecoration(gradient: _T.headerGrad),
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
    child: Row(children: [
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(width: 36, height: 36,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.08),
              shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 16)),
      ),
      const SizedBox(width: 14),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 17,
            fontWeight: FontWeight.w700)),
        Text(subtitle, style: const TextStyle(color: _T.muted, fontSize: 11)),
      ]),
    ]),
  );

Widget _themedTextField(_T t, TextEditingController ctrl, String label,
    IconData icon, {TextInputType keyboard = TextInputType.text}) =>
  TextField(
    controller: ctrl, keyboardType: keyboard,
    style: TextStyle(color: t.txt, fontSize: 14),
    decoration: InputDecoration(
      labelText: label, labelStyle: TextStyle(color: t.sub, fontSize: 13),
      prefixIcon: Icon(icon, color: t.sub, size: 20),
      filled: true, fillColor: t.field,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: t.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: t.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _T.blue)),
    ),
  );

Widget _primaryBtn(String label, Color color, VoidCallback onTap) =>
  GestureDetector(onTap: onTap,
    child: Container(
      width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3),
            blurRadius: 12, offset: const Offset(0, 4))]),
      child: Text(label, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 14,
              fontWeight: FontWeight.w700)),
    ));

void _showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1C2B4A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
}