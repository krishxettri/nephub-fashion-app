import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../services/html_utils.dart';

class AuthProvider extends ChangeNotifier {
  static const _prefLoggedInKey = 'nephub_auth_logged_in';
  static const _prefDisplayNameKey = 'nephub_auth_display_name';
  static const _prefEmailKey = 'nephub_auth_email';
  static const _prefFirstNameKey = 'nephub_auth_first_name';
  static const _prefLastNameKey = 'nephub_auth_last_name';
  static const _prefTokenKey = 'nephub_auth_jwt_token';

  final http.Client _client;

  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _hasMutated = false;
  String _displayName = '';
  String _email = '';
  String _firstName = '';
  String _lastName = '';
  String _jwtToken = '';
  String? _errorMessage;

  AuthProvider({http.Client? client, bool autoLoad = true})
      : _client = client ?? http.Client() {
    if (autoLoad) {
      _load();
    }
  }

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get displayName => _displayName;
  String get email => _email;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String get jwtToken => _jwtToken;
  bool get hasJwtToken => _jwtToken.isNotEmpty;
  String? get errorMessage => _errorMessage;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_hasMutated) return;
    _isLoggedIn = prefs.getBool(_prefLoggedInKey) ?? false;
    _displayName = prefs.getString(_prefDisplayNameKey) ?? '';
    _email = prefs.getString(_prefEmailKey) ?? '';
    _firstName = prefs.getString(_prefFirstNameKey) ?? '';
    _lastName = prefs.getString(_prefLastNameKey) ?? '';
    _jwtToken = prefs.getString(_prefTokenKey) ?? '';
    notifyListeners();

    if (_jwtToken.isNotEmpty) {
      await validateStoredToken();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefLoggedInKey, _isLoggedIn);
    await prefs.setString(_prefDisplayNameKey, _displayName);
    await prefs.setString(_prefEmailKey, _email);
    await prefs.setString(_prefFirstNameKey, _firstName);
    await prefs.setString(_prefLastNameKey, _lastName);
    if (_jwtToken.isNotEmpty) {
      await prefs.setString(_prefTokenKey, _jwtToken);
    } else {
      await prefs.remove(_prefTokenKey);
    }
  }

  /// Authenticates natively against WordPress JWT Auth plugin.
  /// Supports both UsefulTeam (`data.token`) and flat (`token`) JSON responses.
  Future<bool> loginWithJwt({
    required String username,
    required String password,
  }) async {
    _hasMutated = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _client
          .post(
            Uri.parse(AppConfig.jwtTokenUrl),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'username': username.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final body = res.body.trim();
      Map<String, dynamic>? decoded;
      if (body.isNotEmpty) {
        final raw = jsonDecode(body);
        if (raw is Map<String, dynamic>) decoded = raw;
      }

      if (res.statusCode >= 200 && res.statusCode < 300 && decoded != null) {
        // UsefulTeam `jwt-auth` wraps payload under `data`.
        final data = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : decoded;

        final token = (data['token'] as String?) ?? '';
        if (token.isEmpty) {
          _errorMessage = 'Login succeeded but no token was returned.';
          return false;
        }

        final display = ((data['displayName'] as String?) ??
                (data['user_display_name'] as String?) ??
                (data['nicename'] as String?) ??
                (data['user_nicename'] as String?) ??
                username)
            .trim();
        final email = ((data['email'] as String?) ??
                (data['user_email'] as String?) ??
                '')
            .trim();
        final first = ((data['firstName'] as String?) ?? '').trim();
        final last = ((data['lastName'] as String?) ?? '').trim();

        _isLoggedIn = true;
        _jwtToken = token;
        _displayName = display.isNotEmpty ? display : username.trim();
        _email = email;
        _firstName = first;
        _lastName = last;
        await _persist();
        return true;
      }

      final serverMsg = decoded != null && decoded['message'] is String
          ? HtmlUtils.stripTags(decoded['message'] as String)
          : 'Invalid username/email or password.';
      _errorMessage = serverMsg.isNotEmpty
          ? serverMsg
          : 'Invalid username/email or password.';
      return false;
    } catch (_) {
      _errorMessage = 'Could not connect to nephubfashion.qa. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Validates saved JWT token; only logs out on explicit 401/403 from server.
  Future<void> validateStoredToken() async {
    if (_jwtToken.isEmpty) return;
    try {
      final res = await _client
          .post(
            Uri.parse(AppConfig.jwtValidateUrl),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $_jwtToken',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 401 || res.statusCode == 403) {
        await setLoggedOut();
      }
    } catch (_) {
      // Ignore offline/network errors so valid sessions aren't lost offline.
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> setLoggedIn({
    required String displayName,
    String? email,
  }) async {
    _hasMutated = true;
    final cleanName = displayName.trim();
    final cleanEmail = (email ?? _email).trim();
    if (_isLoggedIn && _displayName == cleanName && _email == cleanEmail) {
      return;
    }
    _isLoggedIn = true;
    _displayName = cleanName;
    _email = cleanEmail;
    notifyListeners();
    await _persist();
  }

  Future<void> setLoggedOut() async {
    _hasMutated = true;
    _isLoggedIn = false;
    _displayName = '';
    _email = '';
    _firstName = '';
    _lastName = '';
    _jwtToken = '';
    _errorMessage = null;
    notifyListeners();
    await _persist();
  }
}
