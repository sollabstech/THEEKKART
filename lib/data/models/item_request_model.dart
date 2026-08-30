import '../../core/utils/parse.dart';

enum ItemRequestStatus {
  pending,
  reviewing,
  available,
  declined;

  static ItemRequestStatus from(String? v) =>
      ItemRequestStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => ItemRequestStatus.pending,
      );

  String get label => switch (this) {
        ItemRequestStatus.pending => 'Pending',
        ItemRequestStatus.reviewing => 'Being reviewed',
        ItemRequestStatus.available => 'Now available',
        ItemRequestStatus.declined => 'Not available',
      };
}

/// "Ask THEEKKART" request for an unlisted product.
/// Firestore path: `item_requests/{requestId}`.
class ItemRequestModel {
  final String requestId;
  final String userId;
  final String customerName;
  final String customerPhone;
  final String title;
  final String description;
  final String? imageUrl;
  final ItemRequestStatus status;
  final DateTime createdAt;

  const ItemRequestModel({
    required this.requestId,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.title,
    this.description = '',
    this.imageUrl,
    this.status = ItemRequestStatus.pending,
    required this.createdAt,
  });

  factory ItemRequestModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ItemRequestModel(
      requestId: Parse.str(map['requestId'], id ?? ''),
      userId: Parse.str(map['userId']),
      customerName: Parse.str(map['customerName']),
      customerPhone: Parse.str(map['customerPhone']),
      title: Parse.str(map['title']),
      description: Parse.str(map['description']),
      imageUrl: Parse.strOrNull(map['imageUrl']),
      status: ItemRequestStatus.from(Parse.strOrNull(map['status'])),
      createdAt: Parse.dateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'requestId': requestId,
        'userId': userId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };
}
