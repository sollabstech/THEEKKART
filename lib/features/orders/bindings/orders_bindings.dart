import 'package:get/get.dart';

import '../controllers/order_details_controller.dart';
import '../controllers/order_success_controller.dart';
import '../controllers/orders_controller.dart';

class OrderSuccessBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrderSuccessController());
  }
}

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrdersController(Get.find(), Get.find()));
  }
}

class OrderDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
        () => OrderDetailsController(Get.find(), Get.find(), Get.find()));
  }
}
