import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import '../services/external_actions.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'policy_reader_screen.dart';
import 'webview_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();
    final s = locale.strings;
    final orderCount = context.watch<OrderProvider>().orders.length;

    return Scaffold(
      appBar: AppBar(title: Text(s.navAccount)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.charcoal,
              borderRadius: BorderRadius.circular(16),
            ),
            child: auth.isLoggedIn
                ? _buildLoggedInCard(context, auth, s)
                : _buildLoggedOutCard(context, s),
          ),
          const SizedBox(height: 18),
          _MenuSection(
            children: [
              _MenuTile(
                icon: Icons.receipt_long_outlined,
                title: s.myOrders,
                trailingText: orderCount > 0 ? '$orderCount' : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const OrdersScreen()),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.language,
                title: s.language,
                trailingText: s.switchLangLabel,
                onTap: () => locale.toggleLanguage(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SectionLabel(s.contactSupport),
          _MenuSection(
            children: [
              _MenuTile(
                icon: Icons.chat_outlined,
                iconColor: AppColors.whatsapp,
                title: s.chatWhatsApp,
                subtitle: AppConfig.supportPhone,
                onTap: () => ExternalActions.openWhatsApp(),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.phone_outlined,
                title: s.callStore,
                subtitle: AppConfig.supportPhone,
                onTap: () => ExternalActions.callSupport(),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.email_outlined,
                title: s.emailStore,
                subtitle: AppConfig.supportEmail,
                onTap: () => ExternalActions.emailSupport(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SectionLabel(s.storePolicies),
          _MenuSection(
            children: [
              _MenuTile(
                icon: Icons.local_shipping_outlined,
                title: s.deliveryPolicy,
                onTap: () => _openPolicy(
                  context,
                  s.deliveryPolicy,
                  AppConfig.deliveryPolicySlug,
                  AppConfig.deliveryPolicyUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.assignment_return_outlined,
                title: s.returnPolicy,
                onTap: () => _openPolicy(
                  context,
                  s.returnPolicy,
                  AppConfig.returnPolicySlug,
                  AppConfig.returnPolicyUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.privacy_tip_outlined,
                title: s.privacyPolicy,
                onTap: () => _openPolicy(
                  context,
                  s.privacyPolicy,
                  AppConfig.privacyPolicySlug,
                  AppConfig.privacyPolicyUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.description_outlined,
                title: s.termsConditions,
                onTap: () => _openPolicy(
                  context,
                  s.termsConditions,
                  AppConfig.termsSlug,
                  AppConfig.termsUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.storefront_outlined,
                title: s.aboutUs,
                onTap: () => _openPolicy(
                  context,
                  s.aboutUs,
                  AppConfig.aboutUsSlug,
                  AppConfig.aboutUsUrl,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Text(
                  '${AppConfig.appName} • ${AppConfig.locationLabel}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'CR No. ${AppConfig.crNumber} • nephubfashion.qa',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLoggedOutCard(BuildContext context, dynamic s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline,
                color: AppColors.charcoal,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.myAccountWeb as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.myAccountWebSub as String,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 44,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.charcoal,
              minimumSize: const Size(double.infinity, 44),
            ),
            onPressed: () async {
              final ok = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
              if (ok == true && context.mounted) {
                final auth = context.read<AuthProvider>();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${s.welcomeBack as String}, ${auth.displayName}!'),
                  ),
                );
              }
            },
            child: Text(s.myAccountWeb as String),
          ),
        ),
      ],
    );
  }

  Widget _buildLoggedInCard(
    BuildContext context,
    AuthProvider auth,
    dynamic s,
  ) {
    final initial = auth.displayName.isNotEmpty
        ? auth.displayName[0].toUpperCase()
        : 'U';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
              child: Text(
                initial,
                style: const TextStyle(
                  color: AppColors.charcoal,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF4ADE80).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      s.signedInBadge as String,
                      style: const TextStyle(
                        color: Color(0xFF86EFAC),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${s.helloUser as String}, ${auth.displayName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    auth.email.isNotEmpty
                        ? auth.email
                        : (s.manageAccountSub as String),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.charcoal,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () => _openWeb(
                    context,
                    s.openMyAccount as String,
                    AppConfig.myAccountUrl,
                    syncWooAuth: true,
                  ),
                  child: Text(s.openMyAccount as String),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 44,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () async {
                    await AppWebViewScreen.clearSessionCookies();
                    await auth.setLoggedOut();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.loggedOutMsg as String)),
                    );
                  },
                  child: Text(s.logOut as String),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openWeb(
    BuildContext context,
    String title,
    String url, {
    bool syncWooAuth = false,
    bool closeOnLoginSuccess = false,
  }) async {
    final loggedInNow = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AppWebViewScreen(
          title: title,
          url: url,
          syncWooAuth: syncWooAuth,
          closeOnLoginSuccess: closeOnLoginSuccess,
        ),
      ),
    );
    if (loggedInNow == true && context.mounted) {
      final auth = context.read<AuthProvider>();
      final s = context.read<LocaleProvider>().strings;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${s.welcomeBack}, ${auth.displayName}!'),
        ),
      );
    }
  }

  void _openPolicy(
    BuildContext context,
    String title,
    String slug,
    String fallbackUrl,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PolicyReaderScreen(
          title: title,
          slug: slug,
          fallbackUrl: fallbackUrl,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: AppColors.textMuted,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final List<Widget> children;
  const _MenuSection({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.charcoal, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText!,
              style: const TextStyle(
                color: AppColors.goldDark,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
        ],
      ),
      onTap: onTap,
    );
  }
}
