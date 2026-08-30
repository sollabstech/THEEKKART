import 'package:get/get.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/repositories/app_config_repository.dart';
import '../../../data/services/notification_service.dart';

class SplashController extends GetxController {
  SplashController(this._session, this._config, this._notifications);

  final SessionController _session;
  final AppConfigRepository _config;
  final NotificationService _notifications;

  @override
  void onReady() {
    super.onReady();
    _boot();
  }

  Future<void> _boot() async {
    // Run startup work and the splash animation in parallel; leave the brand
    // on screen for at least [_minSplash].
    final started = DateTime.now();

    await Future.wait([
      _config.load(),
      _notifications.init(),
    ]);

    final route = await _session.resolveStartRoute(
      signedInRoute: AppRoutes.main,
      loginRoute: AppRoutes.login,
      profileSetupRoute: AppRoutes.profileSetup,
    );

    final elapsed = DateTime.now().difference(started);
    const minSplash = Duration(milliseconds: 2200);
    if (elapsed < minSplash) {
      await Future.delayed(minSplash - elapsed);
    }

    await Get.offAllNamed(route);
  }
}
