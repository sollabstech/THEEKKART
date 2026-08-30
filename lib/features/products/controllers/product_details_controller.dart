import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../home/controllers/home_controller.dart';

class ProductDetailsController extends GetxController {
  ProductDetailsController(this._catalog, this._cart);

  final CatalogRepository _catalog;
  final CartController _cart;

  final Rx<ViewState> state = ViewState.loading.obs;
  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final RxList<ProductModel> related = <ProductModel>[].obs;
  final RxInt quantity = 1.obs;
  final RxInt activeImage = 0.obs;

  late final String heroTag;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    heroTag = (args['heroTag'] as String?) ?? 'product_${DateTime.now().millisecondsSinceEpoch}';
    final passed = args['product'];
    if (passed is ProductModel) {
      product.value = passed;
      state.value = ViewState.ready;
      _loadExtras(passed.id);
    } else {
      _loadById(args['productId'] as String?);
    }
  }

  Future<void> _loadById(String? id) async {
    if (id == null) {
      state.value = ViewState.error;
      return;
    }
    state.value = ViewState.loading;
    try {
      final p = await _catalog.getProduct(id);
      if (p == null) {
        state.value = ViewState.error;
        return;
      }
      product.value = p;
      state.value = ViewState.ready;
      _loadExtras(id);
    } catch (_) {
      state.value = ViewState.error;
    }
  }

  Future<void> _loadExtras(String id) async {
    try {
      final p = product.value;
      if (p == null) return;
      final rel = await _catalog.relatedProducts(p);
      related.assignAll(rel);
      // refresh with the canonical copy (stock etc.)
      final fresh = await _catalog.getProduct(id);
      if (fresh != null) product.value = fresh;
    } catch (_) {/* extras are best-effort */}
  }

  int get cartQuantity => _cart.quantityOf(product.value?.id ?? '');
  bool get inCart => cartQuantity > 0;

  void incrementCart() {
    final id = product.value?.id;
    if (id != null) _cart.increment(id);
  }

  void decrementCart() {
    final id = product.value?.id;
    if (id != null) _cart.decrement(id);
  }

  void increment() => quantity.value++;
  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }

  Future<void> addToCart() async {
    final p = product.value;
    if (p == null || !p.inStock) return;
    await _cart.add(p, qty: quantity.value);
    UiHelpers.success('${p.name} added to cart');
    quantity.value = 1;
  }

  void goToCart() => Get.toNamed(AppRoutes.cart);

  void openRelated(ProductModel p) => Get.toNamed(
        AppRoutes.productDetails,
        arguments: {'product': p, 'heroTag': 'related_${p.id}'},
        preventDuplicates: false,
      );
}
