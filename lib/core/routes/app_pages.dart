import 'package:get/get.dart';

import '../../features/splash/bindings/splash_binding.dart';
import '../../features/splash/views/splash_view.dart';
import '../constants/app_constants.dart';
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
    // More routes are registered as features are built (Phase B onwards).
  ];

  static const defaultTransitionDuration = AppConstants.pageTransition;
}
