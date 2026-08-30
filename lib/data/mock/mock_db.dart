import 'dart:async';

import '../models/address_model.dart';
import '../models/item_request_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

/// Process-lifetime in-memory store backing the mock repositories.
///
/// It keeps orders, addresses, requests and notifications so the app behaves
/// like a real backend during a session (place an order → see it in history,
/// add an address → pick it at checkout, etc.). It also simulates the Admin
/// Panel by auto-advancing each order's status and pushing updates through a
/// broadcast stream, which powers the real-time order-tracking screen.
class MockDb {
  MockDb._();
  static final MockDb instance = MockDb._();

  UserModel? currentUser;

  final List<AddressModel> addresses = [];
  final List<OrderModel> orders = [];
  final List<ItemRequestModel> itemRequests = [];
  final List<NotificationModel> notifications = [];

  final _orderController =
      StreamController<List<OrderModel>>.broadcast();
  final Map<String, Timer> _advanceTimers = {};

  Stream<List<OrderModel>> get orderStream => _orderController.stream;

  void _emit() => _orderController.add(List.unmodifiable(orders));

  // ---------------------------------------------------------------------------
  // Seed
  // ---------------------------------------------------------------------------
  bool _seeded = false;
  void seedForUser(UserModel user) {
    currentUser = user;
    if (_seeded) return;
    _seeded = true;

    addresses.add(AddressModel(
      id: 'addr_seed_1',
      label: AddressLabel.home,
      fullAddress: '12, Rose Villa, MP Nagar Zone II',
      landmark: 'Opp. DB Mall',
      pincode: '462011',
      receiverName: user.name,
      receiverPhone: user.phone,
      isDefault: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ));

    notifications.addAll([
      NotificationModel(
        id: 'ntf_seed_1',
        title: 'Welcome to THEEKKART 👋',
        body: 'Your neighbourhood shops are now a Kshan away.',
        type: NotificationType.general,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      NotificationModel(
        id: 'ntf_seed_2',
        title: 'Free delivery unlocked',
        body: 'Enjoy free delivery on orders above ₹299 this week.',
        type: NotificationType.offer,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Orders
  // ---------------------------------------------------------------------------
  void addOrder(OrderModel order) {
    orders.insert(0, order);
    _emit();
    _scheduleAdvance(order.orderId);
    _pushOrderNotification(order, order.orderStatus);
  }

  OrderModel? orderById(String id) {
    for (final o in orders) {
      if (o.orderId == id) return o;
    }
    return null;
  }

  void _scheduleAdvance(String orderId) {
    _advanceTimers[orderId]?.cancel();
    _advanceTimers[orderId] =
        Timer.periodic(const Duration(seconds: 18), (timer) {
      final idx = orders.indexWhere((o) => o.orderId == orderId);
      if (idx == -1) {
        timer.cancel();
        return;
      }
      final current = orders[idx];
      if (current.orderStatus.isTerminal) {
        timer.cancel();
        _advanceTimers.remove(orderId);
        return;
      }
      final nextIndex = current.orderStatus.flowIndex + 1;
      if (nextIndex >= OrderStatus.flow.length) {
        timer.cancel();
        return;
      }
      final next = OrderStatus.flow[nextIndex];
      final updated = current.copyWith(
        orderStatus: next,
        paymentStatus: next == OrderStatus.delivered &&
                current.paymentMethod == PaymentMethod.cod
            ? PaymentStatus.paid
            : current.paymentStatus,
        updatedAt: DateTime.now(),
      );
      orders[idx] = updated;
      _emit();
      _pushOrderNotification(updated, next);
    });
  }

  void cancelOrder(String orderId) {
    final idx = orders.indexWhere((o) => o.orderId == orderId);
    if (idx == -1) return;
    _advanceTimers[orderId]?.cancel();
    _advanceTimers.remove(orderId);
    orders[idx] = orders[idx].copyWith(
      orderStatus: OrderStatus.cancelled,
      updatedAt: DateTime.now(),
    );
    _emit();
    _pushOrderNotification(orders[idx], OrderStatus.cancelled);
  }

  void submitPaymentReference(String orderId, String reference) {
    final idx = orders.indexWhere((o) => o.orderId == orderId);
    if (idx == -1) return;
    orders[idx] = orders[idx].copyWith(
      paymentReference: reference,
      paymentStatus: PaymentStatus.submitted,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  void _pushOrderNotification(OrderModel order, OrderStatus status) {
    const lines = {
      OrderStatus.received: 'We’ve received your order',
      OrderStatus.confirmed: 'Your order is confirmed',
      OrderStatus.preparing: 'Your order is being prepared',
      OrderStatus.outForDelivery: 'Your order is out for delivery',
      OrderStatus.delivered: 'Your order has been delivered',
      OrderStatus.cancelled: 'Your order was cancelled',
    };
    notifications.insert(
      0,
      NotificationModel(
        id: 'ntf_${DateTime.now().microsecondsSinceEpoch}',
        title: '${order.shortCode} • ${status.label}',
        body: lines[status] ?? 'Order update',
        type: NotificationType.order,
        orderId: order.orderId,
        createdAt: DateTime.now(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Item requests
  // ---------------------------------------------------------------------------
  void addItemRequest(ItemRequestModel request) =>
      itemRequests.insert(0, request);

  void dispose() {
    for (final t in _advanceTimers.values) {
      t.cancel();
    }
    _advanceTimers.clear();
    _orderController.close();
  }
}
