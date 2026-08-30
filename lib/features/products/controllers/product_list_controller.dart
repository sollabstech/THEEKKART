import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../home/controllers/home_controller.dart';

class ProductListController extends GetxController {
  ProductListController(this._catalog);

  final CatalogRepository _catalog;

  final Rx<ViewState> state = ViewState.loading.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final Rx<ProductSort> sort = ProductSort.relevance.obs;
  final RxString title = 'Products'.obs;

  String? _categoryId;
  String? _filter;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    _categoryId = args['categoryId'] as String?;
    _filter = args['filter'] as String?;
    title.value = (args['title'] as String?) ?? 'Products';
    load();
  }

  Future<void> load() async {
    state.value = ViewState.loading;
    try {
      final list = await _catalog.getProducts(
        categoryId: _categoryId,
        featuredOnly: _filter == 'featured',
        popularOnly: _filter == 'popular',
        bestDealsOnly: _filter == 'best_deals',
        recentOnly: _filter == 'recent',
        sort: sort.value,
      );
      products.assignAll(list);
      state.value = ViewState.ready;
    } catch (_) {
      state.value = ViewState.error;
    }
  }

  Future<void> refreshAll() => load();

  void changeSort(ProductSort value) {
    if (value == sort.value) return;
    sort.value = value;
    load();
  }
}
