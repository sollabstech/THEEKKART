import '../../core/constants/app_constants.dart';
import '../mock/mock_catalog.dart';
import '../mock/mock_delay.dart';
import '../models/banner_model.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';

enum ProductSort { relevance, priceLowHigh, priceHighLow, discount, newest }

/// Read-only catalogue: categories, products, banners and search.
class CatalogRepository {
  CatalogRepository({FirestoreService? firestore})
      : _fs = firestore ?? FirestoreService();

  final FirestoreService _fs;

  Future<List<CategoryModel>> getCategories() async {
    if (AppConstants.useMockBackend) {
      return mockDelay(
        [...MockCatalog.categories]..sort(
            (a, b) => a.sortOrder.compareTo(b.sortOrder),
          ),
      );
    }
    final rows = await _fs.getList(
      AppConstants.cCategories,
      query: (q) => q.where('isActive', isEqualTo: true).orderBy('sortOrder'),
    );
    return rows.map((m) => CategoryModel.fromMap(m, id: m['id'])).toList();
  }

  Future<List<BannerModel>> getBanners() async {
    if (AppConstants.useMockBackend) {
      return mockDelay([...MockCatalog.banners]);
    }
    final rows = await _fs.getList(
      AppConstants.cBanners,
      query: (q) => q.where('isActive', isEqualTo: true).orderBy('sortOrder'),
    );
    return rows.map((m) => BannerModel.fromMap(m, id: m['id'])).toList();
  }

  Future<List<ProductModel>> getProducts({
    String? categoryId,
    bool featuredOnly = false,
    bool popularOnly = false,
    bool bestDealsOnly = false,
    bool recentOnly = false,
    ProductSort sort = ProductSort.relevance,
    int limit = 100,
  }) async {
    if (AppConstants.useMockBackend) {
      var list = MockCatalog.products.where((p) {
        if (categoryId != null && p.categoryId != categoryId) return false;
        if (featuredOnly && !p.isFeatured) return false;
        if (popularOnly && !p.isPopular) return false;
        if (bestDealsOnly && !p.isBestDeal) return false;
        if (recentOnly && !p.isRecentlyAdded) return false;
        return true;
      }).toList();
      list = _applySort(list, sort);
      return mockDelay(list.take(limit).toList());
    }

    final rows = await _fs.getList(
      AppConstants.cProducts,
      query: (q) {
        var query = q.where('isActive', isEqualTo: true);
        if (categoryId != null) {
          query = query.where('categoryId', isEqualTo: categoryId);
        }
        if (featuredOnly) query = query.where('isFeatured', isEqualTo: true);
        if (popularOnly) query = query.where('isPopular', isEqualTo: true);
        if (bestDealsOnly) query = query.where('isBestDeal', isEqualTo: true);
        return query.limit(limit);
      },
    );
    final list =
        rows.map((m) => ProductModel.fromMap(m, id: m['id'])).toList();
    return _applySort(list, sort);
  }

  Future<ProductModel?> getProduct(String id) async {
    if (AppConstants.useMockBackend) {
      final match = MockCatalog.products.where((p) => p.id == id).toList();
      return mockDelay(match.isEmpty ? null : match.first);
    }
    final map = await _fs.getDoc('${AppConstants.cProducts}/$id');
    return map == null ? null : ProductModel.fromMap(map, id: id);
  }

  Future<List<ProductModel>> relatedProducts(ProductModel product) async {
    final list = await getProducts(categoryId: product.categoryId, limit: 12);
    return list.where((p) => p.id != product.id).toList();
  }

  /// Search across product name / category / description.
  Future<CatalogSearchResult> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return const CatalogSearchResult(products: [], categories: []);
    }

    if (AppConstants.useMockBackend) {
      final products = MockCatalog.products
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.categoryName.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q))
          .toList();
      final categories = MockCatalog.categories
          .where((c) => c.name.toLowerCase().contains(q))
          .toList();
      return mockDelay(
        CatalogSearchResult(products: products, categories: categories),
      );
    }

    // Firestore has no native substring search. When Firebase goes live this
    // is backed by a lowercase keyword array on each product document (or an
    // external index such as Algolia / Typesense). Until then it matches on a
    // `keywords` array-contains.
    final rows = await _fs.getList(
      AppConstants.cProducts,
      query: (ref) => ref.where('keywords', arrayContains: q).limit(30),
    );
    final products =
        rows.map((m) => ProductModel.fromMap(m, id: m['id'])).toList();
    final allCategories = await getCategories();
    final categories =
        allCategories.where((c) => c.name.toLowerCase().contains(q)).toList();
    return CatalogSearchResult(products: products, categories: categories);
  }

  List<ProductModel> _applySort(List<ProductModel> list, ProductSort sort) {
    final sorted = [...list];
    switch (sort) {
      case ProductSort.priceLowHigh:
        sorted.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHighLow:
        sorted.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.discount:
        sorted.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
      case ProductSort.newest:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case ProductSort.relevance:
        sorted.sort((a, b) {
          final aScore = (a.isPopular ? 2 : 0) + (a.isFeatured ? 1 : 0);
          final bScore = (b.isPopular ? 2 : 0) + (b.isFeatured ? 1 : 0);
          return bScore.compareTo(aScore);
        });
    }
    return sorted;
  }
}

class CatalogSearchResult {
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  const CatalogSearchResult({required this.products, required this.categories});

  bool get isEmpty => products.isEmpty && categories.isEmpty;
  int get total => products.length + categories.length;
}
