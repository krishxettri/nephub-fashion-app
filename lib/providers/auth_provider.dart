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
      _errorMessage =
          'Could not connect to nephubfashion.qa. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registers a customer account directly via WooCommerce's registration form
  /// (triggers WooCommerce's built-in Welcome Email!) and then logs in via JWT.
  Future<bool> registerCustomer({
    required String username,
    required String email,
    required String password,
  }) async {
    _hasMutated = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final pageRes = await _client
          .get(Uri.parse(AppConfig.myAccountUrl))
          .timeout(const Duration(seconds: 20));
      final nonceMatch = RegExp(
        r'name="woocommerce-register-nonce"\s+value="([^"]+)"',
      ).firstMatch(pageRes.body);
      final nonce = nonceMatch?.group(1);
      if (nonce == null || nonce.isEmpty) {
        _errorMessage =
            'Registration form could not be loaded. Please try again.';
        return false;
      }

      final cookieHeader = pageRes.headers['set-cookie'];
      final headers = <String, String>{
        'Content-Type': 'application/x-www-form-urlencoded',
        'Referer': AppConfig.myAccountUrl,
      };
      if (cookieHeader != null && cookieHeader.isNotEmpty) {
        final pair = cookieHeader.split(';').first.trim();
        if (pair.isNotEmpty) headers['Cookie'] = pair;
      }

      final regRes = await _client
          .post(
            Uri.parse('${AppConfig.myAccountUrl}?action=register'),
            headers: headers,
            body: {
              'username': username.trim(),
              'email': email.trim(),
              'password': password,
              'woocommerce-register-nonce': nonce,
              '_wp_http_referer': '/my-account/',
              'register': 'Register',
            },
          )
          .timeout(const Duration(seconds: 25));

      final regBody = regRes.body;
      final errorMatch = RegExp(
        r'class="woocommerce-error"[^>]*>([\s\S]*?)</ul>',
        caseSensitive: false,
      ).firstMatch(regBody);
      if (errorMatch != null) {
        final msg = HtmlUtils.stripTags(errorMatch.group(1) ?? '').trim();
        _errorMessage = msg.isNotEmpty
            ? msg
            : 'Could not create account. Please check your details.';
        return false;
      }

      // Check another common WooCommerce block error wrapper.
      final blockErrMatch = RegExp(
        r'wc-block-components-notice-banner__content[^>]*>([\s\S]*?)</div>',
        caseSensitive: false,
      ).firstMatch(regBody);
      if (blockErrMatch != null &&
          regBody.toLowerCase().contains('is-error')) {
        final msg = HtmlUtils.stripTags(blockErrMatch.group(1) ?? '').trim();
        if (msg.isNotEmpty) {
          _errorMessage = msg;
          return false;
        }
      }

      // Sign in natively with JWT immediately after account creation.
      final loggedIn = await loginWithJwt(
        username: email.trim(),
        password: password,
      );
      if (loggedIn) {
        return true;
      }
      // Fallback error if registration didn't succeed or login needed retry.
      _errorMessage ??=
          'Account may have been created. Please try signing in.';
      return false;
    } catch (_) {
      _errorMessage =
          'Could not connect to nephubfashion.qa. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Requests a WordPress password reset email natively (zero WebView).
  Future<bool> sendPasswordReset(String usernameOrEmail) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _client
          .post(
            Uri.parse('${AppConfig.baseUrl}/wp-login.php?action=lostpassword'),
            headers: const {
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: {
              'user_login': usernameOrEmail.trim(),
              'redirect_to': '',
              'wp-submit': 'Get New Password',
            },
          )
          .timeout(const Duration(seconds: 20));

      final body = res.body;
      final errMatch = RegExp(
        r'id="login_error"[^>]*>([\s\S]*?)</div>',
        caseSensitive: false,
      ).firstMatch(body);
      if (errMatch != null) {
        final msg = HtmlUtils.stripTags(errMatch.group(1) ?? '').trim();
        _errorMessage =
            msg.isNotEmpty ? msg : 'No account found with that email/username.';
        return false;
      }
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      _errorMessage =
          'Could not connect to nephubfashion.qa. Please try again.';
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
