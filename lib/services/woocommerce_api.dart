import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/cart_models.dart';
import '../models/product.dart';
import 'html_utils.dart';

class WooCommerceApiException implements Exception {
  final String message;
  final int? statusCode;

  const WooCommerceApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class WooCommerceApi {
  final http.Client _client;
  String? _cartToken;
  String? _nonce;

  WooCommerceApi({http.Client? client}) : _client = client ?? http.Client();

  String? get cartToken => _cartToken;

  void restoreTokens({String? cartToken, String? nonce}) {
    _cartToken = cartToken;
    _nonce = nonce;
  }

  Map<String, String> _headers({bool includeCartAuth = false}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (includeCartAuth) {
      if (_cartToken != null && _cartToken!.isNotEmpty) {
        headers['Cart-Token'] = _cartToken!;
      }
      if (_nonce != null && _nonce!.isNotEmpty) {
        headers['Nonce'] = _nonce!;
      }
    }
    return headers;
  }

  void _captureTokens(http.Response response) {
    response.headers.forEach((key, value) {
      final lower = key.toLowerCase();
      if (lower == 'cart-token' && value.isNotEmpty) {
        _cartToken = value;
      } else if (lower == 'nonce' && value.isNotEmpty) {
        _nonce = value;
      }
    });
  }

  dynamic _decodeOrThrow(http.Response response) {
    _captureTokens(response);
    final bodyText = response.body.trim();
    dynamic decoded;
    if (bodyText.isNotEmpty) {
      try {
        decoded = jsonDecode(bodyText);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    var msg = 'Request failed (${response.statusCode}).';
    if (decoded is Map<String, dynamic> && decoded['message'] is String) {
      msg = HtmlUtils.stripTags(decoded['message'] as String);
    }
    throw WooCommerceApiException(msg, statusCode: response.statusCode);
  }

  Future<List<ProductCategory>> fetchCategories({int perPage = 30}) async {
    final uri = Uri.parse(
      '${AppConfig.storeApiBase}/products/categories?per_page=$perPage&hide_empty=false',
    );
    final res = await _client.get(uri, headers: _headers()).timeout(
          const Duration(seconds: 20),
        );
    final data = _decodeOrThrow(res);
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ProductCategory.fromJson)
        .where((c) => c.slug != 'uncategorized')
        .toList();
  }

  Future<List<Product>> fetchProducts({
    int page = 1,
    int perPage = 24,
    int? categoryId,
    String? search,
    bool onSale = false,
    String orderBy = 'date',
    String order = 'desc',
  }) async {
    final params = <String, String>{
      'page': '$page',
      'per_page': '$perPage',
      'orderby': orderBy,
      'order': order,
    };
    if (categoryId != null && categoryId > 0) {
      params['category'] = '$categoryId';
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (onSale) {
      params['on_sale'] = 'true';
    }

    final uri = Uri.parse('${AppConfig.storeApiBase}/products')
        .replace(queryParameters: params);
    final res = await _client.get(uri, headers: _headers()).timeout(
          const Duration(seconds: 20),
        );
    final data = _decodeOrThrow(res);
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  Future<Product> fetchProduct(int productId) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/products/$productId');
    final res = await _client.get(uri, headers: _headers()).timeout(
          const Duration(seconds: 20),
        );
    final data = _decodeOrThrow(res);
    if (data is! Map<String, dynamic>) {
      throw const WooCommerceApiException('Invalid product response.');
    }
    return Product.fromJson(data);
  }

  Future<RemoteCartSnapshot> fetchCart() async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/cart');
    final res = await _client
        .get(uri, headers: _headers(includeCartAuth: true))
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  Future<RemoteCartSnapshot> addToCart({
    required int productId,
    required int quantity,
    int? variationId,
    Map<String, String> variationAttributes = const {},
  }) async {
    if (_nonce == null || _cartToken == null) {
      await fetchCart();
    }
    final payload = <String, dynamic>{
      'id': variationId ?? productId,
      'quantity': quantity,
    };
    if (variationAttributes.isNotEmpty) {
      payload['variation'] = variationAttributes.entries
          .map((e) => {'attribute': e.key, 'value': e.value})
          .toList();
    }

    final uri = Uri.parse('${AppConfig.storeApiBase}/cart/add-item');
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  Future<RemoteCartSnapshot> updateCartItemQuantity({
    required String itemKey,
    required int quantity,
  }) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/cart/update-item');
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode({'key': itemKey, 'quantity': quantity}),
        )
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  Future<RemoteCartSnapshot> removeCartItem(String itemKey) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/cart/remove-item');
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode({'key': itemKey}),
        )
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  Future<RemoteCartSnapshot> applyCoupon(String code) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/cart/apply-coupon');
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode({'code': code.trim()}),
        )
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  Future<RemoteCartSnapshot> removeCoupon(String code) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/cart/remove-coupon');
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode({'code': code.trim()}),
        )
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  Future<RemoteCartSnapshot> selectShippingRate({
    required int packageId,
    required String rateId,
  }) async {
    final uri =
        Uri.parse('${AppConfig.storeApiBase}/cart/select-shipping-rate');
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode({'package_id': packageId, 'rate_id': rateId}),
        )
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    return _parseCart(data);
  }

  /// Syncs a local cart snapshot to WooCommerce before calling checkout.
  Future<RemoteCartSnapshot> ensureCartSynced(List<CartItem> localItems) async {
    final remote = await fetchCart();
    if (localItems.isEmpty) return remote;
    for (final existing in remote.items) {
      await removeCartItem(existing.key);
    }
    var latest = remote;
    for (final item in localItems) {
      latest = await addToCart(
        productId: item.productId,
        variationId: item.variationId,
        quantity: item.quantity,
      );
    }
    return latest;
  }

  /// Submits a real WooCommerce order via Store API.
  /// This automatically triggers WooCommerce's built-in order emails
  /// to both the customer and the NepHub Fashion admin!
  Future<CheckoutResult> submitCheckout({
    required CheckoutAddress address,
    required String paymentMethod,
  }) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/checkout');
    final body = <String, dynamic>{
      'billing_address': address.toBillingPayload(),
      'shipping_address': address.toStoreApiPayload(),
      'customer_note': address.note.trim(),
      'payment_method': paymentMethod,
      'create_account': false,
    };
    final res = await _client
        .post(
          uri,
          headers: _headers(includeCartAuth: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    final data = _decodeOrThrow(res);
    if (data is! Map<String, dynamic>) {
      throw const WooCommerceApiException('Invalid checkout response.');
    }
    final paymentResult =
        (data['payment_result'] as Map<String, dynamic>?) ?? const {};
    return CheckoutResult(
      orderId: (data['order_id'] as num?)?.toInt() ?? 0,
      orderKey: data['order_key'] as String?,
      status: (data['status'] as String?) ?? 'processing',
      paymentMethod: (data['payment_method'] as String?) ?? paymentMethod,
      redirectUrl: paymentResult['redirect_url'] as String?,
    );
  }

  /// Fetches live order status from WooCommerce Store API using the customer's
  /// order_key and billing email (no admin keys required!).
  Future<String?> fetchOrderStatus({
    required int orderId,
    required String orderKey,
    required String billingEmail,
  }) async {
    final uri = Uri.parse('${AppConfig.storeApiBase}/order/$orderId').replace(
      queryParameters: {
        'key': orderKey.trim(),
        'billing_email': billingEmail.trim(),
      },
    );
    final res = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 20));
    final data = _decodeOrThrow(res);
    if (data is Map<String, dynamic> && data['status'] is String) {
      return (data['status'] as String).trim();
    }
    return null;
  }

  static double _parseMinor(dynamic value, int minorUnit) {
    final raw = double.tryParse('$value') ?? 0;
    if (minorUnit <= 0) return raw;
    var div = 1.0;
    for (var i = 0; i < minorUnit; i++) {
      div *= 10;
    }
    return raw / div;
  }

  RemoteCartSnapshot _parseCart(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      return const RemoteCartSnapshot(
        items: [],
        coupons: [],
        shippingRates: [],
        subtotal: 0,
        discountTotal: 0,
        shippingTotal: 0,
        total: 0,
        paymentMethods: [],
      );
    }

    final totals = (raw['totals'] as Map<String, dynamic>?) ?? const {};
    final minor = (totals['currency_minor_unit'] as num?)?.toInt() ?? 2;
    final currency =
        (totals['currency_code'] as String?) ?? AppConfig.currencyCode;

    final items = ((raw['items'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((j) {
      final images = (j['images'] as List?) ?? const [];
      final firstImg = images.isNotEmpty && images.first is Map<String, dynamic>
          ? ((images.first as Map<String, dynamic>)['src'] as String?) ?? ''
          : '';
      final prices = (j['prices'] as Map<String, dynamic>?) ?? const {};
      final itemMinor = (prices['currency_minor_unit'] as num?)?.toInt() ?? minor;
      final variation = (j['variation'] as List?) ?? const [];
      final opts = <String, String>{};
      for (final v in variation.whereType<Map<String, dynamic>>()) {
        final attr = HtmlUtils.decodeEntities((v['attribute'] as String?) ?? '');
        final val = HtmlUtils.decodeEntities((v['value'] as String?) ?? '');
        if (attr.isNotEmpty && val.isNotEmpty) opts[attr] = val;
      }
      return CartItem(
        key: (j['key'] as String?) ?? '',
        productId: (j['id'] as num?)?.toInt() ?? 0,
        name: HtmlUtils.decodeEntities((j['name'] as String?) ?? ''),
        imageUrl: firstImg,
        unitPrice: _parseMinor(prices['price'] ?? '0', itemMinor),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        currencyCode: currency,
        selectedOptions: opts,
      );
    }).toList();

    final coupons = ((raw['coupons'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((c) => (c['code'] as String?) ?? '')
        .where((c) => c.isNotEmpty)
        .toList();

    final rates = <ShippingRateOption>[];
    for (final pkg in ((raw['shipping_rates'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()) {
      for (final r in ((pkg['shipping_rates'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()) {
        final rMinor = (r['currency_minor_unit'] as num?)?.toInt() ?? minor;
        rates.add(ShippingRateOption(
          rateId: (r['rate_id'] as String?) ?? '',
          name: HtmlUtils.decodeEntities((r['name'] as String?) ?? ''),
          price: _parseMinor(r['price'] ?? '0', rMinor),
          selected: (r['selected'] as bool?) ?? false,
        ));
      }
    }

    final paymentMethods = ((raw['payment_methods'] as List?) ?? const [])
        .map((e) => '$e')
        .where((e) => e.isNotEmpty)
        .toList();

    return RemoteCartSnapshot(
      items: items,
      coupons: coupons,
      shippingRates: rates,
      subtotal: _parseMinor(totals['total_items'] ?? '0', minor),
      discountTotal: _parseMinor(totals['total_discount'] ?? '0', minor),
      shippingTotal: _parseMinor(totals['total_shipping'] ?? '0', minor),
      total: _parseMinor(totals['total_price'] ?? '0', minor),
      paymentMethods: paymentMethods,
    );
  }
}
