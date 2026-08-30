import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../mock/mock_db.dart';
import '../mock/mock_delay.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';

/// Draft passed from checkout → payment → place-order.
class OrderDraft {
  final String userId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String? landmark;
  final String pincode;
  final String? deliveryInstructions;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryCharge;
  PaymentMethod paymentMethod;
  String? paymentReference;

  OrderDraft({
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    this.landmark,
    required this.pincode,
    this.deliveryInstructions,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    this.paymentMethod = PaymentMethod.cod,
    this.paymentReference,
  });

  double get total => subtotal + deliveryCharge;
}

class OrderRepository {
  OrderRepository({FirestoreService? firestore})
      : _fs = firestore ?? FirestoreService();

  final FirestoreService _fs;

  Future<OrderModel> placeOrder(OrderDraft draft) async {
    final now = DateTime.now();
    final id = AppConstants.useMockBackend
        ? 'ord_${now.millisecondsSinceEpoch}'
        : _fs.newId(AppConstants.cOrders);

    final order = OrderModel(
      orderId: id,
      userId: draft.userId,
      customerName: draft.customerName,
      customerPhone: draft.customerPhone,
      deliveryAddress: draft.deliveryAddress,
      landmark: draft.landmark,
      pincode: draft.pincode,
      deliveryInstructions: draft.deliveryInstructions,
      items: draft.items.map(OrderItem.fromCartItem).toList(),
      subtotal: draft.subtotal,
      deliveryCharge: draft.deliveryCharge,
      totalAmount: draft.total,
      paymentMethod: draft.paymentMethod,
      paymentStatus: draft.paymentMethod == PaymentMethod.upi &&
              (draft.paymentReference ?? '').isNotEmpty
          ? PaymentStatus.submitted
          : PaymentStatus.pending,
      paymentReference: draft.paymentReference,
      orderStatus: OrderStatus.received,
      createdAt: now,
      updatedAt: now,
    );

    if (AppConstants.useMockBackend) {
      await mockGap(minMs: 700, maxMs: 1100);
      MockDb.instance.addOrder(order);
      return order;
    }

    await _fs.setDoc('${AppConstants.cOrders}/$id', {
      ...order.toMap(),
      'createdAt': _fs.serverTime,
      'updatedAt': _fs.serverTime,
    });
    return order;
  }

  Future<List<OrderModel>> getOrders(String userId) async {
    if (AppConstants.useMockBackend) {
      return mockDelay(
        MockDb.instance.orders.where((o) => o.userId == userId).toList(),
      );
    }
    final rows = await _fs.getList(
      AppConstants.cOrders,
      query: (q) => q
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true),
    );
    return rows.map((m) => OrderModel.fromMap(m, id: m['id'])).toList();
  }

  Future<OrderModel?> getOrder(String orderId) async {
    if (AppConstants.useMockBackend) {
      return mockDelay(MockDb.instance.orderById(orderId));
    }
    final map = await _fs.getDoc('${AppConstants.cOrders}/$orderId');
    return map == null ? null : OrderModel.fromMap(map, id: orderId);
  }

  /// Real-time updates for a single order (Admin Panel status changes flow
  /// straight through to the customer's screen).
  Stream<OrderModel> watchOrder(String orderId) {
    if (AppConstants.useMockBackend) {
      return MockDb.instance.orderStream
          .map((orders) => orders.where((o) => o.orderId == orderId))
          .where((matches) => matches.isNotEmpty)
          .map((matches) => matches.first);
    }
    return _fs
        .streamDoc('${AppConstants.cOrders}/$orderId')
        .where((m) => m != null)
        .map((m) => OrderModel.fromMap(m!, id: orderId));
  }

  Stream<List<OrderModel>> watchOrders(String userId) {
    if (AppConstants.useMockBackend) {
      return MockDb.instance.orderStream.map(
        (orders) => orders.where((o) => o.userId == userId).toList(),
      );
    }
    return _fs.streamList(
      AppConstants.cOrders,
      query: (q) => q
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true),
    ).map((rows) => rows.map((m) => OrderModel.fromMap(m, id: m['id'])).toList());
  }

  Future<void> cancelOrder(String orderId) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      MockDb.instance.cancelOrder(orderId);
      return;
    }
    await _fs.updateDoc('${AppConstants.cOrders}/$orderId', {
      'orderStatus': OrderStatus.cancelled.key,
      'updatedAt': _fs.serverTime,
    });
  }

  Future<void> submitPaymentReference(String orderId, String reference) async {
    if (AppConstants.useMockBackend) {
      await mockGap();
      MockDb.instance.submitPaymentReference(orderId, reference);
      return;
    }
    await _fs.updateDoc('${AppConstants.cOrders}/$orderId', {
      'paymentReference': reference,
      'paymentStatus': PaymentStatus.submitted.name,
      'updatedAt': _fs.serverTime,
    });
  }
}
