import 'package:get/get.dart';

import '../../data/repositories/address_repository.dart';
import '../../data/repositories/app_config_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/item_request_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/firestore_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/storage_service.dart';
import '../../features/cart/controllers/cart_controller.dart';
import '../controllers/connectivity_controller.dart';
import '../controllers/session_controller.dart';

/// Wires up every long-lived dependency once, before the first route.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // --- Services -----------------------------------------------------------
    Get.put<FirestoreService>(FirestoreService(), permanent: true);
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<NotificationService>(NotificationService(), permanent: true);

    // --- Repositories ----------------------------------------------------- --
    Get.put<AuthRepository>(AuthRepository(), permanent: true);
    Get.put<UserRepository>(UserRepository(), permanent: true);
    Get.put<CatalogRepository>(CatalogRepository(), permanent: true);
    Get.put<CartRepository>(CartRepository(), permanent: true);
    Get.put<AddressRepository>(AddressRepository(), permanent: true);
    Get.put<OrderRepository>(OrderRepository(), permanent: true);
    Get.put<ItemRequestRepository>(ItemRequestRepository(), permanent: true);
    Get.put<NotificationRepository>(NotificationRepository(), permanent: true);
    Get.put<AppConfigRepository>(AppConfigRepository(), permanent: true);

    // --- Global controllers ----------------------------------------------- --
    Get.put<ConnectivityController>(ConnectivityController(), permanent: true);
    Get.put<CartController>(
      CartController(Get.find(), Get.find()),
      permanent: true,
    );
    Get.put<SessionController>(
      SessionController(Get.find(), Get.find(), Get.find()),
      permanent: true,
    );
  }
}
