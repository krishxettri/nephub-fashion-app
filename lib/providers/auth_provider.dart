import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const _prefLoggedInKey = 'nephub_auth_logged_in';
  static const _prefDisplayNameKey = 'nephub_auth_display_name';

  bool _isLoggedIn = false;
  String _displayName = '';
  bool _hasMutated = false;

  AuthProvider() {
    _load();
  }

  bool get isLoggedIn => _isLoggedIn;
  String get displayName => _displayName;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_hasMutated) return;
    _isLoggedIn = prefs.getBool(_prefLoggedInKey) ?? false;
    _displayName = prefs.getString(_prefDisplayNameKey) ?? '';
    notifyListeners();
  }

  Future<void> setLoggedIn({required String displayName}) async {
    _hasMutated = true;
    final cleanName = displayName.trim();
    if (_isLoggedIn && _displayName == cleanName) return;
    _isLoggedIn = true;
    _displayName = cleanName;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefLoggedInKey, true);
    await prefs.setString(_prefDisplayNameKey, cleanName);
  }

  Future<void> setLoggedOut() async {
    _hasMutated = true;
    if (!_isLoggedIn && _displayName.isEmpty) return;
    _isLoggedIn = false;
    _displayName = '';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefLoggedInKey, false);
    await prefs.remove(_prefDisplayNameKey);
  }
}
