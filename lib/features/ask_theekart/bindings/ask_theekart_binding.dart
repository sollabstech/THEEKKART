import 'package:get/get.dart';

import '../controllers/ask_theekart_controller.dart';

class AskTheekartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AskTheekartController(Get.find(), Get.find()));
  }
}
