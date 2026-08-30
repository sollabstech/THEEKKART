import 'package:get/get.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/banner_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/address_repository.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../data/repositories/notification_repository.dart';

export '../../../core/utils/view_state.dart';

class HomeController extends GetxController {
  HomeController(
    this._catalog,
    this._addresses,
    this._notifications,
    this._session,
  );

  final CatalogRepository _catalog;
  final AddressRepository _addresses;
  final NotificationRepository _notifications;
  final SessionController _session;

  final Rx<ViewState> state = ViewState.loading.obs;

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<BannerModel> banners = <BannerModel>[].obs;
  final RxList<ProductModel> popular = <ProductModel>[].obs;
  final RxList<ProductModel> featured = <ProductModel>[].obs;
  final RxList<ProductModel> bestDeals = <ProductModel>[].obs;
  final RxList<ProductModel> recent = <ProductModel>[].obs;

  final RxString deliveryLocation = 'Set your location'.obs;
  final RxInt unreadNotifications = 0.obs;

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get userName => _session.greetingName;

  @override
  void onInit() {
    super.onInit();
    load();
    _bindNotifications();
  }

  void _bindNotifications() {
    final uid = _session.uid;
    if (uid == null) return;
    _notifications.watch(uid).listen((items) {
      unreadNotifications.value = _notifications.unreadCount(items);
    });
  }

  Future<void> load() async {
    state.value = ViewState.loading;
    try {
      final results = await Future.wait([
        _catalog.getCategories(),
        _catalog.getBanners(),
        _catalog.getProducts(popularOnly: true, limit: 10),
        _catalog.getProducts(featuredOnly: true, limit: 10),
        _catalog.getProducts(
            bestDealsOnly: true, sort: ProductSort.discount, limit: 10),
        _catalog.getProducts(recentOnly: true, sort: ProductSort.newest, limit: 10),
      ]);

      categories.assignAll(results[0] as List<CategoryModel>);
      banners.assignAll(results[1] as List<BannerModel>);
      popular.assignAll(results[2] as List<ProductModel>);
      featured.assignAll(results[3] as List<ProductModel>);
      bestDeals.assignAll(results[4] as List<ProductModel>);
      recent.assignAll(results[5] as List<ProductModel>);

      await _loadLocation();
      state.value = ViewState.ready;
    } catch (_) {
      state.value = ViewState.error;
    }
  }

  Future<void> _loadLocation() async {
    final uid = _session.uid;
    if (uid == null) return;
    final def = await _addresses.getDefault(uid);
    if (def != null) {
      deliveryLocation.value = def.landmark?.isNotEmpty == true
          ? '${def.label.display} · ${def.landmark}'
          : '${def.label.display} · ${def.pincode}';
    }
  }

  Future<void> refreshAll() => load();

  // ---- navigation ----
  void openCategory(CategoryModel c) => Get.toNamed(
        AppRoutes.productList,
        arguments: {'categoryId': c.id, 'title': c.name},
      );

  void openSection(String title, {String? filter}) => Get.toNamed(
        AppRoutes.productList,
        arguments: {'title': title, 'filter': filter},
      );

  void openSearch() => Get.toNamed(AppRoutes.search);
  void openNotifications() => Get.toNamed(AppRoutes.notifications);
  void openAskTheekart() => Get.toNamed(AppRoutes.askTheekart);
  void openLocationPicker() => Get.toNamed(AppRoutes.addresses);

  void onBannerTap(BannerModel banner) {
    switch (banner.actionType) {
      case 'category':
        Get.toNamed(AppRoutes.productList,
            arguments: {'categoryId': banner.actionValue, 'title': banner.title});
      case 'product':
        Get.toNamed(AppRoutes.productDetails,
            arguments: {'productId': banner.actionValue});
      default:
        break;
    }
  }
}
