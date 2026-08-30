import '../../core/utils/parse.dart';
import 'product_model.dart';

/// A single line in the cart. Persisted locally (get_storage) and rebuilt
/// into an order payload at checkout.
class CartItem {
  final String productId;
  final String name;
  final String? imageUrl;
  final String unit;
  final double price;
  final double mrp;
  final int quantity;
  final bool inStock;

  const CartItem({
    required this.productId,
    required this.name,
    this.imageUrl,
    this.unit = '',
    required this.price,
    double? mrp,
    this.quantity = 1,
    this.inStock = true,
  }) : mrp = mrp ?? price;

  double get lineTotal => price * quantity;
  double get lineMrpTotal => mrp * quantity;
  double get lineSavings => (mrp - price) * quantity;

  factory CartItem.fromProduct(ProductModel p, {int quantity = 1}) => CartItem(
        productId: p.id,
        name: p.name,
        imageUrl: p.imageUrl,
        unit: p.unit,
        price: p.price,
        mrp: p.mrp,
        quantity: quantity,
        inStock: p.inStock,
      );

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        productId: Parse.str(map['productId']),
        name: Parse.str(map['name']),
        imageUrl: Parse.strOrNull(map['imageUrl']),
        unit: Parse.str(map['unit']),
        price: Parse.decimal(map['price']),
        mrp: Parse.decimal(map['mrp'], Parse.decimal(map['price'])),
        quantity: Parse.integer(map['quantity'], 1),
        inStock: Parse.boolean(map['inStock'], true),
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'unit': unit,
        'price': price,
        'mrp': mrp,
        'quantity': quantity,
        'inStock': inStock,
      };

  CartItem copyWith({int? quantity, bool? inStock}) => CartItem(
        productId: productId,
        name: name,
        imageUrl: imageUrl,
        unit: unit,
        price: price,
        mrp: mrp,
        quantity: quantity ?? this.quantity,
        inStock: inStock ?? this.inStock,
      );
}
