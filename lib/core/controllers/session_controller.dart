import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/notification_service.dart';
import '../../features/cart/controllers/cart_controller.dart';

/// App-wide session state: who is signed in and their profile.
/// Lives for the whole app lifetime (registered permanently in InitialBinding).
class SessionController extends GetxController {
  SessionController(this._authRepo, this._userRepo, this._notifications);

  final AuthRepository _authRepo;
  final UserRepository _userRepo;
  final NotificationService _notifications;

  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxBool isReady = false.obs;

  String? get uid => _authRepo.currentUid;
  bool get isSignedIn => _authRepo.isSignedIn;
  bool get hasProfile => (user.value?.isComplete ?? false);
  String get greetingName {
    final n = user.value?.name.trim() ?? '';
    if (n.isEmpty) return 'there';
    return n.split(' ').first;
  }

  /// Called by SplashController. Resolves the landing route.
  Future<String> resolveStartRoute({
    required String signedInRoute,
    required String loginRoute,
    required String profileSetupRoute,
  }) async {
    isReady.value = false;
    final id = _authRepo.currentUid;
    if (id == null) {
      isReady.value = true;
      return loginRoute;
    }
    Get.find<CartController>().bindUser(id);
    final profile = await _userRepo.getProfile(id);
    user.value = profile;
    isReady.value = true;
    if (profile == null || !profile.isComplete) return profileSetupRoute;
    _notifications.subscribeToBroadcasts();
    return signedInRoute;
  }

  /// Called after OTP / Google sign-in succeeds.
  Future<void> onSignedIn(AuthUser authUser) async {
    Get.find<CartController>().bindUser(authUser.uid);
    final existing = await _userRepo.getProfile(authUser.uid);
    user.value = existing;
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    String? email,
    String? photoUrl,
  }) async {
    final id = _authRepo.currentUid;
    if (id == null) return;
    final now = DateTime.now();
    final base = user.value ??
        UserModel(
          uid: id,
          name: '',
          phone: phone,
          createdAt: now,
          updatedAt: now,
        );
    final saved = await _userRepo.upsertProfile(
      base.copyWith(
        name: name,
        phone: phone,
        email: email,
        photoUrl: photoUrl,
      ),
    );
    user.value = saved;
    _notifications.subscribeToBroadcasts();
  }

  Future<void> refreshProfile() async {
    final id = _authRepo.currentUid;
    if (id == null) return;
    user.value = await _userRepo.getProfile(id);
  }

  Future<void> signOut() async {
    await _authRepo.signOut();
    user.value = null;
    Get.find<CartController>().bindUser(null);
  }
}
