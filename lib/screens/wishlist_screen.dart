import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  final VoidCallback? onBrowseShop;

  const WishlistScreen({super.key, this.onBrowseShop});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final wishlist = context.watch<WishlistProvider>();
    final items = wishlist.items;

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.navWishlist} (${items.length})'),
      ),
      body: items.isEmpty
          ? EmptyStateView(
              icon: Icons.favorite_border,
              title: s.wishlistEmpty,
              subtitle: s.wishlistEmptySub,
              actionLabel: s.shopNow,
              onAction: onBrowseShop,
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900
                    ? 4
                    : constraints.maxWidth >= 600
                        ? 3
                        : 2;
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemBuilder: (context, idx) {
                    final p = items[idx];
                    return ProductCard(
                      product: p,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(product: p),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
