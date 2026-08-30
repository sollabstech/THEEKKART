import '../../core/constants/app_constants.dart';
import '../mock/mock_delay.dart';
import '../models/app_config_model.dart';
import '../services/firestore_service.dart';

/// Remote config (`app_config/general`) – delivery charge, support contacts,
/// UPI details, order kill-switch. Managed by the future Admin Panel.
class AppConfigRepository {
  AppConfigRepository({FirestoreService? firestore})
      : _fs = firestore ?? FirestoreService();

  final FirestoreService _fs;
  AppConfigModel _cached = AppConfigModel.fallback();
  AppConfigModel get value => _cached;

  Future<AppConfigModel> load() async {
    if (AppConstants.useMockBackend) {
      _cached = await mockDelay(AppConfigModel.fallback());
      return _cached;
    }
    final map = await _fs.getDoc('${AppConstants.cAppConfig}/general');
    _cached =
        map == null ? AppConfigModel.fallback() : AppConfigModel.fromMap(map);
    return _cached;
  }
}
