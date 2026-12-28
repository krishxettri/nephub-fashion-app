import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nephub_fashion/main.dart';
import 'package:nephub_fashion/models/product.dart';
import 'package:nephub_fashion/providers/auth_provider.dart';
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

    expect(find.text('QATAR • FAST DELIVERY'), findsOneWidget);
    expect(find.text("Girl's Collection"), findsOneWidget);

    // Toggle to Arabic first (button is in AppBar)
    await tester.tap(find.text('العربية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('قطر • توصيل سريع'), findsOneWidget);

    // Scroll down to verify Special Offers product card renders
    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Cherry Embroidered Net/Organza Suit'), findsWidgets);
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
}
