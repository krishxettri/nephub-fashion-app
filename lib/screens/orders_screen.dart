import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_status_badge.dart';
import 'login_screen.dart';
import 'order_tracking_screen.dart';
import 'webview_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAll();
    });
  }

  Future<void> _refreshAll() async {
    final api = context.read<CatalogProvider>().api;
    await context.read<OrderProvider>().refreshOrderStatuses(api);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final auth = context.watch<AuthProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final orders = orderProvider.orders;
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
          if (orders.isNotEmpty)
            IconButton(
              tooltip: s.refreshStatus,
              icon: orderProvider.isRefreshing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.goldDark,
                      ),
                    )
                  : const Icon(Icons.refresh),
              onPressed: orderProvider.isRefreshing ? null : _refreshAll,
            ),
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
          : RefreshIndicator(
              color: AppColors.goldDark,
              onRefresh: _refreshAll,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final o = orders[idx];
                  return Material(
                    color: AppColors.surface,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OrderTrackingScreen(orderId: o.orderId),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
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
                                OrderStatusBadge(order: o),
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
                            ...o.items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                              ),
                            ),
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
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Icon(
                                  Icons.local_shipping_outlined,
                                  size: 16,
                                  color: AppColors.goldDark,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  s.trackDelivery,
                                  style: const TextStyle(
                                    color: AppColors.goldDark,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                  color: AppColors.goldDark,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
