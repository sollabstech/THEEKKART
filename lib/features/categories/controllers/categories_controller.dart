import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../data/models/category_model.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../home/controllers/home_controller.dart';

class CategoriesController extends GetxController {
  CategoriesController(this._catalog);

  final CatalogRepository _catalog;

  final Rx<ViewState> state = ViewState.loading.obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = ViewState.loading;
    try {
      categories.assignAll(await _catalog.getCategories());
      state.value = ViewState.ready;
    } catch (_) {
      state.value = ViewState.error;
    }
  }

  Future<void> refreshAll() => load();

  void open(CategoryModel c) => Get.toNamed(
        AppRoutes.productList,
        arguments: {'categoryId': c.id, 'title': c.name},
      );
}
