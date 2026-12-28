import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/network_image_view.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback? onBrowseShop;

  const CartScreen({super.key, this.onBrowseShop});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.navCart} (${cart.totalQuantity})'),
      ),
      body: cart.isEmpty
          ? EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              title: s.cartEmpty,
              subtitle: s.cartEmptySub,
              actionLabel: s.shopNow,
              onAction: () {
                if (widget.onBrowseShop != null) {
                  widget.onBrowseShop!();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      ...cart.items.map((item) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                AppNetworkImage(
                                  imageUrl: item.imageUrl,
                                  width: 78,
                                  height: 92,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (item.optionsLabel.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          item.optionsLabel,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        cart.formatQar(item.lineTotal),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.charcoal,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          _QtyBtn(
                                            icon: Icons.remove,
                                            onTap: () => cart.updateQuantity(
                                              item.key,
                                              item.quantity - 1,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            child: Text(
                                              '${item.quantity}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          _QtyBtn(
                                            icon: Icons.add,
                                            onTap: () => cart.updateQuantity(
                                              item.key,
                                              item.quantity + 1,
                                            ),
                                          ),
                                          const Spacer(),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: AppColors.crimson,
                                              size: 20,
                                            ),
                                            onPressed: () =>
                                                cart.removeItem(item.key),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponCtrl,
                              decoration: InputDecoration(
                                hintText: s.couponHint,
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 48,
                            width: 104,
                            child: OutlinedButton(
                              onPressed: cart.isSyncing
                                  ? null
                                  : () async {
                                      final ok = await cart
                                          .applyCoupon(_couponCtrl.text);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? s.couponApplied
                                                : (cart.lastError ??
                                                    'Invalid coupon'),
                                          ),
                                        ),
                                      );
                                      if (ok) _couponCtrl.clear();
                                    },
                              child: Text(s.apply),
                            ),
                          ),
                        ],
                      ),
                      if (cart.coupons.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: cart.coupons
                              .map((code) => Chip(
                                    label: Text(code.toUpperCase()),
                                    onDeleted: () => cart.removeCoupon(code),
                                  ))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TotalRow(
                          label: s.subtotal,
                          value: cart.formatQar(cart.subtotal),
                        ),
                        if (cart.discountTotal > 0)
                          _TotalRow(
                            label: s.discount,
                            value: '-${cart.formatQar(cart.discountTotal)}',
                            valueColor: AppColors.success,
                          ),
                        _TotalRow(
                          label: s.shipping,
                          value: cart.shippingTotal == 0
                              ? s.free
                              : cart.formatQar(cart.shippingTotal),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(),
                        ),
                        _TotalRow(
                          label: s.total,
                          value: cart.formatQar(cart.grandTotal),
                          bold: true,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: cart.isSyncing
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const CheckoutScreen(),
                                    ),
                                  ),
                          child: Text(s.proceedCheckout),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _TotalRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
