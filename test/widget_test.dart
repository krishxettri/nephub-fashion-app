import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nephub_fashion/main.dart';
import 'package:nephub_fashion/models/cart_models.dart';
import 'package:nephub_fashion/models/product.dart';
import 'package:nephub_fashion/providers/auth_provider.dart';
import 'package:nephub_fashion/providers/order_provider.dart';
import 'package:nephub_fashion/services/html_utils.dart';
import 'package:nephub_fashion/services/woocommerce_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWooApi extends WooCommerceApi {
  @override
  Future<List<ProductCategory>> fetchCategories({int perPage = 30}) async {
    return const [
      ProductCategory(
        id: 23,
        name: "Girl's Collection",
        slug: 'girls-collection',
        count: 4,
      ),
      ProductCategory(
        id: 31,
        name: "Men's Collection",
        slug: 'mens-collection',
        count: 2,
      ),
    ];
  }

  @override
  Future<List<Product>> fetchProducts({
    int page = 1,
    int perPage = 24,
    int? categoryId,
    String? search,
    bool onSale = false,
    String orderBy = 'date',
    String order = 'desc',
  }) async {
    return [
      Product.fromJson({
        'id': 35885,
        'name': 'Cherry Embroidered Net/Organza Suit',
        'slug': 'cherry-embroidered-net-organza-suit',
        'type': 'variable',
        'permalink': 'https://nephubfashion.qa/product/cherry/',
        'sku': 'NH-001',
        'description': '<p>Luxury 3-Piece &amp; Dupatta</p>',
        'short_description': '',
        'on_sale': true,
        'prices': {
          'price': '18000',
          'regular_price': '20000',
          'sale_price': '18000',
          'currency_code': 'QAR',
          'currency_minor_unit': 2,
        },
        'is_in_stock': true,
        'images': const [],
        'categories': [
          {'id': 23, 'name': 'Girl&#8217;s Collection', 'slug': 'girls-collection', 'count': 4}
        ],
        'attributes': [
          {
            'id': 2,
            'name': 'Size',
            'taxonomy': 'pa_size',
            'has_variations': true,
            'terms': [
              {'id': 39, 'name': 'L', 'slug': 'l'},
              {'id': 42, 'name': 'M', 'slug': 'm'},
            ],
          }
        ],
        'variations': [
          {
            'id': 35886,
            'attributes': [
              {'name': 'Size', 'value': 'l'}
            ],
          },
          {
            'id': 35887,
            'attributes': [
              {'name': 'Size', 'value': 'm'}
            ],
          },
        ],
        'average_rating': '4.8',
        'review_count': 3,
      }),
    ];
  }
}

