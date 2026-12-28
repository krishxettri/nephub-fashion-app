import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../models/cart_models.dart';
import '../providers/auth_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_status_badge.dart';
import 'forgot_password_screen.dart';
import 'order_tracking_screen.dart';
import 'webview_screen.dart';

class MyAccountScreen extends StatefulWidget {
  final int initialTabIndex;

  const MyAccountScreen({super.key, this.initialTabIndex = 0});

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  final _addressFormKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _selectedCity = AppConfig.qatarCities.first;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final api = context.read<CatalogProvider>().api;
      context.read<OrderProvider>().refreshOrderStatuses(api);
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrderProvider>().orders;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.openMyAccount),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.charcoal,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.goldDark,
          indicatorWeight: 2.5,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(icon: const Icon(Icons.person_outline, size: 19), text: s.profileTab),
            Tab(
              icon: const Icon(Icons.receipt_long_outlined, size: 19),
              text: orders.isNotEmpty ? '${s.ordersTab} (${orders.length})' : s.ordersTab,
            ),
            Tab(icon: const Icon(Icons.location_on_outlined, size: 19), text: s.addressTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildProfileTab(context, auth, s),
          _buildOrdersTab(context, orders, s),
          _buildAddressTab(context, s),
        ],
      ),
    );
  }

  Widget _buildProfileTab(
    BuildContext context,
    AuthProvider auth,
    dynamic s,
  ) {
    final initial = auth.displayName.isNotEmpty
        ? auth.displayName[0].toUpperCase()
        : 'U';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.charcoal,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppColors.charcoal,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                auth.displayName.isNotEmpty ? auth.displayName : 'Customer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (auth.email.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  auth.email,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(s.username as String),
                trailing: Text(
                  auth.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (auth.email.isNotEmpty) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text(s.emailLabel as String),
                  subtitle: Text(auth.email),
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.lock_reset_rounded, color: AppColors.goldDark),
                title: Text(s.resetPasswordTitle as String),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ForgotPasswordScreen(initialEmail: auth.email),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.crimson,
            side: BorderSide(color: AppColors.crimson.withValues(alpha: 0.4)),
          ),
          onPressed: () async {
            await AppWebViewScreen.clearSessionCookies();
            await auth.setLoggedOut();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.loggedOutMsg as String)),
            );
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.logout, size: 18),
          label: Text(s.logOut as String),
        ),
      ],
    );
  }

  Widget _buildOrdersTab(
    BuildContext context,
    List<LocalOrder> orders,
    dynamic s,
  ) {
    final fmt = DateFormat('dd MMM yyyy • hh:mm a');
    if (orders.isEmpty) {
      return EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: s.noOrdersYet as String,
        subtitle: s.noOrdersSub as String,
        actionLabel: s.viewWebsiteOrders as String,
        onAction: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AppWebViewScreen(
              title: s.viewWebsiteOrders as String,
              url: AppConfig.myAccountOrdersUrl,
              syncWooAuth: false, // Never let WebView log out a JWT session!
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.goldDark,
      onRefresh: () async {
        final api = context.read<CatalogProvider>().api;
        await context.read<OrderProvider>().refreshOrderStatuses(api);
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, idx) {
          if (idx == orders.length) {
            return OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AppWebViewScreen(
                    title: s.viewWebsiteOrders as String,
                    url: AppConfig.myAccountOrdersUrl,
                    syncWooAuth: false,
                  ),
                ),
              ),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(s.viewWebsiteOrders as String),
            );
          }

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
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          o.paymentMethod == 'cod'
                              ? (s.codOption as String)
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
                    const SizedBox(height: 8),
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
                          s.trackDelivery as String,
                          style: const TextStyle(
                            color: AppColors.goldDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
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
    );
  }

  Widget _buildAddressTab(BuildContext context, dynamic s) {
    return Form(
      key: _addressFormKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            s.deliveryAddress as String,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _firstNameCtrl,
                  decoration: InputDecoration(labelText: s.firstName as String),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? (s.requiredField as String)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _lastNameCtrl,
                  decoration: InputDecoration(labelText: s.lastName as String),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? (s.requiredField as String)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: s.phone as String,
              hintText: '+974 5000 0000',
            ),
            validator: (v) => (v == null || v.trim().length < 7)
                ? (s.requiredField as String)
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: s.email as String),
            validator: (v) {
              final val = (v ?? '').trim();
              if (val.isEmpty || !val.contains('@')) {
                return s.invalidEmail as String;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCity,
            decoration: InputDecoration(labelText: s.cityArea as String),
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
              labelText: s.addressLine as String,
              hintText: 'Zone 24, Street 810, Building 12, Flat 4',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? (s.requiredField as String)
                : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (!(_addressFormKey.currentState?.validate() ?? false)) return;
              await context.read<OrderProvider>().saveAddress(
                    CheckoutAddress(
                      firstName: _firstNameCtrl.text.trim(),
                      lastName: _lastNameCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      email: _emailCtrl.text.trim(),
                      city: _selectedCity,
                      address1: _addressCtrl.text.trim(),
                    ),
                  );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.addressSaved as String)),
              );
            },
            child: Text(s.saveAddress as String),
          ),
        ],
      ),
    );
  }
}
