import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/parse.dart';
import 'cart_model.dart';

enum OrderStatus {
  received,
  confirmed,
  preparing,
  outForDelivery,
  delivered,
  cancelled;

  static OrderStatus from(String? v) {
    switch (v) {
      case 'received':
        return OrderStatus.received;
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'preparing':
        return OrderStatus.preparing;
      case 'out_for_delivery':
        return OrderStatus.outForDelivery;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.received;
    }
  }

  String get key => switch (this) {
        OrderStatus.received => 'received',
        OrderStatus.confirmed => 'confirmed',
        OrderStatus.preparing => 'preparing',
        OrderStatus.outForDelivery => 'out_for_delivery',
        OrderStatus.delivered => 'delivered',
        OrderStatus.cancelled => 'cancelled',
      };

  String get label => switch (this) {
        OrderStatus.received => 'Received',
        OrderStatus.confirmed => 'Confirmed',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.outForDelivery => 'Out for Delivery',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        OrderStatus.received => AppColors.statusReceived,
        OrderStatus.confirmed => AppColors.statusConfirmed,
        OrderStatus.preparing => AppColors.statusPreparing,
        OrderStatus.outForDelivery => AppColors.statusOutForDelivery,
        OrderStatus.delivered => AppColors.statusDelivered,
        OrderStatus.cancelled => AppColors.statusCancelled,
      };

  IconData get icon => switch (this) {
        OrderStatus.received => Icons.receipt_long_rounded,
        OrderStatus.confirmed => Icons.verified_rounded,
        OrderStatus.preparing => Icons.soup_kitchen_rounded,
        OrderStatus.outForDelivery => Icons.delivery_dining_rounded,
        OrderStatus.delivered => Icons.check_circle_rounded,
        OrderStatus.cancelled => Icons.cancel_rounded,
      };

  bool get isTerminal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;

  /// The happy-path progression shown in the tracking widget.
  static const List<OrderStatus> flow = [
    OrderStatus.received,
    OrderStatus.confirmed,
    OrderStatus.preparing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  int get flowIndex => flow.indexOf(this);
}

enum PaymentMethod {
  cod,
  upi;

  static PaymentMethod from(String? v) =>
      v == 'upi' ? PaymentMethod.upi : PaymentMethod.cod;

  String get key => this == PaymentMethod.upi ? 'upi' : 'cod';
  String get label =>
      this == PaymentMethod.upi ? 'UPI / Manual Payment' : 'Cash on Delivery';
  String get shortLabel => this == PaymentMethod.upi ? 'UPI' : 'COD';
}

enum PaymentStatus {
  pending,
  submitted, // customer entered a UPI reference; admin will verify
  paid,
  failed;

  static PaymentStatus from(String? v) => PaymentStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => PaymentStatus.pending,
      );

  String get label => switch (this) {
        PaymentStatus.pending => 'Payment pending',
        PaymentStatus.submitted => 'Awaiting verification',
        PaymentStatus.paid => 'Paid',
        PaymentStatus.failed => 'Payment failed',
      };

  Color get color => switch (this) {
        PaymentStatus.pending => AppColors.warning,
        PaymentStatus.submitted => AppColors.info,
        PaymentStatus.paid => AppColors.success,
        PaymentStatus.failed => AppColors.error,
      };
}

class OrderItem {
  final String productId;
  final String name;
  final String? imageUrl;
  final String unit;
  final double price;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.name,
    this.imageUrl,
    this.unit = '',
    required this.price,
    required this.quantity,
  });

  double get lineTotal => price * quantity;

  factory OrderItem.fromCartItem(CartItem c) => OrderItem(
        productId: c.productId,
        name: c.name,
        imageUrl: c.imageUrl,
        unit: c.unit,
        price: c.price,
        quantity: c.quantity,
      );

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        productId: Parse.str(map['productId']),
        name: Parse.str(map['name']),
        imageUrl: Parse.strOrNull(map['imageUrl']),
        unit: Parse.str(map['unit']),
        price: Parse.decimal(map['price']),
        quantity: Parse.integer(map['quantity'], 1),
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'unit': unit,
        'price': price,
        'quantity': quantity,
      };
}

/// Customer order. Firestore path: `orders/{orderId}`.
class OrderModel {
  final String orderId;
  final String userId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String? landmark;
  final String pincode;
  final String? deliveryInstructions;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryCharge;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? paymentReference;
  final OrderStatus orderStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.orderId,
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
    required this.totalAmount,
    this.paymentMethod = PaymentMethod.cod,
    this.paymentStatus = PaymentStatus.pending,
    this.paymentReference,
    this.orderStatus = OrderStatus.received,
    required this.createdAt,
    required this.updatedAt,
  });

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  double get totalSavings => 0; // reserved for future promo support

  /// Short human code shown in the UI, e.g. `TK-3F9A2C`.
  String get shortCode {
    final raw = orderId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final tail = raw.length <= 6 ? raw : raw.substring(raw.length - 6);
    return 'TK-$tail';
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return OrderModel(
      orderId: Parse.str(map['orderId'], id ?? ''),
      userId: Parse.str(map['userId']),
      customerName: Parse.str(map['customerName']),
      customerPhone: Parse.str(map['customerPhone']),
      deliveryAddress: Parse.str(map['deliveryAddress']),
      landmark: Parse.strOrNull(map['landmark']),
      pincode: Parse.str(map['pincode']),
      deliveryInstructions: Parse.strOrNull(map['deliveryInstructions']),
      items: Parse.mapList(map['items']).map(OrderItem.fromMap).toList(),
      subtotal: Parse.decimal(map['subtotal']),
      deliveryCharge: Parse.decimal(map['deliveryCharge']),
      totalAmount: Parse.decimal(map['totalAmount']),
      paymentMethod: PaymentMethod.from(Parse.strOrNull(map['paymentMethod'])),
      paymentStatus: PaymentStatus.from(Parse.strOrNull(map['paymentStatus'])),
      paymentReference: Parse.strOrNull(map['paymentReference']),
      orderStatus: OrderStatus.from(Parse.strOrNull(map['orderStatus'])),
      createdAt: Parse.dateTime(map['createdAt']),
      updatedAt: Parse.dateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'orderId': orderId,
        'userId': userId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'deliveryAddress': deliveryAddress,
        'landmark': landmark,
        'pincode': pincode,
        'deliveryInstructions': deliveryInstructions,
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'deliveryCharge': deliveryCharge,
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod.key,
        'paymentStatus': paymentStatus.name,
        'paymentReference': paymentReference,
        'orderStatus': orderStatus.key,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  OrderModel copyWith({
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    String? paymentReference,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      orderId: orderId,
      userId: userId,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      landmark: landmark,
      pincode: pincode,
      deliveryInstructions: deliveryInstructions,
      items: items,
      subtotal: subtotal,
      deliveryCharge: deliveryCharge,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: paymentReference ?? this.paymentReference,
      orderStatus: orderStatus ?? this.orderStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
