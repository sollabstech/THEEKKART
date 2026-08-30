import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../models/cart_model.dart';
import '../models/product_model.dart';

/// The cart lives entirely on the device (get_storage) so it survives app
/// restarts and screen navigation. It is namespaced per user id so switching
/// accounts never leaks items.
class CartRepository {
  CartRepository({GetStorage? box}) : _box = box ?? GetStorage();

  final GetStorage _box;
  static const _prefix = 'cart_v1_';
  String _uid = 'guest';

  void bindUser(String? uid) => _uid = (uid == null || uid.isEmpty) ? 'guest' : uid;

  String get _key => '$_prefix$_uid';

  List<CartItem> load() {
    final raw = _box.read<String>(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<CartItem> items) async {
    await _box.write(_key, jsonEncode(items.map((e) => e.toMap()).toList()));
  }

  Future<void> clear() => _box.remove(_key);

  /// Merges a guest cart into the user cart after sign-in.
  Future<List<CartItem>> adoptGuestCart(String uid) async {
    final guestRaw = _box.read<String>('${_prefix}guest');
    bindUser(uid);
    if (guestRaw == null) return load();

    final current = {for (final i in load()) i.productId: i};
    try {
      final guestItems = (jsonDecode(guestRaw) as List<dynamic>)
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map)));
      for (final gi in guestItems) {
        final existing = current[gi.productId];
        current[gi.productId] = existing == null
            ? gi
            : existing.copyWith(quantity: existing.quantity + gi.quantity);
      }
      await save(current.values.toList());
      await _box.remove('${_prefix}guest');
    } catch (_) {/* ignore malformed guest cart */}
    return load();
  }

  // Convenience mutations used by CartController -----------------------------

  List<CartItem> add(List<CartItem> items, ProductModel product, {int qty = 1}) {
    final next = [...items];
    final idx = next.indexWhere((e) => e.productId == product.id);
    if (idx == -1) {
      next.add(CartItem.fromProduct(product, quantity: qty));
    } else {
      next[idx] = next[idx].copyWith(quantity: next[idx].quantity + qty);
    }
    return next;
  }

  List<CartItem> setQuantity(List<CartItem> items, String productId, int qty) {
    final next = <CartItem>[];
    for (final item in items) {
      if (item.productId == productId) {
        if (qty > 0) next.add(item.copyWith(quantity: qty));
      } else {
        next.add(item);
      }
    }
    return next;
  }

  List<CartItem> remove(List<CartItem> items, String productId) =>
      items.where((e) => e.productId != productId).toList();
}
