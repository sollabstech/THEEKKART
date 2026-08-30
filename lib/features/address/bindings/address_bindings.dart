import 'package:get/get.dart';

import '../controllers/add_address_controller.dart';
import '../controllers/address_controller.dart';

class AddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddressController(Get.find(), Get.find()));
  }
}

class AddAddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddAddressController(Get.find(), Get.find(), Get.find()));
  }
}
