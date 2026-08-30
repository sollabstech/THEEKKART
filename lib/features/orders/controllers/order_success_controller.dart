import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../data/models/order_model.dart';

class OrderSuccessController extends GetxController {
  late final OrderModel order;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    order = args['order'] as OrderModel;
  }

  String get eta {
    final method = order.paymentMethod == PaymentMethod.cod
        ? 'Pay on delivery'
        : 'Payment under review';
    return method;
  }

  void trackOrder() => Get.toNamed(
        AppRoutes.orderDetails,
        arguments: {'orderId': order.orderId},
      );

  void continueShopping() => Get.offAllNamed(AppRoutes.main);
}
