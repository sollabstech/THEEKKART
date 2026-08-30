import '../../core/utils/parse.dart';

/// Promotional banner shown in the Home carousel. Firestore path: `banners/{id}`.
class BannerModel {
  final String id;
  final String? imageUrl;
  final String title;
  final String subtitle;
  final String actionType; // 'category' | 'product' | 'url' | 'none'
  final String actionValue;
  final int sortOrder;
  final bool isActive;

  const BannerModel({
    required this.id,
    this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.actionType = 'none',
    this.actionValue = '',
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory BannerModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return BannerModel(
      id: Parse.str(map['id'], id ?? ''),
      imageUrl: Parse.strOrNull(map['imageUrl']),
      title: Parse.str(map['title']),
      subtitle: Parse.str(map['subtitle']),
      actionType: Parse.str(map['actionType'], 'none'),
      actionValue: Parse.str(map['actionValue']),
      sortOrder: Parse.integer(map['sortOrder']),
      isActive: Parse.boolean(map['isActive'], true),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'imageUrl': imageUrl,
        'title': title,
        'subtitle': subtitle,
        'actionType': actionType,
        'actionValue': actionValue,
        'sortOrder': sortOrder,
        'isActive': isActive,
      };
}
