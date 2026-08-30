import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutController extends GetxController {
  final RxString version = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      version.value = 'Version ${info.version} (${info.buildNumber})';
    } catch (_) {
      version.value = '';
    }
  }
}
