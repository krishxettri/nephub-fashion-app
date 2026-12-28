import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class WishlistProvider extends ChangeNotifier {
  static const _prefKey = 'nephub_wishlist_v1';
  final Map<int, Product> _saved = {};

  WishlistProvider() {
    _load();
  }

  List<Product> get items => _saved.values.toList();
  int get count => _saved.length;

  bool isSaved(int productId) => _saved.containsKey(productId);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final entry in decoded.whereType<Map<String, dynamic>>()) {
          final p = Product.fromJson(entry);
          if (p.id > 0) _saved[p.id] = p;
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(_saved.values.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> toggle(Product product) async {
    if (_saved.containsKey(product.id)) {
      _saved.remove(product.id);
    } else {
      _saved[product.id] = product;
    }
    notifyListeners();
    await _save();
  }
}