void main() {
  test('HtmlUtils decodes WooCommerce HTML entities and tags', () {
    expect(HtmlUtils.decodeEntities('Girl&#8217;s &amp; Men&#8217;s'), "Girl’s & Men’s");
    expect(HtmlUtils.stripTags('<p>Hello<br/>World &amp; Qatar</p>'), 'Hello\nWorld & Qatar');
  });

  test('Product parses QAR minor units, discount, and variation ID', () {
    final p = Product.fromJson({
      'id': 1,
      'name': 'Test Kurta',
      'slug': 'test-kurta',
      'type': 'variable',
      'on_sale': true,
      'prices': {
        'price': '25000',
        'regular_price': '30000',
        'sale_price': '25000',
        'currency_code': 'QAR',
        'currency_minor_unit': 2,
      },
      'attributes': [
        {
          'id': 2,
          'name': 'Size',
          'taxonomy': 'pa_size',
          'has_variations': true,
          'terms': [
            {'id': 1, 'name': 'M', 'slug': 'm'},
            {'id': 2, 'name': 'L', 'slug': 'l'},
          ],
        }
      ],
      'variations': [
        {
          'id': 101,
          'attributes': [
            {'name': 'Size', 'value': 'm'}
          ],
        },
        {
          'id': 102,
          'attributes': [
            {'name': 'Size', 'value': 'l'}
          ],
        },
      ],
    });

    expect(p.price, 250.0);
    expect(p.regularPrice, 300.0);
    expect(p.discountPercent, 17);
    expect(p.formattedPrice(), 'QAR 250.00');
    expect(p.resolveVariation({'Size': 'l'})?.id, 102);
  });

  testWidgets('App loads home screen and toggles Arabic RTL', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NepHubFashionApp(apiOverride: _FakeWooApi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('NEW ARRIVAL'), findsOneWidget);
    expect(find.text("Girl's Collection"), findsOneWidget);

    // Toggle to Arabic first (button is in AppBar)
    await tester.tap(find.text('العربية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('وصل حديثاً'), findsOneWidget);

    // Scroll down to verify Special Offers product card renders
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Cherry Embroidered Net/Organza Suit'), findsWidgets);
    expect(find.text('واتساب'), findsOneWidget);
  });

  test('AuthProvider persists WooCommerce login and logout state', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthProvider();
    expect(auth.isLoggedIn, isFalse);

    await auth.setLoggedIn(displayName: 'krrishbastola');
    expect(auth.isLoggedIn, isTrue);
    expect(auth.displayName, 'krrishbastola');

    await auth.setLoggedOut();
    expect(auth.isLoggedIn, isFalse);
    expect(auth.displayName, isEmpty);
  });

  test('AuthProvider logs in via UsefulTeam JWT response and handles 401 errors', () async {
    SharedPreferences.setMockInitialValues({});
    final okClient = MockClient((req) async {
      return http.Response(
        jsonEncode({
          'success': true,
          'statusCode': 200,
          'code': 'jwt_auth_valid_credential',
          'data': {
            'token': 'header.payload.signature',
            'email': 'krrish@example.com',
            'displayName': 'krrishbastola',
            'firstName': 'Krish',
            'lastName': 'Bastola',
          },
        }),
        200,
      );
    });

    final auth = AuthProvider(client: okClient, autoLoad: false);
    final ok = await auth.loginWithJwt(
      username: 'krrishbastola',
      password: 'secret',
    );
    expect(ok, isTrue);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.displayName, 'krrishbastola');
    expect(auth.email, 'krrish@example.com');
    expect(auth.firstName, 'Krish');
    expect(auth.hasJwtToken, isTrue);

    final failClient = MockClient((req) async {
      return http.Response(
        jsonEncode({
          'success': false,
          'statusCode': 401,
          'code': 'invalid_username',
          'message': '<strong>Error:</strong> Unknown username.',
        }),
        401,
      );
    });
    final failAuth = AuthProvider(client: failClient, autoLoad: false);
    final failed = await failAuth.loginWithJwt(
      username: 'wrong',
      password: 'wrong',
    );
    expect(failed, isFalse);
    expect(failAuth.errorMessage, 'Error: Unknown username.');
  });

  test('AuthProvider handles native password reset and WooCommerce registration', () async {
    SharedPreferences.setMockInitialValues({});
    final resetOk = MockClient((req) async {
      return http.Response('<html><body>Check your email for the confirmation link.</body></html>', 200);
    });
    final auth = AuthProvider(client: resetOk, autoLoad: false);
    expect(await auth.sendPasswordReset('krrish@example.com'), isTrue);

    final resetErr = MockClient((req) async {
      return http.Response(
        '<div id="login_error"><strong>Error:</strong> There is no account with that username or email address.</div>',
        200,
      );
    });
    final errAuth = AuthProvider(client: resetErr, autoLoad: false);
    expect(await errAuth.sendPasswordReset('nobody@example.com'), isFalse);
    expect(errAuth.errorMessage, contains('no account'));

    final regClient = MockClient((req) async {
      if (req.method == 'GET' && req.url.path.contains('my-account')) {
        return http.Response(
          '<input type="hidden" name="woocommerce-register-nonce" value="abc123" />',
          200,
          headers: {'set-cookie': 'woocommerce_test=1; path=/'},
        );
      }
      if (req.method == 'POST' && req.url.query.contains('action=register')) {
        return http.Response('<html><body>Account created!</body></html>', 200);
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'token': 'reg.jwt.token',
            'email': 'new@example.com',
            'displayName': 'newuser',
          },
        }),
        200,
      );
    });
    final regAuth = AuthProvider(client: regClient, autoLoad: false);
    expect(
      await regAuth.registerCustomer(
        username: 'newuser',
        email: 'new@example.com',
        password: 'password123',
      ),
      isTrue,
    );
    expect(regAuth.isLoggedIn, isTrue);
    expect(regAuth.displayName, 'newuser');
    expect(regAuth.hasJwtToken, isTrue);
  });

  test('OrderProvider refreshes live WooCommerce status using orderKey', () async {
    SharedPreferences.setMockInitialValues({});
    final orderProvider = OrderProvider();
    final order = LocalOrder(
      orderId: '35892',
      orderKey: 'wc_order_test123',
      status: 'processing',
      paymentMethod: 'cod',
      total: 350.0,
      shippingTotal: 0,
      discountTotal: 0,
      currencyCode: 'QAR',
      createdAt: DateTime(2026, 12, 28),
      items: const [],
      address: const CheckoutAddress(
        firstName: 'Krish',
        email: 'krrish@example.com',
        city: 'Doha',
      ),
    );
    expect(order.trackingStep, 1);
    expect(order.statusLabel, 'PROCESSING');

    await orderProvider.recordOrder(order);

    final mockApi = WooCommerceApi(
      client: MockClient((req) async {
        expect(req.url.path, contains('/order/35892'));
        expect(req.url.queryParameters['key'], 'wc_order_test123');
        expect(req.url.queryParameters['billing_email'], 'krrish@example.com');
        return http.Response(jsonEncode({'id': 35892, 'status': 'completed'}), 200);
      }),
    );

    final updated = await orderProvider.refreshOrderStatuses(mockApi);
    expect(updated, 1);
    expect(orderProvider.orders.first.status, 'completed');
    expect(orderProvider.orders.first.trackingStep, 3);
    expect(orderProvider.orders.first.statusLabel, 'COMPLETED');
  });
}
