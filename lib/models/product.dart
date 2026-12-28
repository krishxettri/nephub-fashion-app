import '../services/html_utils.dart';

class ProductImage {
  final int id;
  final String src;
  final String thumbnail;

  const ProductImage({
    required this.id,
    required this.src,
    required this.thumbnail,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    final src = (json['src'] as String?) ?? '';
    final thumb = (json['thumbnail'] as String?) ?? src;
    return ProductImage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      src: src,
      thumbnail: thumb.isNotEmpty ? thumb : src,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'src': src,
        'thumbnail': thumbnail,
      };
}

class ProductCategory {
  final int id;
  final String name;
  final String slug;
  final int count;
  final String? imageUrl;

  const ProductCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.count,
    this.imageUrl,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    final img = json['image'];
    if (img is Map<String, dynamic>) {
      imageUrl = (img['src'] as String?) ?? (img['thumbnail'] as String?);
    }
    return ProductCategory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: HtmlUtils.decodeEntities((json['name'] as String?) ?? ''),
      slug: (json['slug'] as String?) ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      imageUrl: (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'count': count,
        'imageUrl': imageUrl,
      };
}

class ProductAttributeTerm {
  final int id;
  final String name;
  final String slug;

  const ProductAttributeTerm({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ProductAttributeTerm.fromJson(Map<String, dynamic> json) {
    return ProductAttributeTerm(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: HtmlUtils.decodeEntities((json['name'] as String?) ?? ''),
      slug: (json['slug'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'slug': slug};
}

class ProductAttribute {
  final int id;
  final String name;
  final String taxonomy;
  final bool hasVariations;
  final List<ProductAttributeTerm> terms;

  const ProductAttribute({
    required this.id,
    required this.name,
    required this.taxonomy,
    required this.hasVariations,
    required this.terms,
  });

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    final rawTerms = (json['terms'] as List?) ?? const [];
    return ProductAttribute(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: HtmlUtils.decodeEntities((json['name'] as String?) ?? ''),
      taxonomy: (json['taxonomy'] as String?) ?? '',
      hasVariations: (json['has_variations'] as bool?) ?? false,
      terms: rawTerms
          .whereType<Map<String, dynamic>>()
          .map(ProductAttributeTerm.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'taxonomy': taxonomy,
        'has_variations': hasVariations,
        'terms': terms.map((e) => e.toJson()).toList(),
      };
}

class ProductVariation {
  final int id;
  final Map<String, String> attributes;

  const ProductVariation({
    required this.id,
    required this.attributes,
  });

  factory ProductVariation.fromJson(Map<String, dynamic> json) {
    final rawAttrs = (json['attributes'] as List?) ?? const [];
    final map = <String, String>{};
    for (final a in rawAttrs.whereType<Map<String, dynamic>>()) {
      final name = ((a['name'] as String?) ?? '').trim().toLowerCase();
      final val = ((a['value'] as String?) ?? '').trim().toLowerCase();
      if (name.isNotEmpty && val.isNotEmpty) {
        map[name] = val;
      }
    }
    return ProductVariation(
      id: (json['id'] as num?)?.toInt() ?? 0,
      attributes: map,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'attributes': attributes.entries
            .map((e) => {'name': e.key, 'value': e.value})
            .toList(),
      };
}

class Product {
  final int id;
  final String name;
  final String slug;
  final String type;
  final String permalink;
  final String sku;
  final String description;
  final String shortDescription;
  final bool onSale;
  final double price;
  final double regularPrice;
  final double salePrice;
  final String currencyCode;
  final bool isInStock;
  final List<ProductImage> images;
  final List<ProductCategory> categories;
  final List<ProductAttribute> attributes;
  final List<ProductVariation> variations;
  final double averageRating;
  final int reviewCount;

  const Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    required this.permalink,
    required this.sku,
    required this.description,
    required this.shortDescription,
    required this.onSale,
    required this.price,
    required this.regularPrice,
    required this.salePrice,
    required this.currencyCode,
    required this.isInStock,
    required this.images,
    required this.categories,
    required this.attributes,
    required this.variations,
    required this.averageRating,
    required this.reviewCount,
  });

  String get primaryImageUrl =>
      images.isNotEmpty ? images.first.src : '';

  int get discountPercent {
    if (!onSale || regularPrice <= 0 || salePrice <= 0 || salePrice >= regularPrice) {
      return 0;
    }
    return (((regularPrice - salePrice) / regularPrice) * 100).round();
  }

  bool get isVariable =>
      type == 'variable' && variationAttributes.isNotEmpty;

  List<ProductAttribute> get variationAttributes =>
      attributes.where((a) => a.hasVariations && a.terms.isNotEmpty).toList();

  String formattedPrice([double? amount]) {
    final value = amount ?? price;
    return '$currencyCode ${value.toStringAsFixed(2)}';
  }

  /// Resolves exact WooCommerce variation ID for chosen attribute name -> term slug.
  ProductVariation? resolveVariation(Map<String, String> selectedSlugByAttrName) {
    if (variations.isEmpty) return null;
    for (final v in variations) {
      var matched = true;
      for (final entry in selectedSlugByAttrName.entries) {
        final key = entry.key.trim().toLowerCase();
        final wanted = entry.value.trim().toLowerCase();
        final actual = v.attributes[key];
        if (actual != null && actual.isNotEmpty && actual != wanted) {
          matched = false;
          break;
        }
      }
      if (matched) return v;
    }
    return variations.first;
  }

  static double _parseMinorPrice(dynamic value, int minorUnit) {
    final raw = double.tryParse('$value') ?? 0;
    if (minorUnit <= 0) return raw;
    var divisor = 1.0;
    for (var i = 0; i < minorUnit; i++) {
      divisor *= 10;
    }
    return raw / divisor;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final prices = (json['prices'] as Map<String, dynamic>?) ?? const {};
    final minorUnit = (prices['currency_minor_unit'] as num?)?.toInt() ?? 2;
    final rawImages = (json['images'] as List?) ?? const [];
    final rawCats = (json['categories'] as List?) ?? const [];
    final rawAttrs = (json['attributes'] as List?) ?? const [];
    final rawVars = (json['variations'] as List?) ?? const [];

    final price = _parseMinorPrice(prices['price'] ?? '0', minorUnit);
    final regularPrice =
        _parseMinorPrice(prices['regular_price'] ?? prices['price'] ?? '0', minorUnit);
    final salePrice =
        _parseMinorPrice(prices['sale_price'] ?? prices['price'] ?? '0', minorUnit);

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: HtmlUtils.decodeEntities((json['name'] as String?) ?? ''),
      slug: (json['slug'] as String?) ?? '',
      type: (json['type'] as String?) ?? 'simple',
      permalink: (json['permalink'] as String?) ?? '',
      sku: (json['sku'] as String?) ?? '',
      description: HtmlUtils.stripTags((json['description'] as String?) ?? ''),
      shortDescription:
          HtmlUtils.stripTags((json['short_description'] as String?) ?? ''),
      onSale: (json['on_sale'] as bool?) ?? false,
      price: price,
      regularPrice: regularPrice,
      salePrice: salePrice,
      currencyCode: (prices['currency_code'] as String?) ?? 'QAR',
      isInStock: (json['is_in_stock'] as bool?) ?? true,
      images: rawImages
          .whereType<Map<String, dynamic>>()
          .map(ProductImage.fromJson)
          .toList(),
      categories: rawCats
          .whereType<Map<String, dynamic>>()
          .map(ProductCategory.fromJson)
          .toList(),
      attributes: rawAttrs
          .whereType<Map<String, dynamic>>()
          .map(ProductAttribute.fromJson)
          .toList(),
      variations: rawVars
          .whereType<Map<String, dynamic>>()
          .map(ProductVariation.fromJson)
          .toList(),
      averageRating:
          double.tryParse('${json['average_rating'] ?? '0'}') ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'type': type,
        'permalink': permalink,
        'sku': sku,
        'description': description,
        'short_description': shortDescription,
        'on_sale': onSale,
        'prices': {
          'price': (price * 100).round().toString(),
          'regular_price': (regularPrice * 100).round().toString(),
          'sale_price': (salePrice * 100).round().toString(),
          'currency_code': currencyCode,
          'currency_minor_unit': 2,
        },
        'is_in_stock': isInStock,
        'images': images.map((e) => e.toJson()).toList(),
        'categories': categories.map((e) => e.toJson()).toList(),
        'attributes': attributes.map((e) => e.toJson()).toList(),
        'variations': variations.map((e) => e.toJson()).toList(),
        'average_rating': averageRating.toString(),
        'review_count': reviewCount,
      };
}
