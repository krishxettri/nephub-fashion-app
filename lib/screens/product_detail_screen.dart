import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/wishlist_provider.dart';
import '../services/external_actions.dart';
import '../widgets/network_image_view.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageCtrl = PageController();
  int _activeImg = 0;
  int _quantity = 1;

  // Attribute name -> selected term
  final Map<String, ProductAttributeTerm> _selectedTerms = {};

  @override
  void initState() {
    super.initState();
    for (final attr in widget.product.variationAttributes) {
      if (attr.terms.isNotEmpty) {
        _selectedTerms[attr.name] = attr.terms.first;
      }
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final wishlist = context.watch<WishlistProvider>();
    final p = widget.product;
    final saved = wishlist.isSaved(p.id);
    final images = p.images.isNotEmpty
        ? p.images.map((e) => e.src).toList()
        : const [''];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          p.categories.isNotEmpty ? p.categories.first.name : p.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              color: saved ? AppColors.crimson : AppColors.textPrimary,
            ),
            onPressed: () => wishlist.toggle(p),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          SizedBox(
            height: 410,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageCtrl,
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _activeImg = i),
                  itemBuilder: (_, idx) => AppNetworkImage(
                    imageUrl: images[idx],
                    fit: BoxFit.cover,
                  ),
                ),
                if (p.discountPercent > 0)
                  PositionedDirectional(
                    top: 14,
                    start: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.crimson,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-${p.discountPercent}% ${s.sale}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                if (images.length > 1)
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (i) => Container(
                          width: _activeImg == i ? 20 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: _activeImg == i
                                ? AppColors.gold
                                : Colors.white.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.isInStock
                            ? AppColors.successSoft
                            : AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        p.isInStock ? s.inStock : s.outOfStock,
                        style: TextStyle(
                          color: p.isInStock
                              ? AppColors.success
                              : AppColors.warning,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (p.sku.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${s.sku}: ${p.sku}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      p.formattedPrice(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.charcoal,
                      ),
                    ),
                    if (p.onSale && p.regularPrice > p.price) ...[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          p.formattedPrice(p.regularPrice),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (p.variationAttributes.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  ...p.variationAttributes.map((attr) {
                    final current = _selectedTerms[attr.name];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.selectOption} ${attr.name}: ${current?.name ?? ""}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: attr.terms.map((term) {
                              final selected = current?.slug == term.slug;
                              return ChoiceChip(
                                label: Text(term.name),
                                selected: selected,
                                onSelected: (_) => setState(
                                  () => _selectedTerms[attr.name] = term,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _quantity > 1
                                ? () => setState(() => _quantity--)
                                : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Text(
                            '$_quantity',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _quantity++),
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final opts = _selectedTerms.entries
                              .map((e) => '${e.key}: ${e.value.name}')
                              .join(', ');
                          ExternalActions.openWhatsApp(
                            message:
                                'Hi NepHub Fashion, I want to order:\n'
                                '${p.name}${opts.isNotEmpty ? " ($opts)" : ""}\n'
                                'Qty: $_quantity • Price: ${p.formattedPrice()}\n'
                                'Link: ${p.permalink}',
                          );
                        },
                        icon: const Icon(
                          Icons.chat_outlined,
                          size: 18,
                          color: AppColors.whatsapp,
                        ),
                        label: Text(
                          s.orderViaWhatsApp,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.whatsapp),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Divider(),
                if (p.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    s.description,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.55,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        color: AppColors.goldDark,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.deliveryInfo,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.deliveryInfoBody,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.total,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      p.formattedPrice(p.price * _quantity),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: !p.isInStock ? null : () => _addToCart(context),
                  icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                  label: Text(p.isInStock ? s.addToCart : s.outOfStock),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addToCart(BuildContext context) async {
    final s = context.read<LocaleProvider>().strings;
    final p = widget.product;

    if (p.isVariable && _selectedTerms.length < p.variationAttributes.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.selectAllOptions)),
      );
      return;
    }

    final slugMap = <String, String>{};
    final labelMap = <String, String>{};
    _selectedTerms.forEach((attrName, term) {
      slugMap[attrName] = term.slug;
      labelMap[attrName] = term.name;
    });

    final variation = p.isVariable ? p.resolveVariation(slugMap) : null;
    await context.read<CartProvider>().addProduct(
          product: p,
          variationId: variation?.id,
          selectedOptions: labelMap,
          quantity: _quantity,
        );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${s.addedToCart}: ${p.name}'),
        action: SnackBarAction(
          label: s.viewCart,
          textColor: AppColors.gold,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }
}
