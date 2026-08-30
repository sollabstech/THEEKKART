import 'package:get/get.dart';

import '../../categories/controllers/categories_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../orders/controllers/orders_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/main_controller.dart';

/// Prepares the shell and every tab's controller so switching tabs is instant.
class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MainController());
    Get.lazyPut(() => HomeController(
          Get.find(),
          Get.find(),
          Get.find(),
          Get.find(),
        ));
    Get.lazyPut(() => CategoriesController(Get.find()));
    Get.lazyPut(() => OrdersController(Get.find(), Get.find()));
    Get.lazyPut(() => ProfileController(Get.find()));
  }
}
