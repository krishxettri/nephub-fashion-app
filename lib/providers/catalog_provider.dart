import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/woocommerce_api.dart';

enum ProductSortOption { newest, priceLow, priceHigh, popular }

class CatalogProvider extends ChangeNotifier {
  final WooCommerceApi api;

  CatalogProvider({required this.api});

  bool _isLoading = false;
  bool _hasLoadedOnce = false;
  String? _errorMessage;

  List<ProductCategory> _categories = const [];
  List<Product> _allProducts = const [];

  int? _selectedCategoryId;
  String _searchQuery = '';
  bool _saleOnly = false;
  ProductSortOption _sortOption = ProductSortOption.newest;

  bool get isLoading => _isLoading;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String? get errorMessage => _errorMessage;
  List<ProductCategory> get categories => _categories;
  List<Product> get allProducts => _allProducts;
  int? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get saleOnly => _saleOnly;
  ProductSortOption get sortOption => _sortOption;

  List<Product> get saleProducts =>
      _allProducts.where((p) => p.onSale).toList();

  List<Product> get filteredProducts {
    Iterable<Product> list = _allProducts;
    if (_selectedCategoryId != null) {
      list = list.where(
        (p) => p.categories.any((c) => c.id == _selectedCategoryId),
      );
    }
    if (_saleOnly) {
      list = list.where((p) => p.onSale);
    }
    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((p) {
        final inName = p.name.toLowerCase().contains(q);
        final inDesc = p.description.toLowerCase().contains(q);
        final inCat = p.categories.any((c) => c.name.toLowerCase().contains(q));
        return inName || inDesc || inCat;
      });
    }

    final result = list.toList();
    switch (_sortOption) {
      case ProductSortOption.priceLow:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHigh:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.popular:
        result.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
      case ProductSortOption.newest:
        result.sort((a, b) => b.id.compareTo(a.id));
        break;
    }
    return result;
  }

  Future<void> loadCatalog({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoadedOnce && !force) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        api.fetchCategories(),
        api.fetchProducts(perPage: 50),
      ]);
      _categories = results[0] as List<ProductCategory>;
      _allProducts = results[1] as List<Product>;
      _hasLoadedOnce = true;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleSaleOnly() {
    _saleOnly = !_saleOnly;
    notifyListeners();
  }

  void setSortOption(ProductSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _selectedCategoryId = null;
    _searchQuery = '';
    _saleOnly = false;
    _sortOption = ProductSortOption.newest;
    notifyListeners();
  }
}
