import 'package:flutter/material.dart';
import '../data/mock_db.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  String get role => _currentUser?['role'] ?? '';
  String get province => _currentUser?['province'] ?? 'Bagmati';
  bool get isLoading => _isLoading;

  Future<String?> login(String phone, String password) async {
    final cleanPhone = phone.trim();
    final cleanPassword = password.trim();
    if (cleanPhone.isEmpty || cleanPassword.isEmpty) {
      return 'Enter phone number and password.';
    }

    _isLoading = true;
    notifyListeners();
    await Future.delayed(Duration(milliseconds: 800)); // simulate network
    final user = MockDB.users.firstWhere(
      (u) => u['phone'] == cleanPhone && u['pass'] == cleanPassword,
      orElse: () => {},
    );
    _isLoading = false;
    if (user.isEmpty) {
      notifyListeners();
      return 'Invalid phone number or password.';
    }
    _currentUser = Map<String, dynamic>.from(user);
    notifyListeners();
    return null; // null = success
  }

  Future<String?> register(Map<String, dynamic> data) async {
    final name = (data['name'] as String? ?? '').trim();
    final phone = (data['phone'] as String? ?? '').trim();
    final password = (data['pass'] as String? ?? '').trim();
    if (name.isEmpty || phone.isEmpty || password.isEmpty) {
      return 'Enter your name, phone number, and password.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    _isLoading = true;
    notifyListeners();
    await Future.delayed(Duration(milliseconds: 800));
    // Check duplicate phone
    final exists = MockDB.users.any((u) => u['phone'] == phone);
    if (exists) {
      _isLoading = false;
      notifyListeners();
      return 'Phone number already registered.';
    }
    final newUser = {
      'id': 'u${MockDB.users.length + 1}',
      ...data,
      'name': name,
      'phone': phone,
      'pass': password,
      'status': 'Active',
      'score': 0.0,
      'paid': 'Rs.0',
      'orders': 0,
      'spent': 'Rs.0',
    };
    MockDB.users.add(newUser);
    _currentUser = newUser;
    _isLoading = false;
    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void updateProfile(Map<String, dynamic> updates) {
    if (_currentUser == null) return;
    _currentUser!.addAll(updates);
    // Update in MockDB too
    final idx = MockDB.users.indexWhere((u) => u['id'] == _currentUser!['id']);
    if (idx > -1) MockDB.users[idx] = _currentUser!;
    notifyListeners();
  }
}
