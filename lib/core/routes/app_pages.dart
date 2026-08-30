import 'package:get/get.dart';

import '../../features/about/bindings/about_binding.dart';
import '../../features/about/views/about_view.dart';
import '../../features/address/bindings/address_bindings.dart';
import '../../features/address/views/add_address_view.dart';
import '../../features/address/views/address_view.dart';
import '../../features/ask_theekart/bindings/ask_theekart_binding.dart';
import '../../features/ask_theekart/views/ask_theekart_view.dart';
import '../../features/auth/bindings/auth_bindings.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/otp_view.dart';
import '../../features/auth/views/profile_setup_view.dart';
import '../../features/cart/views/cart_view.dart';
import '../../features/checkout/bindings/checkout_binding.dart';
import '../../features/checkout/views/checkout_view.dart';
import '../../features/main/bindings/main_binding.dart';
import '../../features/main/views/main_view.dart';
import '../../features/notifications/bindings/notifications_binding.dart';
import '../../features/notifications/views/notifications_view.dart';
import '../../features/orders/bindings/orders_bindings.dart';
import '../../features/orders/views/order_details_view.dart';
import '../../features/orders/views/order_success_view.dart';
import '../../features/orders/views/orders_view.dart';
import '../../features/payment/bindings/payment_binding.dart';
import '../../features/payment/views/payment_view.dart';
import '../../features/products/bindings/products_bindings.dart';
import '../../features/products/views/product_details_view.dart';
import '../../features/products/views/product_list_view.dart';
import '../../features/search/bindings/search_binding.dart';
import '../../features/search/views/search_view.dart';
import '../../features/splash/bindings/splash_binding.dart';
import '../../features/splash/views/splash_view.dart';
import '../../features/support/bindings/support_binding.dart';
import '../../features/support/views/support_view.dart';
import 'app_routes.dart';

/// GetX route table. Each entry pairs a view with its binding so controllers
/// are created lazily on navigation and disposed on pop.
class AppPages {
  AppPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.otp,
      page: () => const OtpView(),
      binding: OtpBinding(),
    ),
    GetPage(
      name: AppRoutes.profileSetup,
      page: () => const ProfileSetupView(),
      binding: ProfileSetupBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainView(),
      binding: MainBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchView(),
      binding: SearchBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.productList,
      page: () => const ProductListView(),
      binding: ProductListBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetails,
      page: () => const ProductDetailsView(),
      binding: ProductDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
    ),
    GetPage(
      name: AppRoutes.payment,
      page: () => const PaymentView(),
      binding: PaymentBinding(),
    ),
    GetPage(
      name: AppRoutes.addresses,
      page: () => const AddressView(),
      binding: AddressBinding(),
    ),
    GetPage(
      name: AppRoutes.addAddress,
      page: () => const AddAddressView(),
      binding: AddAddressBinding(),
    ),
    GetPage(
      name: AppRoutes.orderSuccess,
      page: () => const OrderSuccessView(),
      binding: OrderSuccessBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => const OrdersView(),
      binding: OrdersBinding(),
    ),
    GetPage(
      name: AppRoutes.orderDetails,
      page: () => const OrderDetailsView(),
      binding: OrderDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.askTheekart,
      page: () => const AskTheekartView(),
      binding: AskTheekartBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: AppRoutes.support,
      page: () => const SupportView(),
      binding: SupportBinding(),
    ),
    GetPage(
      name: AppRoutes.about,
      page: () => const AboutView(),
      binding: AboutBinding(),
    ),
  ];
}
