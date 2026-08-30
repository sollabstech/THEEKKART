import 'package:get/get.dart';

import '../controllers/login_controller.dart';
import '../controllers/otp_controller.dart';
import '../controllers/profile_setup_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginController(Get.find(), Get.find()));
  }
}

class OtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OtpController(Get.find(), Get.find()));
  }
}

class ProfileSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileSetupController(Get.find(), Get.find()));
  }
}
