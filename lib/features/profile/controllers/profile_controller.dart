import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/user_model.dart';
import '../../main/controllers/main_controller.dart';

class ProfileController extends GetxController {
  ProfileController(this._session);

  final SessionController _session;

  final RxString appVersion = ''.obs;

  UserModel? get user => _session.user.value;
  Rxn<UserModel> get userRx => _session.user;

  @override
  void onInit() {
    super.onInit();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      appVersion.value = 'v${info.version} (${info.buildNumber})';
    } catch (_) {
      appVersion.value = '';
    }
  }

  void editProfile() => Get.toNamed(AppRoutes.profileSetup);
  void openOrders() => MainController.to.goToOrders();
  void openAddresses() => Get.toNamed(AppRoutes.addresses);
  void openNotifications() => Get.toNamed(AppRoutes.notifications);
  void openSupport() => Get.toNamed(AppRoutes.support);
  void openAbout() => Get.toNamed(AppRoutes.about);

  Future<void> confirmLogout() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You’ll need to sign in again to place orders.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _session.signOut();
    Get.offAllNamed(AppRoutes.login);
  }
}
