// lib/transfer_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/main.dart'
    show appState, AppColors, formatRupiah, showSnack,
         Transaction, TransactionType, kExpenseCategories;

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});
  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _toCtrl     = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl   = TextEditingController();
  String _selectedBank = 'BCA';
  bool _sending = false;

  final List<Map<String, dynamic>> _banks = [
    {'name': 'BCA',     'icon': Icons.account_balance_outlined,        'color': Color(0xFF3B82F6)},
    {'name': 'BNI',     'icon': Icons.account_balance_outlined,        'color': Color(0xFF8B5CF6)},
    {'name': 'BRI',     'icon': Icons.account_balance_outlined,        'color': Color(0xFF10B981)},
    {'name': 'Mandiri', 'icon': Icons.account_balance_outlined,        'color': Color(0xFFF59E0B)},
    {'name': 'GoPay',   'icon': Icons.account_balance_wallet_outlined, 'color': Color(0xFF10B981)},
    {'name': 'OVO',     'icon': Icons.payment_outlined,                'color': Color(0xFF8B5CF6)},
    {'name': 'Dana',    'icon': Icons.payment_outlined,                'color': Color(0xFF3B82F6)},
  ];

  @override
  void dispose() {
    _toCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  // ── Format titik ribuan (100000 → 100.000) ─────────────────────────────────
  // Controller hanya menyimpan ANGKA + TITIK, tidak ada "Rp"
  String _formatThousand(String digits) {
    if (digits.isEmpty) return '';
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  // ── Parse: hapus titik → double ────────────────────────────────────────────
  // Controller berisi "100.000" → hapus titik → "100000" → 100000.0
  double? get _parsedAmount {
    final clean = _amountCtrl.text.replaceAll('.', '').trim();
    if (clean.isEmpty) return null;
    return double.tryParse(clean);
  }

  Future<void> _send() async {
    if (_toCtrl.text.trim().isEmpty) {
      showSnack(context, 'Masukkan nomor/nama tujuan!');
      return;
    }

    final amt = _parsedAmount;
    if (amt == null || amt <= 0) {
      showSnack(context, 'Masukkan jumlah transfer yang valid!');
      return;
    }

    if (amt > appState.balance) {
      showSnack(context,
          'Saldo tidak cukup! Saldo kamu: ${formatRupiah(appState.balance)}');
      return;
    }

    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 1));

    await appState.addTransaction(Transaction(
      type: TransactionType.expense,
      amount: amt,
      description: 'Transfer ke ${_toCtrl.text.trim()} ($_selectedBank)',
      category: kExpenseCategories.last,
      date: DateTime.now(),
    ));

    setState(() => _sending = false);
    if (mounted) {
      showSnack(context, 'Transfer ${formatRupiah(amt)} berhasil! ✅');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(child: Column(children: [
          // ── Header ──────────────────────────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [AppColors.darkNavy, AppColors.navy, AppColors.blue],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 16)),
                ),
                const SizedBox(width: 14),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Transfer Uang', style: TextStyle(
                      color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                  Text('Kirim ke bank atau e-wallet', style: TextStyle(
                      color: Color(0x80FFFFFF), fontSize: 11)),
                ]),
              ]),
              const SizedBox(height: 16),
              // Kartu saldo
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.15), width: 0.5),
                ),
                child: Row(children: [
                  const Icon(Icons.account_balance_wallet_outlined,
                      color: Colors.white70, size: 20),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Saldo Tersedia',
                        style: TextStyle(color: Colors.white60, fontSize: 11)),
                    Text(formatRupiah(appState.balance),
                        style: const TextStyle(color: Colors.white,
                            fontSize: 20, fontWeight: FontWeight.w700)),
                  ]),
                ]),
              ),
            ]),
          ),

          // ── Body ────────────────────────────────────────────────────────────
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 4),

              // Pilih bank
              Text('Pilih Bank / E-Wallet',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _banks.length,
                  itemBuilder: (_, i) {
                    final b = _banks[i];
                    final isSelected = _selectedBank == b['name'];
                    final color = b['color'] as Color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedBank = b['name'] as String),
                      child: Container(
                        width: 72,
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withOpacity(0.15) : AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: isSelected ? color : AppColors.border,
                              width: isSelected ? 1.5 : 0.5),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(b['icon'] as IconData,
                              color: isSelected ? color : AppColors.textHint, size: 24),
                          const SizedBox(height: 4),
                          Text(b['name'] as String,
                              style: TextStyle(fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                  color: isSelected ? color : AppColors.textSec)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Field tujuan
              _label('Nomor Rekening / Nama Tujuan'),
              _plainField(controller: _toCtrl,
                  hint: 'Contoh: 1234567890 atau nama',
                  icon: Icons.person_outline),
              const SizedBox(height: 14),

              // ── Field jumlah: TANPA prefixText ──────────────────────────────
              // prefixText menyebabkan controller menyimpan "Rp 10.000"
              // sehingga parse gagal → sekarang prefix hanya visual (prefixIcon + Row)
              _label('Jumlah Transfer'),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  // Label "Rp" hanya tampilan, tidak masuk controller
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border.withOpacity(0.3),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    child: Text('Rp',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      // Hanya angka yang masuk — titik ditambah manual oleh onChanged
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                      onChanged: (val) {
                        // val dari inputFormatters sudah pasti digit saja
                        final formatted = _formatThousand(val);
                        // Update controller dengan format titik ribuan
                        _amountCtrl.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
                        );
                        setState(() {}); // refresh preview
                      },
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(color: AppColors.textHint),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                      ),
                    ),
                  ),
                ]),
              ),

              // Preview Rp
              if (_parsedAmount != null && _parsedAmount! > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    '= ${formatRupiah(_parsedAmount!)}',
                    style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w500,
                      color: _parsedAmount! > appState.balance
                          ? Colors.red
                          : const Color(0xFF3B82F6),
                    ),
                  ),
                ),

              const SizedBox(height: 14),

              // Field catatan
              _label('Catatan (opsional)'),
              _plainField(controller: _noteCtrl,
                  hint: 'Contoh: bayar makan, dll',
                  icon: Icons.notes_outlined),
              const SizedBox(height: 28),

              // Tombol kirim
              GestureDetector(
                onTap: _sending ? null : _send,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: _sending
                        ? const Color(0xFF3B82F6).withOpacity(0.5)
                        : const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: _sending ? [] : [
                      BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.35),
                          blurRadius: 12, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: _sending
                      ? const Center(child: SizedBox(width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2)))
                      : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.send_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('Kirim Transfer', style: TextStyle(color: Colors.white,
                              fontSize: 15, fontWeight: FontWeight.w700)),
                        ]),
                ),
              ),
              const SizedBox(height: 10),

              // Tombol batal
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text('Batal', textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSec,
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 20),
            ]),
          )),
        ])),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: TextStyle(fontSize: 12,
        fontWeight: FontWeight.w600, color: AppColors.textSec)),
  );

  Widget _plainField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13),
        prefixIcon: Icon(icon, color: AppColors.textHint, size: 20),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5)),
      ),
    );
  }
}