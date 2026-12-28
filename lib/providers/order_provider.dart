import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_models.dart';

class OrderProvider extends ChangeNotifier {
  static const _prefOrdersKey = 'nephub_orders_v1';
  static const _prefAddressKey = 'nephub_address_v1';

  List<LocalOrder> _orders = [];
  CheckoutAddress _savedAddress = const CheckoutAddress();

  OrderProvider() {
    _load();
  }

  List<LocalOrder> get orders => List.unmodifiable(_orders);
  CheckoutAddress get savedAddress => _savedAddress;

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

  Future<void> saveAddress(CheckoutAddress address) async {
    _savedAddress = address;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefAddressKey, jsonEncode(address.toJson()));
  }

  Future<void> recordOrder(LocalOrder order) async {
    _orders.insert(0, order);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefOrdersKey,
      jsonEncode(_orders.map((e) => e.toJson()).toList()),
    );
  }
}
