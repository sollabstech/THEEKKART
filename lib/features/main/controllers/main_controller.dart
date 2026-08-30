import 'package:get/get.dart';

/// Owns the bottom-navigation tab index for the app shell.
class MainController extends GetxController {
  static MainController get to => Get.find();

  final RxInt tabIndex = 0.obs;

  static const int home = 0;
  static const int categories = 1;
  static const int cart = 2;
  static const int orders = 3;
  static const int profile = 4;

  void changeTab(int index) {
    if (index == tabIndex.value) return;
    tabIndex.value = index;
  }

  void goHome() => changeTab(home);
  void goToCart() => changeTab(cart);
  void goToOrders() => changeTab(orders);
}
