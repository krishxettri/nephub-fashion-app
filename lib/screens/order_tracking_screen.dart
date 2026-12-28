import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/catalog_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import '../services/external_actions.dart';
import '../widgets/order_status_badge.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final _keyCtrl = TextEditingController();
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh(silent: true);
    });
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool silent = false, String? overrideKey}) async {
    final orders = context.read<OrderProvider>();
    final api = context.read<CatalogProvider>().api;
    final s = context.read<LocaleProvider>().strings;

    final matches = orders.orders.where((o) => o.orderId == widget.orderId);
    if (matches.isEmpty) return;
    final current = matches.first;
    final effectiveKey = overrideKey ?? current.orderKey;
    if (effectiveKey == null || effectiveKey.trim().isEmpty) {
      return;
    }

    setState(() => _refreshing = true);
    final err = await orders.refreshSingleOrder(
      api: api,
      orderId: widget.orderId,
      overrideOrderKey: overrideKey,
    );
    if (!mounted) return;
    setState(() => _refreshing = false);

    if (!silent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? s.statusUpdated),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final orderProvider = context.watch<OrderProvider>();
    final matches =
        orderProvider.orders.where((o) => o.orderId == widget.orderId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.trackDelivery)),
        body: const Center(child: Text('Order not found.')),
      );
    }

    final order = matches.first;
    final step = order.trackingStep;
    final fmt = DateFormat('dd MMM yyyy • hh:mm a');
    final hasKey = order.orderKey != null && order.orderKey!.isNotEmpty;

    final steps = [
      (title: s.stepPlaced, sub: s.stepPlacedSub, icon: Icons.receipt_long_outlined),
      (title: s.stepProcessing, sub: s.stepProcessingSub, icon: Icons.inventory_2_outlined),
      (title: s.stepOutForDelivery, sub: s.stepOutForDeliverySub, icon: Icons.local_shipping_outlined),
      (title: s.stepDelivered, sub: s.stepDeliveredSub, icon: Icons.check_circle_outline),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.trackDelivery} #${order.orderId}'),
        actions: [
          if (hasKey)
            IconButton(
              tooltip: s.refreshStatus,
              icon: _refreshing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.goldDark,
                      ),
                    )
                  : const Icon(Icons.refresh),
              onPressed: _refreshing ? null : () => _refresh(),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.goldDark,
        onRefresh: () => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header summary card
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order #${order.orderId}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      OrderStatusBadge(order: order),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fmt.format(order.createdAt),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.paymentMethod == 'cod'
                            ? s.codOption
                            : order.paymentMethod.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${order.currencyCode} ${order.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Timeline Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: step == -1
                  ? Row(
                      children: [
                        const Icon(
                          Icons.cancel_outlined,
                          color: AppColors.crimson,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.orderCancelledTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.crimson,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Status: ${order.statusLabel}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(steps.length, (i) {
                        final item = steps[i];
                        final done = i <= step;
                        final active = i == step;
                        final isLast = i == steps.length - 1;
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 34,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: done
                                            ? (i == 3
                                                ? AppColors.success
                                                : AppColors.goldDark)
                                            : AppColors.surfaceMuted,
                                        shape: BoxShape.circle,
                                        border: active
                                            ? Border.all(
                                                color: AppColors.gold,
                                                width: 3,
                                              )
                                            : null,
                                      ),
                                      child: Icon(
                                        done ? Icons.check : item.icon,
                                        size: 15,
                                        color: done
                                            ? Colors.white
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                    if (!isLast)
                                      Expanded(
                                        child: Container(
                                          width: 2,
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 3,
                                          ),
                                          color: i < step
                                              ? AppColors.goldDark
                                              : AppColors.border,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    bottom: isLast ? 0 : 18,
                                    top: 2,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          fontWeight: done
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          fontSize: 14.5,
                                          color: done
                                              ? AppColors.textPrimary
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.sub,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
            ),

            // Optional Order Key sync for legacy pre-update orders (#35891, #35892)
            if (!hasKey) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.legacyOrderNote,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _keyCtrl,
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: s.orderKeyLabel,
                              hintText: s.orderKeyHint,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 46,
                          width: 96,
                          child: ElevatedButton(
                            onPressed: _refreshing
                                ? null
                                : () {
                                    final key = _keyCtrl.text.trim();
                                    if (key.isEmpty) return;
                                    _refresh(overrideKey: key);
                                  },
                            child: Text(s.apply),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Order Items & Delivery Address Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.orderItems,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...order.items.map(
                    (it) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${it.quantity}x ${it.name}${it.optionsLabel.isNotEmpty ? " (${it.optionsLabel})" : ""}',
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                          Text(
                            '${it.currencyCode} ${it.lineTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 22),
                  Text(
                    s.deliveryAddress,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      order.address.fullName,
                      order.address.phone,
                      order.address.address1,
                      '${order.address.city}, Qatar',
                    ].where((e) => e.trim().isNotEmpty).join('\n'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.whatsapp,
                foregroundColor: Colors.white,
              ),
              onPressed: () => ExternalActions.openWhatsApp(
                message:
                    'Hello NepHub Fashion Qatar, please share delivery update for Order #${order.orderId} (Current status: ${order.statusLabel}).',
              ),
              icon: const Icon(Icons.chat_outlined, size: 19),
              label: Text(s.trackViaWhatsApp),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
