class AppConfig {
  static const String appName = 'NepHub Fashion';
  static const String baseUrl = 'https://nephubfashion.qa';
  static const String storeApiBase = '$baseUrl/wp-json/wc/store/v1';
  static const String wpApiBase = '$baseUrl/wp-json/wp/v2';
  static const String jwtTokenUrl = '$baseUrl/wp-json/jwt-auth/v1/token';
  static const String jwtValidateUrl =
      '$baseUrl/wp-json/jwt-auth/v1/token/validate';

  // Store legal & contact metadata from nephubfashion.qa
  static const String crNumber = '252448';
  static const String countryCode = 'QA';
  static const String countryName = 'Qatar';
  static const String currencyCode = 'QAR';
  static const String currencyDisplay = 'QAR';
  static const String supportEmail = 'support@nephubfashion.qa';
  static const String supportPhone = '+974 50502165';
  static const String supportPhoneDigits = '97450502165';
  static const String locationLabel = 'Doha, Qatar';

  // Exact live WooCommerce pages
  static const String shopUrl = '$baseUrl/shop/';
  static const String cartUrl = '$baseUrl/cart/';
  static const String checkoutUrl = '$baseUrl/checkout/';
  static const String myAccountUrl = '$baseUrl/my-account/';
  static const String myAccountOrdersUrl = '$baseUrl/my-account/orders/';
  static const String lostPasswordUrl = '$baseUrl/my-account/lost-password/';
  static const String privacyPolicyUrl = '$baseUrl/privacy-policy/';
  static const String termsUrl = '$baseUrl/terms-and-conditions/';
  static const String returnPolicyUrl = '$baseUrl/exchange-return-refund-policy/';
  static const String deliveryPolicyUrl = '$baseUrl/delivery-payment-policy/';
  static const String aboutUsUrl = '$baseUrl/about-us/';

  // WordPress page slugs for native in-app policy reader
  static const String privacyPolicySlug = 'privacy-policy';
  static const String termsSlug = 'terms-and-conditions';
  static const String returnPolicySlug = 'exchange-return-refund-policy';
  static const String deliveryPolicySlug = 'delivery-payment-policy';
  static const String aboutUsSlug = 'about-us';

  // Default fallback hero banner images from nephubfashion.qa
  static const String heroPrimaryImage =
      '$baseUrl/wp-content/uploads/2026/10/1790835896476.jpg';
  static const String heroSecondaryImage =
      '$baseUrl/wp-content/uploads/2026/10/1790845814298.jpg';

  static const double standardDeliveryFeeQar = 10.0;
  static const double freeDeliveryThresholdQar = 200.0;

  static const List<String> qatarCities = <String>[
    'Doha',
    'Lusail',
    'Al Rayyan',
    'Al Wakrah',
    'Al Khor',
    'Umm Salal',
    'Al Daayen',
    'Al Shahaniya',
    'Mesaieed',
    'Dukhan',
    'Madinat ash Shamal',
  ];
}
