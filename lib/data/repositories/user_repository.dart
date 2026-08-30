import '../../core/constants/app_constants.dart';
import '../mock/mock_db.dart';
import '../mock/mock_delay.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

/// Reads / writes the customer profile document (`users/{uid}`).
class UserRepository {
  UserRepository({FirestoreService? firestore})
      : _fs = firestore ?? FirestoreService();

  final FirestoreService _fs;

  Future<UserModel?> getProfile(String uid) async {
    if (AppConstants.useMockBackend) {
      return mockDelay(MockDb.instance.currentUser);
    }
    final map = await _fs.getDoc('${AppConstants.cUsers}/$uid');
    return map == null ? null : UserModel.fromMap(map, id: uid);
  }

  Future<bool> profileExists(String uid) async {
    final profile = await getProfile(uid);
    return profile != null && profile.isComplete;
  }

  Future<UserModel> upsertProfile(UserModel user) async {
    final now = DateTime.now();
    final toSave = user.copyWith(updatedAt: now);

    if (AppConstants.useMockBackend) {
      await mockGap();
      MockDb.instance.seedForUser(toSave);
      MockDb.instance.currentUser = toSave;
      return toSave;
    }

    await _fs.setDoc('${AppConstants.cUsers}/${user.uid}', {
      ...toSave.toMap(),
      'createdAt': _fs.serverTime,
      'updatedAt': _fs.serverTime,
    });
    return toSave;
  }

  Future<UserModel> updateFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      final current = MockDb.instance.currentUser ?? UserModel.empty();
      final updated = current.copyWith(
        name: fields['name'] as String?,
        email: fields['email'] as String?,
        phone: fields['phone'] as String?,
        photoUrl: fields['photoUrl'] as String?,
      );
      MockDb.instance.currentUser = updated;
      return updated;
    }

    await _fs.updateDoc('${AppConstants.cUsers}/$uid', {
      ...fields,
      'updatedAt': _fs.serverTime,
    });
    return (await getProfile(uid))!;
  }
}
