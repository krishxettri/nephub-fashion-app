import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/external_actions.dart';

class AppWebViewScreen extends StatefulWidget {
  final String title;
  final String url;
  final bool syncWooAuth;
  final bool closeOnLoginSuccess;
  final bool hideWebsiteChrome;

  const AppWebViewScreen({
    super.key,
    required this.title,
    required this.url,
    this.syncWooAuth = false,
    this.closeOnLoginSuccess = false,
    this.hideWebsiteChrome = true,
  });

  /// Clears stored WebView session cookies so native logout also logs out WooCommerce.
  static Future<void> clearSessionCookies() async {
    if (kIsWeb) return;
    try {
      await WebViewCookieManager().clearCookies();
    } catch (_) {}
  }

  @override
  State<AppWebViewScreen> createState() => _AppWebViewScreenState();
}

class _AppWebViewScreenState extends State<AppWebViewScreen> {
  WebViewController? _controller;
  int _progress = 0;
  late String _title;
  bool _hasPoppedAfterLogin = false;

  @override
  void initState() {
    super.initState();
    _title = widget.title;
    if (!kIsWeb) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.white)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (progress) {
              if (mounted) setState(() => _progress = progress);
            },
            onPageFinished: (url) async {
              if (widget.hideWebsiteChrome) {
                await _injectAppChromeCss();
              }
              await _inspectWooAuthState(url);
            },
            onNavigationRequest: (request) {
              final uri = Uri.tryParse(request.url);
              if (uri != null &&
                  (uri.scheme == 'whatsapp' ||
                      uri.scheme == 'tel' ||
                      uri.scheme == 'mailto' ||
                      uri.host.contains('wa.me'))) {
                ExternalActions.openUrl(request.url);
                return NavigationDecision.prevent;
              }
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(Uri.parse(widget.url));
    }
  }

  /// Hides redundant website header, footer, mobile sticky toolbar, and title banner
  /// so embedded WooCommerce checkout/account feels like part of the native app.
  Future<void> _injectAppChromeCss() async {
    if (_controller == null) return;
    try {
      await _controller!.runJavaScript('''
        (function() {
          if (document.getElementById('nephub-app-clean-css')) return;
          var style = document.createElement('style');
          style.id = 'nephub-app-clean-css';
          style.innerHTML = [
            'header.whb-header, footer.footer-container, .wd-toolbar, .scrollToTop, .wd-prefooter, .page-title-default, .wd-page-title { display: none !important; }',
            'body { padding-bottom: 18px !important; background: #FAF9F6 !important; }',
            '.main-page-wrapper { padding-top: 10px !important; }'
          ].join('\\n');
          document.head.appendChild(style);
        })();
      ''');
    } catch (_) {}
  }

  Future<void> _inspectWooAuthState(String url) async {
    if (!mounted || _controller == null) return;
    final shouldInspect = widget.syncWooAuth ||
        url.contains('nephubfashion.qa/my-account') ||
        url.contains('customer-logout');
    if (!shouldInspect) return;

    try {
      final rawResult = await _controller!.runJavaScriptReturningResult('''
        (function() {
          try {
            var logoutLink = document.querySelector('a[href*="customer-logout"]');
            var loginForm = document.querySelector('form.woocommerce-form-login, form.login');
            var accountContent = document.querySelector('.woocommerce-MyAccount-content');
            var name = '';
            if (accountContent) {
              var strong = accountContent.querySelector('p strong');
              if (strong && strong.textContent) {
                name = strong.textContent.trim();
              } else {
                var m = (accountContent.innerText || '').match(/Hello\\s+([^\\s(]+)/i);
                if (m && m[1]) name = m[1].trim();
              }
            }
            if (!name) {
              var bodyText = (document.body && document.body.innerText) ? document.body.innerText : '';
              var bm = bodyText.match(/Hello\\s+([^\\s(]+)\\s*\\(not\\s+/i);
              if (bm && bm[1]) name = bm[1].trim();
            }
            return JSON.stringify({
              loggedIn: Boolean(logoutLink) && !Boolean(loginForm),
              hasLoginForm: Boolean(loginForm),
              name: name
            });
          } catch (e) {
            return JSON.stringify({ loggedIn: false, hasLoginForm: false, name: '' });
          }
        })();
      ''');

      var payloadStr = rawResult.toString();
      dynamic decoded;
      try {
        decoded = jsonDecode(payloadStr);
        if (decoded is String) {
          decoded = jsonDecode(decoded);
        }
      } catch (_) {
        return;
      }

      if (decoded is! Map<String, dynamic> || !mounted) return;
      final loggedIn = decoded['loggedIn'] == true;
      final hasLoginForm = decoded['hasLoginForm'] == true;
      final detectedName = (decoded['name'] as String?)?.trim() ?? '';
      final auth = context.read<AuthProvider>();

      if (loggedIn) {
        final finalName =
            detectedName.isNotEmpty ? detectedName : auth.displayName;
        await auth.setLoggedIn(
          displayName: finalName.isNotEmpty ? finalName : 'Customer',
        );
        if (mounted && _title != 'My Account') {
          setState(() => _title = 'My Account');
        }
        // Automatically return to native Flutter app right after signing in!
        if (widget.closeOnLoginSuccess && !_hasPoppedAfterLogin && mounted) {
          _hasPoppedAfterLogin = true;
          Navigator.of(context).pop(true);
        }
      } else if (url.contains('customer-logout')) {
        await auth.setLoggedOut();
        if (mounted && _title != widget.title) {
          setState(() => _title = widget.title);
        }
      } else if (hasLoginForm && !auth.hasJwtToken) {
        // Only clear cookie-based sessions; never wipe an active native JWT session!
        await auth.setLoggedOut();
        if (mounted && _title != widget.title) {
          setState(() => _title = widget.title);
        }
      }
    } catch (_) {
      // Ignore transient JS errors on redirects.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: 'Open in Browser',
            icon: const Icon(Icons.open_in_new),
            onPressed: () => ExternalActions.openUrl(widget.url),
          ),
          if (_controller != null)
            IconButton(
              tooltip: 'Reload',
              icon: const Icon(Icons.refresh),
              onPressed: () => _controller?.reload(),
            ),
        ],
      ),
      body: kIsWeb
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.public, size: 48, color: AppColors.goldDark),
                    const SizedBox(height: 16),
                    Text(
                      _title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.url,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 240,
                      child: ElevatedButton.icon(
                        onPressed: () => ExternalActions.openUrl(widget.url),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: const Text('Open Secure Page'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                if (_progress < 100)
                  LinearProgressIndicator(
                    value: _progress / 100,
                    minHeight: 2.5,
                    backgroundColor: AppColors.surfaceMuted,
                    color: AppColors.gold,
                  ),
                Expanded(child: WebViewWidget(controller: _controller!)),
              ],
            ),
    );
  }
}
