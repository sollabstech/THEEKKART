import 'package:get/get.dart';

import '../../../data/models/cart_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/app_config_repository.dart';
import '../../../data/repositories/cart_repository.dart';

/// Global cart. Registered permanently so items survive navigation and app
/// restarts (persisted via [CartRepository] / get_storage).
class CartController extends GetxController {
  CartController(this._repo, this._config);

  final CartRepository _repo;
  final AppConfigRepository _config;

  final RxList<CartItem> items = <CartItem>[].obs;

  /// Increments every time something is added — views listen to animate the
  /// cart badge / fly-to-cart effect.
  final RxInt bumpTick = 0.obs;
  final RxString lastAddedId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    items.assignAll(_repo.load());
  }

  // ---- derived ----
  int get count => items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => items.isEmpty;
  double get subtotal => items.fold(0, (sum, i) => sum + i.lineTotal);
  double get mrpTotal => items.fold(0, (sum, i) => sum + i.lineMrpTotal);
  double get savings => (mrpTotal - subtotal).clamp(0, double.infinity);
  double get deliveryCharge =>
      isEmpty ? 0 : _config.value.deliveryChargeFor(subtotal);
  double get total => subtotal + deliveryCharge;
  double get freeDeliveryGap =>
      (_config.value.freeDeliveryThreshold - subtotal).clamp(0, double.infinity);
  bool get hasUnavailableItems => items.any((i) => !i.inStock);

  int quantityOf(String productId) {
    for (final i in items) {
      if (i.productId == productId) return i.quantity;
    }
    return 0;
  }

  bool isInCart(String productId) => quantityOf(productId) > 0;

  // ---- mutations ----
  Future<void> add(ProductModel product, {int qty = 1}) async {
    items.assignAll(_repo.add(items, product, qty: qty));
    lastAddedId.value = product.id;
    bumpTick.value++;
    await _persist();
  }

  Future<void> increment(String productId) async {
    items.assignAll(
      _repo.setQuantity(items, productId, quantityOf(productId) + 1),
    );
    bumpTick.value++;
    await _persist();
  }

  Future<void> decrement(String productId) async {
    final next = quantityOf(productId) - 1;
    items.assignAll(_repo.setQuantity(items, productId, next));
    await _persist();
  }

  Future<void> setQuantity(String productId, int qty) async {
    items.assignAll(_repo.setQuantity(items, productId, qty));
    await _persist();
  }

  Future<void> remove(String productId) async {
    items.assignAll(_repo.remove(items, productId));
    await _persist();
  }

  Future<void> clear() async {
    items.clear();
    await _repo.clear();
  }

  void bindUser(String? uid) {
    _repo.bindUser(uid);
    items.assignAll(_repo.load());
  }

  Future<void> adoptGuestCartFor(String uid) async {
    final merged = await _repo.adoptGuestCart(uid);
    items.assignAll(merged);
  }

  /// Used by "Reorder". Returns the names of items that couldn't be added.
  Future<List<String>> addAll(List<ProductModel> products) async {
    final unavailable = <String>[];
    var next = [...items];
    for (final p in products) {
      if (!p.inStock) {
        unavailable.add(p.name);
        continue;
      }
      next = _repo.add(next, p);
    }
    items.assignAll(next);
    bumpTick.value++;
    await _persist();
    return unavailable;
  }

  Future<void> _persist() => _repo.save(items);
}
