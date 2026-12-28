import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../models/product.dart';
import '../providers/catalog_provider.dart';
import '../providers/locale_provider.dart';
import '../services/external_actions.dart';
import '../widgets/empty_state.dart';
import '../widgets/network_image_view.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenShop;
  final ValueChanged<int?> onSelectCategory;

  const HomeScreen({
    super.key,
    required this.onOpenShop,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/nf_app_icon.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      height: 1.0,
                    ),
                    children: [
                      TextSpan(
                        text: 'NEP',
                        style: TextStyle(color: AppColors.charcoal),
                      ),
                      TextSpan(
                        text: 'HUB',
                        style: TextStyle(color: AppColors.crimson),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'FASHION',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.2,
                    color: AppColors.textSecondary,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.read<LocaleProvider>().toggleLanguage(),
            icon: const Icon(Icons.language, size: 18, color: AppColors.charcoal),
            label: Text(
              s.switchLangLabel,
              style: const TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            tooltip: s.searchHint,
            icon: const Icon(Icons.search),
            onPressed: onOpenShop,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.goldDark,
        onRefresh: () => catalog.loadCatalog(force: true),
        child: _buildBody(context, catalog, s),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CatalogProvider catalog, dynamic s) {
    if (catalog.isLoading && !catalog.hasLoadedOnce) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.goldDark),
      );
    }

    if (catalog.errorMessage != null && !catalog.hasLoadedOnce) {
      return EmptyStateView(
        icon: Icons.wifi_off_rounded,
        title: 'Unable to load store',
        subtitle: catalog.errorMessage!,
        actionLabel: s.retry as String,
        onAction: () => catalog.loadCatalog(force: true),
      );
    }

    final categories = catalog.categories;
    final latestForSlider = catalog.allProducts.take(6).toList();
    final featured = catalog.allProducts.take(6).toList();
    final sales = catalog.saleProducts.take(6).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _HeroSlider(
          s: s,
          products: latestForSlider,
          onShopNow: onOpenShop,
          onOpenProduct: (p) => _openProduct(context, p),
        ),
        const SizedBox(height: 18),
        _TrustStrip(s: s),
        if (categories.isNotEmpty) ...[
          _SectionHeader(
            title: s.shopByCategory as String,
            actionLabel: s.viewAll as String,
            onAction: () => onSelectCategory(null),
          ),
          SizedBox(
            height: 148,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, idx) {
                final cat = categories[idx];
                return _CategoryCard(
                  category: cat,
                  onTap: () => onSelectCategory(cat.id),
                );
              },
            ),
          ),
        ],
        if (sales.isNotEmpty) ...[
          _SectionHeader(
            title: s.onSaleNow as String,
            actionLabel: s.viewAll as String,
            onAction: () {
              final c = context.read<CatalogProvider>();
              c.resetFilters();
              c.toggleSaleOnly();
              onOpenShop();
            },
          ),
          SizedBox(
            height: 280,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: sales.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, idx) => SizedBox(
                width: 174,
                child: ProductCard(
                  product: sales[idx],
                  onTap: () => _openProduct(context, sales[idx]),
                ),
              ),
            ),
          ),
        ],
        if (featured.isNotEmpty) ...[
          _SectionHeader(
            title: s.featuredProducts as String,
            actionLabel: s.viewAll as String,
            onAction: onOpenShop,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900
                    ? 4
                    : constraints.maxWidth >= 600
                        ? 3
                        : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: featured.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemBuilder: (context, idx) => ProductCard(
                    product: featured[idx],
                    onTap: () => _openProduct(context, featured[idx]),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  void _openProduct(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }
}

class _HeroSlider extends StatefulWidget {
  final dynamic s;
  final List<Product> products;
  final VoidCallback onShopNow;
  final ValueChanged<Product> onOpenProduct;

  const _HeroSlider({
    required this.s,
    required this.products,
    required this.onShopNow,
    required this.onOpenProduct,
  });

  @override
  State<_HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<_HeroSlider> {
  final PageController _pageCtrl = PageController();
  Timer? _timer;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void didUpdateWidget(covariant _HeroSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.products.length != widget.products.length) {
      _activeIndex = 0;
      _startAutoSlide();
    }
  }

  void _startAutoSlide() {
    _timer?.cancel();
    if (widget.products.length <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageCtrl.hasClients || widget.products.length <= 1) {
        return;
      }
      final next = (_activeIndex + 1) % widget.products.length;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) {
      return _buildFallbackBanner();
    }

    return Column(
      children: [
        SizedBox(
          height: 268,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: widget.products.length,
            onPageChanged: (i) => setState(() => _activeIndex = i),
            itemBuilder: (context, idx) {
              final product = widget.products[idx];
              return _buildProductSlide(product);
            },
          ),
        ),
        if (widget.products.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.products.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: _activeIndex == i ? 22 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: _activeIndex == i
                      ? AppColors.charcoal
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductSlide(Product product) {
    final discount = product.discountPercent;
    return GestureDetector(
      onTap: () => widget.onOpenProduct(product),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: AppColors.charcoal,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              imageUrl: product.primaryImageUrl.isNotEmpty
                  ? product.primaryImageUrl
                  : AppConfig.heroPrimaryImage,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    Colors.black.withValues(alpha: 0.86),
                    Colors.black.withValues(alpha: 0.48),
                    Colors.black.withValues(alpha: 0.14),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.s.newArrival as String,
                          style: const TextStyle(
                            color: AppColors.charcoal,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      if (discount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.crimson,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '-$discount%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        product.formattedPrice(),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (product.onSale &&
                          product.regularPrice > product.price) ...[
                        const SizedBox(width: 8),
                        Text(
                          product.formattedPrice(product.regularPrice),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12.5,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    width: 140,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.charcoal,
                        minimumSize: const Size(140, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () => widget.onOpenProduct(product),
                      child: Text(
                        widget.s.shopNow as String,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      height: 250,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.charcoal,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AppNetworkImage(
            imageUrl: AppConfig.heroPrimaryImage,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  Colors.black.withValues(alpha: 0.84),
                  Colors.black.withValues(alpha: 0.45),
                  Colors.black.withValues(alpha: 0.15),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.s.qatarBadge as String,
                    style: const TextStyle(
                      color: AppColors.charcoal,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.s.heroTitle as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.s.heroSubtitle as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  width: 144,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.charcoal,
                      minimumSize: const Size(140, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: widget.onShopNow,
                    child: Text(
                      widget.s.shopNow as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustStrip extends StatelessWidget {
  final dynamic s;
  const _TrustStrip({required this.s});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _TrustTile(
              icon: Icons.local_shipping_outlined,
              title: s.codTitle as String,
              subtitle: s.codSub as String,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TrustTile(
              icon: Icons.verified_outlined,
              title: s.genuineTitle as String,
              subtitle: s.genuineSub as String,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () => ExternalActions.openWhatsApp(),
              borderRadius: BorderRadius.circular(12),
              child: _TrustTile(
                icon: Icons.chat_bubble_outline,
                title: s.supportTitle as String,
                subtitle: s.supportSub as String,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _TrustTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.goldDark),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 10, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: AppColors.goldDark,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final ProductCategory category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 156,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.charcoal,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              imageUrl: category.imageUrl ?? AppConfig.heroSecondaryImage,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${category.count} items',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
