import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../models/cart_models.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import 'order_success_screen.dart';
import 'webview_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _selectedCity = AppConfig.qatarCities.first;
  String _paymentMode = 'cod'; // 'cod' | 'online'
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final saved = context.read<OrderProvider>().savedAddress;
    final auth = context.read<AuthProvider>();
    _firstNameCtrl.text =
        saved.firstName.isNotEmpty ? saved.firstName : auth.firstName;
    _lastNameCtrl.text =
        saved.lastName.isNotEmpty ? saved.lastName : auth.lastName;
    _phoneCtrl.text = saved.phone;
    _emailCtrl.text = saved.email.isNotEmpty ? saved.email : auth.email;
    _addressCtrl.text = saved.address1;
    if (AppConfig.qatarCities.contains(saved.city)) {
      _selectedCity = saved.city;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(s.checkout)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              s.deliveryAddress,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstNameCtrl,
                    decoration: InputDecoration(labelText: s.firstName),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? s.requiredField : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _lastNameCtrl,
                    decoration: InputDecoration(labelText: s.lastName),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? s.requiredField : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: s.phone,
                hintText: '+974 5000 0000',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 7) ? s.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: s.email),
              validator: (v) {
                final val = (v ?? '').trim();
                if (val.isEmpty || !val.contains('@')) return s.invalidEmail;
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCity,
              decoration: InputDecoration(labelText: s.cityArea),
              items: AppConfig.qatarCities
                  .map((c) => DropdownMenuItem(value: c, child: Text('$c, Qatar')))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCity = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: s.addressLine,
                hintText: 'Zone 24, Street 810, Building 12, Flat 4',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: InputDecoration(labelText: s.orderNotes),
            ),
            const SizedBox(height: 22),
            Text(
              s.paymentMethod,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            _PaymentOptionTile(
              selected: _paymentMode == 'cod',
              icon: Icons.payments_outlined,
              title: s.codOption,
              subtitle: s.codOptionDesc,
              onTap: () => setState(() => _paymentMode = 'cod'),
            ),
            const SizedBox(height: 10),
            _PaymentOptionTile(
              selected: _paymentMode == 'online',
              icon: Icons.credit_card_outlined,
              title: s.onlineOption,
              subtitle: s.onlineOptionDesc,
              onTap: () => setState(() => _paymentMode = 'online'),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.subtotal,
                          style: const TextStyle(color: AppColors.textSecondary)),
                      Text(cart.formatQar(cart.subtotal),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.shipping,
                          style: const TextStyle(color: AppColors.textSecondary)),
                      Text(
                        cart.shippingTotal == 0
                            ? s.free
                            : cart.formatQar(cart.shippingTotal),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.total,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        cart.formatQar(cart.grandTotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _paymentMode == 'cod'
                          ? '${s.placeOrder} • ${cart.formatQar(cart.grandTotal)}'
                          : s.continueSecureCheckout,
                    ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final address = CheckoutAddress(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      city: _selectedCity,
      address1: _addressCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
    );

    final orderProvider = context.read<OrderProvider>();
    final cart = context.read<CartProvider>();

    setState(() => _submitting = true);
    await orderProvider.saveAddress(address);

    if (_paymentMode == 'online') {
      await cart.syncForWebCheckout();
      if (!mounted) return;
      setState(() => _submitting = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const AppWebViewScreen(
            title: 'Secure Checkout',
            url: AppConfig.checkoutUrl,
          ),
        ),
      );
      return;
    }

    try {
      final order = await cart.placeCashOnDeliveryOrder(address);
      await orderProvider.recordOrder(order);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order could not be submitted: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.goldSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.goldDark : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.goldDark : AppColors.textMuted,
              size: 20,
            ),
            const SizedBox(width: 10),
            Icon(icon, color: AppColors.charcoal, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
