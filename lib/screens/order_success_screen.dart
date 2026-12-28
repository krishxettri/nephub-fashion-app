import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/cart_models.dart';
import '../providers/locale_provider.dart';
import '../services/external_actions.dart';
import 'order_tracking_screen.dart';
import 'orders_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final LocalOrder order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;

    return Scaffold(
      appBar: AppBar(title: Text(s.orderConfirmed)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: AppColors.successSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 46,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  s.orderConfirmed,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.orderConfirmedSub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _row(s.orderNumber, '#${order.orderId}'),
                      const SizedBox(height: 8),
                      _row(
                        s.paymentMethod,
                        order.paymentMethod == 'cod'
                            ? s.codOption
                            : order.paymentMethod.toUpperCase(),
                      ),
                      const SizedBox(height: 8),
                      _row(
                        s.total,
                        '${order.currencyCode} ${order.total.toStringAsFixed(2)}',
                        bold: true,
                      ),
                      const SizedBox(height: 8),
                      _row(s.cityArea, '${order.address.city}, Qatar'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderTrackingScreen(orderId: order.orderId),
                    ),
                  ),
                  icon: const Icon(Icons.local_shipping_outlined, size: 18),
                  label: Text(s.trackDelivery),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(s.continueShopping),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                  child: Text(
                    s.viewOrders,
                    style: const TextStyle(color: AppColors.goldDark),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => ExternalActions.openWhatsApp(
                    message:
                        'Hello NepHub Fashion, I just placed Order #${order.orderId} (${order.currencyCode} ${order.total.toStringAsFixed(2)}).',
                  ),
                  icon: const Icon(Icons.chat_outlined,
                      size: 18, color: AppColors.whatsapp),
                  label: Text(
                    s.chatWhatsApp,
                    style: const TextStyle(color: AppColors.whatsapp),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: const TextStyle(color: AppColors.textSecondary)),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
