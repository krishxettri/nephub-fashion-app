import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_models.dart';
import '../services/woocommerce_api.dart';

class OrderProvider extends ChangeNotifier {
  static const _prefOrdersKey = 'nephub_orders_v1';
  static const _prefAddressKey = 'nephub_address_v1';

  List<LocalOrder> _orders = [];
  CheckoutAddress _savedAddress = const CheckoutAddress();
  bool _isRefreshing = false;

  OrderProvider() {
    _load();
  }

  List<LocalOrder> get orders => List.unmodifiable(_orders);
  CheckoutAddress get savedAddress => _savedAddress;
  bool get isRefreshing => _isRefreshing;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawOrders = prefs.getString(_prefOrdersKey);
    if (rawOrders != null && rawOrders.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawOrders);
        if (decoded is List) {
          _orders = decoded
              .whereType<Map<String, dynamic>>()
              .map(LocalOrder.fromJson)
              .toList();
        }
      } catch (_) {}
    }

    final rawAddr = prefs.getString(_prefAddressKey);
    if (rawAddr != null && rawAddr.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawAddr);
        if (decoded is Map<String, dynamic>) {
          _savedAddress = CheckoutAddress.fromJson(decoded);
        }
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _persistOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefOrdersKey,
      jsonEncode(_orders.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveAddress(CheckoutAddress address) async {
    _savedAddress = address;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefAddressKey, jsonEncode(address.toJson()));
  }

  Future<void> recordOrder(LocalOrder order) async {
    _orders.insert(0, order);
    notifyListeners();
    await _persistOrders();
  }

  /// Refreshes live WooCommerce status for every order that has a stored orderKey.
  Future<int> refreshOrderStatuses(WooCommerceApi api) async {
    if (_isRefreshing) return 0;
    _isRefreshing = true;
    notifyListeners();

    var updatedCount = 0;
    try {
      for (var i = 0; i < _orders.length; i++) {
        final order = _orders[i];
        final key = order.orderKey;
        final id = int.tryParse(order.orderId);
        final email = order.address.email.isNotEmpty
            ? order.address.email
            : _savedAddress.email;
        if (key == null || key.isEmpty || id == null || email.isEmpty) continue;
        try {
          final liveStatus = await api.fetchOrderStatus(
            orderId: id,
            orderKey: key,
            billingEmail: email,
          );
          if (liveStatus != null &&
              liveStatus.isNotEmpty &&
              liveStatus != order.status) {
            _orders[i] = order.copyWith(status: liveStatus);
            updatedCount++;
          }
        } catch (_) {
          // Keep existing cached status if a single lookup fails.
        }
      }
      if (updatedCount > 0) {
        await _persistOrders();
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
    return updatedCount;
  }

  /// Refreshes one specific order (optionally linking a user-supplied orderKey
  /// for older orders placed before orderKey sync was added).
  Future<String?> refreshSingleOrder({
    required WooCommerceApi api,
    required String orderId,
    String? overrideOrderKey,
    String? overrideEmail,
  }) async {
    final idx = _orders.indexWhere((o) => o.orderId == orderId);
    if (idx < 0) return 'Order not found.';
    final order = _orders[idx];
    final id = int.tryParse(order.orderId);
    final key = (overrideOrderKey != null && overrideOrderKey.trim().isNotEmpty)
        ? overrideOrderKey.trim()
        : (order.orderKey ?? '');
    final email = (overrideEmail != null && overrideEmail.trim().isNotEmpty)
        ? overrideEmail.trim()
        : (order.address.email.isNotEmpty
            ? order.address.email
            : _savedAddress.email);

    if (id == null || key.isEmpty || email.isEmpty) {
      return 'Order key is required to fetch live status.';
    }

    try {
      final liveStatus = await api.fetchOrderStatus(
        orderId: id,
        orderKey: key,
        billingEmail: email,
      );
      if (liveStatus != null && liveStatus.isNotEmpty) {
        _orders[idx] = order.copyWith(status: liveStatus, orderKey: key);
        notifyListeners();
        await _persistOrders();
        return null;
      }
      return 'Could not retrieve live order status.';
    } catch (e) {
      return e.toString();
    }
  }
}
