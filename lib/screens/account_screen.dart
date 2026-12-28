import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import '../services/external_actions.dart';
import 'orders_screen.dart';
import 'webview_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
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
            child: Column(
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
                            s.myAccountWeb,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.myAccountWebSub,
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
                    onPressed: () => _openWeb(
                      context,
                      s.myAccountWeb,
                      AppConfig.myAccountUrl,
                    ),
                    child: Text(s.myAccountWeb),
                  ),
                ),
              ],
            ),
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
                onTap: () => _openWeb(
                  context,
                  s.deliveryPolicy,
                  AppConfig.deliveryPolicyUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.assignment_return_outlined,
                title: s.returnPolicy,
                onTap: () => _openWeb(
                  context,
                  s.returnPolicy,
                  AppConfig.returnPolicyUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.privacy_tip_outlined,
                title: s.privacyPolicy,
                onTap: () => _openWeb(
                  context,
                  s.privacyPolicy,
                  AppConfig.privacyPolicyUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.description_outlined,
                title: s.termsConditions,
                onTap: () => _openWeb(
                  context,
                  s.termsConditions,
                  AppConfig.termsUrl,
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.storefront_outlined,
                title: s.aboutUs,
                onTap: () => _openWeb(
                  context,
                  s.aboutUs,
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

  void _openWeb(BuildContext context, String title, String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AppWebViewScreen(title: title, url: url),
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
