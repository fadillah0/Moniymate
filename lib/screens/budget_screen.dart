// lib/budget_screen.dart
//
// Widget utama halaman Anggaran. File ini cuma "merakit" komponen-komponen
// yang ada di budget_widgets.dart, dan memakai data/logic dari budget_model.dart.

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/budget_model.dart';
import 'package:flutter_application_1/widgets/budget_widgets.dart';
import 'package:flutter_application_1/shared/shared.dart';
import 'package:flutter_application_1/app_state.dart' show appState;
import 'package:flutter_application_1/screens/statistics_screen.dart'
    show StatisticsScreen;
import 'package:flutter_application_1/screens/profile_screen.dart'
    show buildProfileScreen;

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([budgetState, appState]),
      builder: (context, _) {
        final isDark = appState.isDarkMode;
        final bg = isDark ? kBgDark : const Color(0xFFF2F4F8);

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: Column(
              children: [
                BudgetHeader(isDark: isDark),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        BudgetList(isDark: isDark),
                        const SizedBox(height: 16),

                        // Tombol Tambah Anggaran
                        AddButton(
                          onTap: () => _openAddSheet(context, isDark),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: 2,
            onHomeTap: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            onStatisticsTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => StatisticsScreen(),
              ),
            ),
            onBudgetTap: () {},
            onProfileTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => buildProfileScreen(),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openAddSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddBudgetSheet(isDark: isDark),
    );
  }

  void _snack(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kNavyDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}