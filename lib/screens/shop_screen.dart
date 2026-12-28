import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/catalog_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final catalog = context.watch<CatalogProvider>();
    final products = catalog.filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.navShop),
        actions: [
          IconButton(
            tooltip: s.sortBy,
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => _showSortSheet(context, catalog),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: catalog.setSearchQuery,
              decoration: InputDecoration(
                hintText: s.searchHint,
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                suffixIcon: catalog.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          catalog.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(s.all),
                    selected: catalog.selectedCategoryId == null && !catalog.saleOnly,
                    onSelected: (_) => catalog.resetFilters(),
                    labelStyle: TextStyle(
                      color: (catalog.selectedCategoryId == null && !catalog.saleOnly)
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(
                    label: Text(s.saleOnly),
                    selected: catalog.saleOnly,
                    onSelected: (_) => catalog.toggleSaleOnly(),
                    checkmarkColor: Colors.white,
                    selectedColor: AppColors.crimson,
                    labelStyle: TextStyle(
                      color: catalog.saleOnly ? Colors.white : AppColors.crimson,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                ...catalog.categories.map((cat) {
                  final selected = catalog.selectedCategoryId == cat.id;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(cat.name),
                      selected: selected,
                      onSelected: (_) =>
                          catalog.selectCategory(selected ? null : cat.id),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.goldDark,
              onRefresh: () => catalog.loadCatalog(force: true),
              child: catalog.isLoading && !catalog.hasLoadedOnce
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.goldDark),
                    )
                  : products.isEmpty
                      ? EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: s.noProducts,
                          subtitle: s.noProductsSub,
                          actionLabel: s.all,
                          onAction: () {
                            _searchCtrl.clear();
                            catalog.resetFilters();
                          },
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 900
                                ? 4
                                : constraints.maxWidth >= 600
                                    ? 3
                                    : 2;
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: products.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.66,
                              ),
                              itemBuilder: (context, idx) {
                                final p = products[idx];
                                return ProductCard(
                                  product: p,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProductDetailScreen(product: p),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSortSheet(BuildContext context, CatalogProvider catalog) {
    final s = context.read<LocaleProvider>().strings;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        Widget tile(ProductSortOption opt, String label) {
          final active = catalog.sortOption == opt;
          return ListTile(
            title: Text(
              label,
              style: TextStyle(
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: active ? AppColors.goldDark : AppColors.textPrimary,
              ),
            ),
            trailing: active
                ? const Icon(Icons.check_circle, color: AppColors.goldDark)
                : null,
            onTap: () {
              catalog.setSortOption(opt);
              Navigator.of(ctx).pop();
            },
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.sortBy,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                tile(ProductSortOption.newest, s.sortNewest),
                tile(ProductSortOption.priceLow, s.sortPriceLow),
                tile(ProductSortOption.priceHigh, s.sortPriceHigh),
                tile(ProductSortOption.popular, s.sortPopular),
              ],
            ),
          ),
        );
      },
    );
  }
}
