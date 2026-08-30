import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/parse.dart';

enum NotificationType {
  order,
  offer,
  itemRequest,
  general;

  static NotificationType from(String? v) => switch (v) {
        'order' => NotificationType.order,
        'offer' => NotificationType.offer,
        'item_request' => NotificationType.itemRequest,
        _ => NotificationType.general,
      };

  IconData get icon => switch (this) {
        NotificationType.order => Icons.local_shipping_rounded,
        NotificationType.offer => Icons.local_offer_rounded,
        NotificationType.itemRequest => Icons.help_center_rounded,
        NotificationType.general => Icons.notifications_rounded,
      };

  Color get color => switch (this) {
        NotificationType.order => AppColors.info,
        NotificationType.offer => AppColors.primary,
        NotificationType.itemRequest => AppColors.catOther,
        NotificationType.general => AppColors.navy800,
      };
}

/// In-app notification. Firestore path: `users/{uid}/notifications/{id}`
/// (mirrors the FCM payload the Admin Panel / Cloud Functions send).
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final String? orderId;
  final String? imageUrl;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.type = NotificationType.general,
    this.orderId,
    this.imageUrl,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return NotificationModel(
      id: Parse.str(map['id'], id ?? ''),
      title: Parse.str(map['title']),
      body: Parse.str(map['body']),
      type: NotificationType.from(Parse.strOrNull(map['type'])),
      orderId: Parse.strOrNull(map['orderId']),
      imageUrl: Parse.strOrNull(map['imageUrl']),
      isRead: Parse.boolean(map['isRead']),
      createdAt: Parse.dateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'orderId': orderId,
        'imageUrl': imageUrl,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        body: body,
        type: type,
        orderId: orderId,
        imageUrl: imageUrl,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );
}
