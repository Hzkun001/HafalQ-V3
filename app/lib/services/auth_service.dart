import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight local auth holder (no real backend) to gate the UI.
class AuthService extends ChangeNotifier {
  static const _keyLoggedIn = 'auth_logged_in';
  static const _keyUsername = 'auth_username';
  static const _keyPassword = 'auth_password';

  bool _isLoggedIn = false;
  String? _username;
  bool _initialized = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    await _load();
    _initialized = true;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool(_keyLoggedIn) ?? false;
    _username = prefs.getString(_keyUsername);
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString(_keyUsername);
    final savedPassword = prefs.getString(_keyPassword);

    // If no account stored yet, reject and ask to register.
    if (savedUsername == null || savedPassword == null) {
      return false;
    }

    final valid = username == savedUsername && password == savedPassword;
    if (valid) {
      await prefs.setBool(_keyLoggedIn, true);
      _isLoggedIn = true;
      _username = username;
      notifyListeners();
    }
    return valid;
  }

  Future<void> register(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
    await prefs.setBool(_keyLoggedIn, true);
    _isLoggedIn = true;
    _username = username;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    _isLoggedIn = false;
    notifyListeners();
  }
}
