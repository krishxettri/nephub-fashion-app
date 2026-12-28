import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/cart_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/locale_provider.dart';
import '../services/external_actions.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'shop_screen.dart';
import 'wishlist_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogProvider>().loadCatalog();
    });
  }

  void _openShop({int? categoryId}) {
    if (categoryId != null) {
      context.read<CatalogProvider>().selectCategory(categoryId);
    }
    setState(() => _index = 1);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final cartQty = context.watch<CartProvider>().totalQuantity;

    final screens = [
      HomeScreen(
        onOpenShop: () => setState(() => _index = 1),
        onSelectCategory: (catId) {
          context.read<CatalogProvider>().selectCategory(catId);
          _openShop(categoryId: catId);
        },
      ),
      const ShopScreen(),
      CartScreen(onBrowseShop: () => setState(() => _index = 1)),
      WishlistScreen(onBrowseShop: () => setState(() => _index = 1)),
      const AccountScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 10.5,
        unselectedFontSize: 10.5,
        onTap: (i) {
          // Index 5 is the direct WhatsApp chat button (+97450502165)
          if (i == 5) {
            ExternalActions.openWhatsApp();
            return;
          }
          setState(() => _index = i);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: s.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.grid_view_outlined),
            activeIcon: const Icon(Icons.grid_view),
            label: s.navShop,
          ),
          BottomNavigationBarItem(
            icon: _CartBadgeIcon(count: cartQty, active: false),
            activeIcon: _CartBadgeIcon(count: cartQty, active: true),
            label: s.navCart,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            activeIcon: const Icon(Icons.favorite),
            label: s.navWishlist,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: s.navAccount,
          ),
          BottomNavigationBarItem(
            icon: const _WhatsAppNavIcon(),
            activeIcon: const _WhatsAppNavIcon(),
            label: s.navWhatsApp,
          ),
        ],
      ),
    );
  }
}

class _WhatsAppNavIcon extends StatelessWidget {
  const _WhatsAppNavIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF25D366),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.phone,
        color: Colors.white,
        size: 14,
      ),
    );
  }
}

class _CartBadgeIcon extends StatelessWidget {
  final int count;
  final bool active;

  const _CartBadgeIcon({required this.count, required this.active});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(active ? Icons.shopping_bag : Icons.shopping_bag_outlined),
        if (count > 0)
          PositionedDirectional(
            top: -5,
            end: -8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.crimson,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(minWidth: 16),
              child: Text(
                count > 99 ? '99+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
