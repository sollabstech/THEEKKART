import '../../core/constants/app_constants.dart';
import '../mock/mock_db.dart';
import '../mock/mock_delay.dart';
import '../models/address_model.dart';
import '../services/firestore_service.dart';

/// CRUD for `users/{uid}/addresses/{addressId}`.
class AddressRepository {
  AddressRepository({FirestoreService? firestore})
      : _fs = firestore ?? FirestoreService();

  final FirestoreService _fs;

  String _path(String uid) => '${AppConstants.cUsers}/$uid/${AppConstants.cAddresses}';

  Future<List<AddressModel>> getAddresses(String uid) async {
    if (AppConstants.useMockBackend) {
      final list = [...MockDb.instance.addresses]
        ..sort((a, b) {
          if (a.isDefault != b.isDefault) return a.isDefault ? -1 : 1;
          return b.createdAt.compareTo(a.createdAt);
        });
      return mockDelay(list);
    }
    final rows = await _fs.getList(_path(uid));
    return rows.map((m) => AddressModel.fromMap(m, id: m['id'])).toList();
  }

  Future<AddressModel?> getDefault(String uid) async {
    final all = await getAddresses(uid);
    if (all.isEmpty) return null;
    return all.firstWhere((a) => a.isDefault, orElse: () => all.first);
  }

  Future<AddressModel> addAddress(String uid, AddressModel address) async {
    final isFirst = (await getAddresses(uid)).isEmpty;
    final toSave = address.copyWith(isDefault: address.isDefault || isFirst);

    if (AppConstants.useMockBackend) {
      await mockGap();
      final withId = AddressModel.fromMap(
        toSave.toMap()..['id'] = 'addr_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (withId.isDefault) _clearDefaultsMock();
      MockDb.instance.addresses.add(withId);
      return withId;
    }

    final id = _fs.newId(_path(uid));
    final withId = AddressModel.fromMap(toSave.toMap()..['id'] = id);
    if (withId.isDefault) await _clearDefaultsFirestore(uid);
    await _fs.setDoc('${_path(uid)}/$id', withId.toMap());
    return withId;
  }

  Future<void> updateAddress(String uid, AddressModel address) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      final idx = MockDb.instance.addresses
          .indexWhere((a) => a.id == address.id);
      if (idx == -1) return;
      if (address.isDefault) _clearDefaultsMock();
      MockDb.instance.addresses[idx] = address;
      return;
    }
    if (address.isDefault) await _clearDefaultsFirestore(uid);
    await _fs.setDoc('${_path(uid)}/${address.id}', address.toMap());
  }

  Future<void> deleteAddress(String uid, String addressId) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      MockDb.instance.addresses.removeWhere((a) => a.id == addressId);
      final list = MockDb.instance.addresses;
      if (list.isNotEmpty && !list.any((a) => a.isDefault)) {
        MockDb.instance.addresses[0] =
            list.first.copyWith(isDefault: true);
      }
      return;
    }
    await _fs.deleteDoc('${_path(uid)}/$addressId');
  }

  Future<void> setDefault(String uid, String addressId) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      final updated = MockDb.instance.addresses
          .map((a) => a.copyWith(isDefault: a.id == addressId))
          .toList();
      MockDb.instance.addresses
        ..clear()
        ..addAll(updated);
      return;
    }
    await _clearDefaultsFirestore(uid);
    await _fs.updateDoc('${_path(uid)}/$addressId', {'isDefault': true});
  }

  void _clearDefaultsMock() {
    final updated = MockDb.instance.addresses
        .map((a) => a.copyWith(isDefault: false))
        .toList();
    MockDb.instance.addresses
      ..clear()
      ..addAll(updated);
  }

  Future<void> _clearDefaultsFirestore(String uid) async {
    final rows = await _fs.getList(
      _path(uid),
      query: (q) => q.where('isDefault', isEqualTo: true),
    );
    for (final r in rows) {
      await _fs.updateDoc('${_path(uid)}/${r['id']}', {'isDefault': false});
    }
  }
}
