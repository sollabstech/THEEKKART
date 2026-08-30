import '../../core/utils/parse.dart';

/// Product sold by a local shop. Firestore path: `products/{id}`.
class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double mrp; // list price; used for the strike-through / discount
  final String unit; // e.g. "500 g", "1 L", "6 pcs"
  final String categoryId;
  final String categoryName;
  final String? imageUrl;
  final List<String> images;
  final bool inStock;
  final int stockQty;
  final double rating;
  final int ratingCount;
  final String? shopName;
  final bool isFeatured;
  final bool isPopular;
  final bool isBestDeal;
  final bool isRecentlyAdded;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    double? mrp,
    this.unit = '',
    this.categoryId = '',
    this.categoryName = '',
    this.imageUrl,
    this.images = const [],
    this.inStock = true,
    this.stockQty = 0,
    this.rating = 0,
    this.ratingCount = 0,
    this.shopName,
    this.isFeatured = false,
    this.isPopular = false,
    this.isBestDeal = false,
    this.isRecentlyAdded = false,
    required this.createdAt,
  }) : mrp = mrp ?? price;

  bool get hasDiscount => mrp > price;
  int get discountPercent =>
      hasDiscount ? (((mrp - price) / mrp) * 100).round() : 0;
  double get savings => hasDiscount ? mrp - price : 0;

  List<String> get gallery {
    final all = <String>[
      if (imageUrl != null && imageUrl!.isNotEmpty) imageUrl!,
      ...images,
    ];
    return all.isEmpty ? const [] : all.toSet().toList();
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ProductModel(
      id: Parse.str(map['id'], id ?? ''),
      name: Parse.str(map['name']),
      description: Parse.str(map['description']),
      price: Parse.decimal(map['price']),
      mrp: Parse.decimal(map['mrp'], Parse.decimal(map['price'])),
      unit: Parse.str(map['unit']),
      categoryId: Parse.str(map['categoryId']),
      categoryName: Parse.str(map['categoryName']),
      imageUrl: Parse.strOrNull(map['imageUrl']),
      images: Parse.stringList(map['images']),
      inStock: Parse.boolean(map['inStock'], true),
      stockQty: Parse.integer(map['stockQty']),
      rating: Parse.decimal(map['rating']),
      ratingCount: Parse.integer(map['ratingCount']),
      shopName: Parse.strOrNull(map['shopName']),
      isFeatured: Parse.boolean(map['isFeatured']),
      isPopular: Parse.boolean(map['isPopular']),
      isBestDeal: Parse.boolean(map['isBestDeal']),
      isRecentlyAdded: Parse.boolean(map['isRecentlyAdded']),
      createdAt: Parse.dateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'mrp': mrp,
        'unit': unit,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'imageUrl': imageUrl,
        'images': images,
        'inStock': inStock,
        'stockQty': stockQty,
        'rating': rating,
        'ratingCount': ratingCount,
        'shopName': shopName,
        'isFeatured': isFeatured,
        'isPopular': isPopular,
        'isBestDeal': isBestDeal,
        'isRecentlyAdded': isRecentlyAdded,
        'createdAt': createdAt.toIso8601String(),
      };

  ProductModel copyWith({bool? inStock, int? stockQty, double? price}) {
    return ProductModel(
      id: id,
      name: name,
      description: description,
      price: price ?? this.price,
      mrp: mrp,
      unit: unit,
      categoryId: categoryId,
      categoryName: categoryName,
      imageUrl: imageUrl,
      images: images,
      inStock: inStock ?? this.inStock,
      stockQty: stockQty ?? this.stockQty,
      rating: rating,
      ratingCount: ratingCount,
      shopName: shopName,
      isFeatured: isFeatured,
      isPopular: isPopular,
      isBestDeal: isBestDeal,
      isRecentlyAdded: isRecentlyAdded,
      createdAt: createdAt,
    );
  }
}
