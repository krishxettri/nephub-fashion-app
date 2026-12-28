import '../config/app_config.dart';

class CartItem {
  final String key;
  final int productId;
  final int? variationId;
  final String name;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final String currencyCode;
  final Map<String, String> selectedOptions;

  const CartItem({
    required this.key,
    required this.productId,
    this.variationId,
    required this.name,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    this.currencyCode = AppConfig.currencyCode,
    this.selectedOptions = const {},
  });

  double get lineTotal => unitPrice * quantity;

  String get optionsLabel => selectedOptions.entries
      .map((e) => '${e.key}: ${e.value}')
      .join(' • ');

  CartItem copyWith({
    String? key,
    int? quantity,
  }) {
    return CartItem(
      key: key ?? this.key,
      productId: productId,
      variationId: variationId,
      name: name,
      imageUrl: imageUrl,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      currencyCode: currencyCode,
      selectedOptions: selectedOptions,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'productId': productId,
        'variationId': variationId,
        'name': name,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'currencyCode': currencyCode,
        'selectedOptions': selectedOptions,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final rawOpts = json['selectedOptions'];
    final opts = <String, String>{};
    if (rawOpts is Map) {
      rawOpts.forEach((k, v) {
        opts['$k'] = '$v';
      });
    }
    return CartItem(
      key: (json['key'] as String?) ?? '${json['productId']}',
      productId: (json['productId'] as num?)?.toInt() ?? 0,
      variationId: (json['variationId'] as num?)?.toInt(),
      name: (json['name'] as String?) ?? '',
      imageUrl: (json['imageUrl'] as String?) ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      currencyCode: (json['currencyCode'] as String?) ?? AppConfig.currencyCode,
      selectedOptions: opts,
    );
  }
}

class ShippingRateOption {
  final String rateId;
  final String name;
  final double price;
  final bool selected;

  const ShippingRateOption({
    required this.rateId,
    required this.name,
    required this.price,
    required this.selected,
  });
}

class CheckoutAddress {
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String city;
  final String address1;
  final String note;

  const CheckoutAddress({
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.email = '',
    this.city = 'Doha',
    this.address1 = '',
    this.note = '',
  });

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toStoreApiPayload() => {
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'address_1': address1.trim(),
        'address_2': '',
        'city': city.trim(),
        'state': '',
        'postcode': '00000',
        'country': AppConfig.countryCode,
        'phone': phone.trim(),
      };

  Map<String, dynamic> toBillingPayload() => {
        ...toStoreApiPayload(),
        'email': email.trim(),
      };

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
        'city': city,
        'address1': address1,
        'note': note,
      };

  factory CheckoutAddress.fromJson(Map<String, dynamic> json) {
    return CheckoutAddress(
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      city: (json['city'] as String?) ?? 'Doha',
      address1: (json['address1'] as String?) ?? '',
      note: (json['note'] as String?) ?? '',
    );
  }
}

class LocalOrder {
  final String orderId;
  final String? orderKey;
  final String status;
  final String paymentMethod;
  final double total;
  final double shippingTotal;
  final double discountTotal;
  final String currencyCode;
  final DateTime createdAt;
  final List<CartItem> items;
  final CheckoutAddress address;
  final String? redirectUrl;

  const LocalOrder({
    required this.orderId,
    this.orderKey,
    required this.status,
    required this.paymentMethod,
    required this.total,
    required this.shippingTotal,
    required this.discountTotal,
    required this.currencyCode,
    required this.createdAt,
    required this.items,
    required this.address,
    this.redirectUrl,
  });

  /// Returns 0=Placed, 1=Processing, 2=Shipped/Out for Delivery, 3=Completed, -1=Cancelled/Failed/Refunded.
  int get trackingStep {
    final s = status.trim().toLowerCase();
    if (s == 'completed' || s == 'delivered') return 3;
    if (s.contains('ship') || s.contains('deliver') || s.contains('transit') || s == 'dispatched') {
      return 2;
    }
    if (s == 'processing' || s == 'on-hold') return 1;
    if (s == 'cancelled' || s == 'refunded' || s == 'failed') return -1;
    return 0;
  }

  String get statusLabel {
    final s = status.trim().toLowerCase();
    switch (s) {
      case 'completed':
        return 'COMPLETED';
      case 'processing':
        return 'PROCESSING';
      case 'on-hold':
        return 'ON HOLD';
      case 'pending':
        return 'PENDING';
      case 'cancelled':
        return 'CANCELLED';
      case 'refunded':
        return 'REFUNDED';
      case 'failed':
        return 'FAILED';
      default:
        return status.replaceAll('-', ' ').toUpperCase();
    }
  }

  LocalOrder copyWith({
    String? status,
    String? orderKey,
  }) {
    return LocalOrder(
      orderId: orderId,
      orderKey: orderKey ?? this.orderKey,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      total: total,
      shippingTotal: shippingTotal,
      discountTotal: discountTotal,
      currencyCode: currencyCode,
      createdAt: createdAt,
      items: items,
      address: address,
      redirectUrl: redirectUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'orderKey': orderKey,
        'status': status,
        'paymentMethod': paymentMethod,
        'total': total,
        'shippingTotal': shippingTotal,
        'discountTotal': discountTotal,
        'currencyCode': currencyCode,
        'createdAt': createdAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'address': address.toJson(),
        'redirectUrl': redirectUrl,
      };

  factory LocalOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? const [];
    return LocalOrder(
      orderId: (json['orderId'] as String?) ?? '',
      orderKey: json['orderKey'] as String?,
      status: (json['status'] as String?) ?? 'processing',
      paymentMethod: (json['paymentMethod'] as String?) ?? 'cod',
      total: (json['total'] as num?)?.toDouble() ?? 0,
      shippingTotal: (json['shippingTotal'] as num?)?.toDouble() ?? 0,
      discountTotal: (json['discountTotal'] as num?)?.toDouble() ?? 0,
      currencyCode: (json['currencyCode'] as String?) ?? AppConfig.currencyCode,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .toList(),
      address: json['address'] is Map<String, dynamic>
          ? CheckoutAddress.fromJson(json['address'] as Map<String, dynamic>)
          : const CheckoutAddress(),
      redirectUrl: json['redirectUrl'] as String?,
    );
  }
}

class RemoteCartSnapshot {
  final List<CartItem> items;
  final List<String> coupons;
  final List<ShippingRateOption> shippingRates;
  final double subtotal;
  final double discountTotal;
  final double shippingTotal;
  final double total;
  final List<String> paymentMethods;

  const RemoteCartSnapshot({
    required this.items,
    required this.coupons,
    required this.shippingRates,
    required this.subtotal,
    required this.discountTotal,
    required this.shippingTotal,
    required this.total,
    required this.paymentMethods,
  });
}

class CheckoutResult {
  final int orderId;
  final String? orderKey;
  final String status;
  final String paymentMethod;
  final String? redirectUrl;

  const CheckoutResult({
    required this.orderId,
    this.orderKey,
    required this.status,
    required this.paymentMethod,
    this.redirectUrl,
  });
}
