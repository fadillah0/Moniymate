// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
// Note: avoid exporting `screens/home_screen.dart` from main to prevent
// circular import/export cycles that confuse the analyzer.
import 'shared/shared.dart' as shared;
import 'app_state.dart';
import 'models/app_models.dart';
import 'package:flutter/foundation.dart';
import 'package:device_preview/device_preview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  shared.AppColors.isDarkModeProvider = () => appState.isDarkMode;
  await appState.loadFromStorage();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MoneyMateApp(),
    ),
  );
}

// State implementation moved to lib/app_state.dart to avoid circular imports.

// ════════════════════════════════════════════════════════
// HELPERS
// ════════════════════════════════════════════════════════
String formatRupiah(double value) {
  if (value == 0) return 'Rp 0';
  final abs = value.abs();
  if (abs >= 1000000) return 'Rp ${(abs / 1000000).toStringAsFixed(1)}jt';
  if (abs >= 1000)    return 'Rp ${(abs / 1000).toStringAsFixed(0)}rb';
  return 'Rp ${abs.toStringAsFixed(0)}';
}

String formatDate(DateTime date) {
  const m = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
  return '${date.day} ${m[date.month - 1]}, ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}';
}

String formatMonth(DateTime date) {
  const m = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
  return '${m[date.month - 1]} ${date.year}';
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.darkNavy,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    duration: const Duration(milliseconds: 2500),
  ));
}

// ════════════════════════════════════════════════════════
// APP ROOT
// ════════════════════════════════════════════════════════
class MoneyMateApp extends StatelessWidget {
  const MoneyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => MaterialApp(
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        debugShowCheckedModeBanner: false,
        title: 'MoneyMate',
        theme: buildTheme(appState.isDarkMode),
        home: LoginScreen(),
      ),
    );
  }
}