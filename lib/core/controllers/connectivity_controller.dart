import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Tracks online/offline state app-wide. Screens can react with `Obx`, and
/// [OfflineBanner] listens to it.
class ConnectivityController extends GetxController {
  final RxBool isOnline = true.obs;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _check();
    _sub = Connectivity().onConnectivityChanged.listen(_update);
  }

  Future<void> _check() async {
    _update(await Connectivity().checkConnectivity());
  }

  void _update(List<ConnectivityResult> results) {
    isOnline.value = results.any((r) => r != ConnectivityResult.none);
  }

  /// For manual "Retry" buttons.
  Future<bool> recheck() async {
    await _check();
    return isOnline.value;
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
