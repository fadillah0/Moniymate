// lib/models/profile_model.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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