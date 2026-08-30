import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/parse.dart';

/// Shop category. Firestore path: `categories/{id}`.
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String iconKey; // maps to an icon in [icon]
  final String? imageUrl;
  final int productCount;
  final int sortOrder;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.iconKey = 'other',
    this.imageUrl,
    this.productCount = 0,
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return CategoryModel(
      id: Parse.str(map['id'], id ?? ''),
      name: Parse.str(map['name']),
      slug: Parse.str(map['slug'], Parse.str(map['name']).toLowerCase()),
      iconKey: Parse.str(map['iconKey'], 'other'),
      imageUrl: Parse.strOrNull(map['imageUrl']),
      productCount: Parse.integer(map['productCount']),
      sortOrder: Parse.integer(map['sortOrder']),
      isActive: Parse.boolean(map['isActive'], true),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'slug': slug,
        'iconKey': iconKey,
        'imageUrl': imageUrl,
        'productCount': productCount,
        'sortOrder': sortOrder,
        'isActive': isActive,
      };

  IconData get icon => _icons[iconKey] ?? Icons.storefront_rounded;
  Color get color => _colors[iconKey] ?? AppColors.catOther;

  static const Map<String, IconData> _icons = {
    'grocery': Icons.local_grocery_store_rounded,
    'food': Icons.restaurant_rounded,
    'medical': Icons.medical_services_rounded,
    'fruits': Icons.eco_rounded,
    'dairy': Icons.egg_alt_rounded,
    'bakery': Icons.bakery_dining_rounded,
    'other': Icons.storefront_rounded,
  };

  static const Map<String, Color> _colors = {
    'grocery': AppColors.catGrocery,
    'food': AppColors.catFood,
    'medical': AppColors.catMedical,
    'fruits': AppColors.catFruits,
    'dairy': AppColors.catDairy,
    'bakery': AppColors.catBakery,
    'other': AppColors.catOther,
  };
}
