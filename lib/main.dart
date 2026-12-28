import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/order_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/main_shell.dart';
import 'services/woocommerce_api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NepHubFashionApp());
}

class NepHubFashionApp extends StatelessWidget {
  final WooCommerceApi? apiOverride;

  const NepHubFashionApp({super.key, this.apiOverride});

  @override
  Widget build(BuildContext context) {
    final api = apiOverride ?? WooCommerceApi();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CatalogProvider(api: api)),
        ChangeNotifierProvider(create: (_) => CartProvider(api: api)),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: localeProvider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
            ],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
