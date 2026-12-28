import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/cart_models.dart';
import '../models/product.dart';
import '../services/woocommerce_api.dart';

class CartProvider extends ChangeNotifier {
  static const _prefCartKey = 'nephub_cart_items_v1';
  static const _prefCouponsKey = 'nephub_cart_coupons_v1';

  final WooCommerceApi api;

  List<CartItem> _items = [];
  List<String> _coupons = [];
  List<ShippingRateOption> _shippingRates = [];
  double? _remoteSubtotal;
  double? _remoteDiscount;
  double? _remoteShipping;
  double? _remoteTotal;
  bool _isSyncing = false;
  String? _lastError;

  CartProvider({required this.api}) {
    _loadLocal();
  }

  List<CartItem> get items => List.unmodifiable(_items);
  List<String> get coupons => List.unmodifiable(_coupons);
  List<ShippingRateOption> get shippingRates => List.unmodifiable(_shippingRates);
  bool get isSyncing => _isSyncing;
  String? get lastError => _lastError;
  bool get isEmpty => _items.isEmpty;

  int get totalQuantity =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _remoteSubtotal ??
      _items.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get discountTotal => _remoteDiscount ?? 0;

  double get shippingTotal {
    if (_items.isEmpty) return 0;
    if (_remoteShipping != null) return _remoteShipping!;
    return subtotal >= AppConfig.freeDeliveryThresholdQar
        ? 0
        : AppConfig.standardDeliveryFeeQar;
  }

  double get grandTotal {
    if (_items.isEmpty) return 0;
    if (_remoteTotal != null) return _remoteTotal!;
    final calc = subtotal - discountTotal + shippingTotal;
    return calc < 0 ? 0 : calc;
  }

  String formatQar(double amount) =>
      '${AppConfig.currencyDisplay} ${amount.toStringAsFixed(2)}';

  Future<void> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefCartKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _items = decoded
              .whereType<Map<String, dynamic>>()
              .map(CartItem.fromJson)
              .toList();
        }
      } catch (_) {}
    }
    _coupons = prefs.getStringList(_prefCouponsKey) ?? [];
    notifyListeners();
  }

  Future<void> _saveLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefCartKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
    await prefs.setStringList(_prefCouponsKey, _coupons);
  }

  void _clearRemoteTotals() {
    _remoteSubtotal = null;
    _remoteDiscount = null;
    _remoteShipping = null;
    _remoteTotal = null;
  }

  Future<void> addProduct({
    required Product product,
    int? variationId,
    Map<String, String> selectedOptions = const {},
    int quantity = 1,
  }) async {
    _lastError = null;
    final optionKey = selectedOptions.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    final itemKey =
        '${product.id}_${variationId ?? 0}_$optionKey';

    final existingIdx = _items.indexWhere((i) => i.key == itemKey);
    if (existingIdx >= 0) {
      final existing = _items[existingIdx];
      _items[existingIdx] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _items.add(CartItem(
        key: itemKey,
        productId: product.id,
        variationId: variationId,
        name: product.name,
        imageUrl: product.primaryImageUrl,
        unitPrice: product.price,
        quantity: quantity,
        currencyCode: product.currencyCode,
        selectedOptions: selectedOptions,
      ));
    }
    _clearRemoteTotals();
    notifyListeners();
    await _saveLocal();
  }

  Future<void> updateQuantity(String itemKey, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(itemKey);
      return;
    }
    final idx = _items.indexWhere((i) => i.key == itemKey);
    if (idx < 0) return;
    _items[idx] = _items[idx].copyWith(quantity: newQuantity);
    _clearRemoteTotals();
    notifyListeners();
    await _saveLocal();
  }

  Future<void> removeItem(String itemKey) async {
    _items.removeWhere((i) => i.key == itemKey);
    if (_items.isEmpty) {
      _coupons = [];
      _shippingRates = [];
    }
    _clearRemoteTotals();
    notifyListeners();
    await _saveLocal();
  }

  Future<void> clearCart() async {
    _items = [];
    _coupons = [];
    _shippingRates = [];
    _clearRemoteTotals();
    notifyListeners();
    await _saveLocal();
  }

  /// Attempts live coupon validation through WooCommerce Store API.
  Future<bool> applyCoupon(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;
    _isSyncing = true;
    _lastError = null;
    notifyListeners();
    try {
      await api.ensureCartSynced(_items);
      final snap = await api.applyCoupon(trimmed);
      _applySnapshotTotals(snap);
      return true;
    } catch (e) {
      _lastError = e.toString();
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
      await _saveLocal();
    }
  }

  Future<void> removeCoupon(String code) async {
    _isSyncing = true;
    _lastError = null;
    notifyListeners();
    try {
      final snap = await api.removeCoupon(code);
      _applySnapshotTotals(snap);
    } catch (_) {
      _coupons.remove(code);
      _clearRemoteTotals();
    } finally {
      _isSyncing = false;
      notifyListeners();
      await _saveLocal();
    }
  }

  void _applySnapshotTotals(RemoteCartSnapshot snap) {
    _coupons = List<String>.from(snap.coupons);
    _shippingRates = snap.shippingRates;
    _remoteSubtotal = snap.subtotal;
    _remoteDiscount = snap.discountTotal;
    _remoteShipping = snap.shippingTotal;
    _remoteTotal = snap.total;
  }

  /// Syncs cart to WooCommerce and submits a real COD order via Store API.
  Future<LocalOrder> placeCashOnDeliveryOrder(CheckoutAddress address) async {
    _isSyncing = true;
    _lastError = null;
    notifyListeners();

    final itemsSnapshot = List<CartItem>.from(_items);
    final totalSnapshot = grandTotal;
    final shippingSnapshot = shippingTotal;
    final discountSnapshot = discountTotal;

    try {
      final synced = await api.ensureCartSynced(itemsSnapshot);
      for (final c in _coupons) {
        try {
          await api.applyCoupon(c);
        } catch (_) {}
      }

      final res = await api.submitCheckout(
        address: address,
        paymentMethod: 'cod',
      );

      final order = LocalOrder(
        orderId: res.orderId > 0 ? '${res.orderId}' : 'NH-${DateTime.now().millisecondsSinceEpoch}',
        orderKey: res.orderKey,
        status: res.status,
        paymentMethod: res.paymentMethod,
        total: synced.total > 0 ? synced.total : totalSnapshot,
        shippingTotal: synced.shippingTotal > 0 ? synced.shippingTotal : shippingSnapshot,
        discountTotal: synced.discountTotal > 0 ? synced.discountTotal : discountSnapshot,
        currencyCode: AppConfig.currencyCode,
        createdAt: DateTime.now(),
        items: itemsSnapshot,
        address: address,
        redirectUrl: res.redirectUrl,
      );

      await clearCart();
      return order;
    } catch (e) {
      _lastError = e.toString();
      rethrow;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Ensures items are pushed into WooCommerce Store API session before handing off
  /// to web checkout for Qatar online card/NAPS gateways.
  Future<void> syncForWebCheckout() async {
    _isSyncing = true;
    notifyListeners();
    try {
      await api.ensureCartSynced(_items);
      for (final c in _coupons) {
        try {
          await api.applyCoupon(c);
        } catch (_) {}
      }
    } catch (_) {
      // Even if sync fails, user can still complete checkout on nephubfashion.qa.
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
