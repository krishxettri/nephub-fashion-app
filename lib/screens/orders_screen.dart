import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/empty_state.dart';
import 'login_screen.dart';
import 'webview_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>().orders;
    final fmt = DateFormat('dd MMM yyyy • hh:mm a');

    Future<void> openWebOrders() async {
      if (!auth.isLoggedIn) {
        final ok = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
        if (ok == true && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${s.welcomeBack}, ${auth.displayName}!')),
          );
        }
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AppWebViewScreen(
            title: s.viewWebsiteOrders,
            url: AppConfig.myAccountOrdersUrl,
            syncWooAuth: false,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.myOrders),
        actions: [
          TextButton(
            onPressed: openWebOrders,
            child: const Text(
              'Web Orders',
              style: TextStyle(
                color: AppColors.goldDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: orders.isEmpty
          ? EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: s.noOrdersYet,
              subtitle: s.noOrdersSub,
              actionLabel:
                  auth.isLoggedIn ? s.viewWebsiteOrders : s.myAccountWeb,
              onAction: openWebOrders,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final o = orders[idx];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${o.orderId}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              o.status.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.goldDark,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fmt.format(o.createdAt),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const Divider(height: 18),
                      ...o.items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity}x ${item.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                Text(
                                  '${item.currencyCode} ${item.lineTotal.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            o.paymentMethod == 'cod'
                                ? s.codOption
                                : o.paymentMethod.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${o.currencyCode} ${o.total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
