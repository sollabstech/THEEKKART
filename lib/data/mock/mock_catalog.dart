import '../models/banner_model.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// Bundled sample catalogue used while [AppConstants.useMockBackend] is true.
/// Shapes match exactly what the Firestore `categories` / `products` / `banners`
/// collections will return, so switching to live data needs no UI changes.
class MockCatalog {
  MockCatalog._();

  static String _img(String kw, int lock) =>
      'https://loremflickr.com/500/500/$kw?lock=$lock';

  static final List<CategoryModel> categories = [
    const CategoryModel(
        id: 'cat_grocery',
        name: 'Grocery',
        slug: 'grocery',
        iconKey: 'grocery',
        productCount: 8,
        sortOrder: 1),
    const CategoryModel(
        id: 'cat_food',
        name: 'Food',
        slug: 'food',
        iconKey: 'food',
        productCount: 6,
        sortOrder: 2),
    const CategoryModel(
        id: 'cat_medical',
        name: 'Medical',
        slug: 'medical',
        iconKey: 'medical',
        productCount: 6,
        sortOrder: 3),
    const CategoryModel(
        id: 'cat_fruits',
        name: 'Fruits & Vegetables',
        slug: 'fruits-vegetables',
        iconKey: 'fruits',
        productCount: 8,
        sortOrder: 4),
    const CategoryModel(
        id: 'cat_dairy',
        name: 'Dairy',
        slug: 'dairy',
        iconKey: 'dairy',
        productCount: 6,
        sortOrder: 5),
    const CategoryModel(
        id: 'cat_bakery',
        name: 'Bakery',
        slug: 'bakery',
        iconKey: 'bakery',
        productCount: 6,
        sortOrder: 6),
    const CategoryModel(
        id: 'cat_other',
        name: 'Other Shops',
        slug: 'other-shops',
        iconKey: 'other',
        productCount: 4,
        sortOrder: 7),
  ];

  static final List<BannerModel> banners = [
    const BannerModel(
      id: 'ban_1',
      imageUrl: 'https://loremflickr.com/1000/500/grocery,delivery?lock=901',
      title: 'Free delivery over ₹299',
      subtitle: 'On your first 3 orders this week',
      actionType: 'category',
      actionValue: 'cat_grocery',
      sortOrder: 1,
    ),
    const BannerModel(
      id: 'ban_2',
      imageUrl: 'https://loremflickr.com/1000/500/vegetables,fresh?lock=902',
      title: 'Farm-fresh, every morning',
      subtitle: 'Fruits & veggies picked today',
      actionType: 'category',
      actionValue: 'cat_fruits',
      sortOrder: 2,
    ),
    const BannerModel(
      id: 'ban_3',
      imageUrl: 'https://loremflickr.com/1000/500/pharmacy,medicine?lock=903',
      title: 'Medicines in a Kshan',
      subtitle: 'Upload a prescription, we handle the rest',
      actionType: 'category',
      actionValue: 'cat_medical',
      sortOrder: 3,
    ),
  ];

  static final List<ProductModel> products = _build();

  static List<ProductModel> _build() {
    final now = DateTime.now();
    final rows = <_P>[
      // ---- Grocery ----
      _P('Aashirvaad Atta', 'cat_grocery', 'Grocery', 249, 299, '5 kg',
          'wheat,flour', popular: true),
      _P('Fortune Sunflower Oil', 'cat_grocery', 'Grocery', 145, 170, '1 L',
          'cooking,oil', bestDeal: true),
      _P('Tata Salt', 'cat_grocery', 'Grocery', 28, 30, '1 kg', 'salt'),
      _P('India Gate Basmati Rice', 'cat_grocery', 'Grocery', 520, 640, '5 kg',
          'rice', featured: true),
      _P('Toor Dal', 'cat_grocery', 'Grocery', 160, 185, '1 kg', 'lentils,dal'),
      _P('Sugar', 'cat_grocery', 'Grocery', 46, 52, '1 kg', 'sugar'),
      _P('Maggi Noodles (Pack of 12)', 'cat_grocery', 'Grocery', 168, 180,
          '12 x 70 g', 'noodles', popular: true, recent: true),
      _P('Red Label Tea', 'cat_grocery', 'Grocery', 265, 290, '500 g', 'tea',
          inStock: false),

      // ---- Food ----
      _P('Veg Cheese Sandwich', 'cat_food', 'Food', 90, 110, '1 pc',
          'sandwich', popular: true),
      _P('Paneer Butter Masala', 'cat_food', 'Food', 220, 260, 'Serves 2',
          'curry,paneer', featured: true),
      _P('Masala Dosa', 'cat_food', 'Food', 80, 95, '1 plate', 'dosa'),
      _P('Chicken Biryani', 'cat_food', 'Food', 190, 230, '1 plate',
          'biryani', bestDeal: true, popular: true),
      _P('Cold Coffee', 'cat_food', 'Food', 110, 130, '350 ml', 'coffee,cold'),
      _P('Chole Bhature', 'cat_food', 'Food', 120, 140, '1 plate', 'chole',
          recent: true),

      // ---- Medical ----
      _P('Paracetamol 500 (Strip of 15)', 'cat_medical', 'Medical', 28, 32,
          '15 tablets', 'medicine,tablets'),
      _P('Digital Thermometer', 'cat_medical', 'Medical', 199, 299, '1 unit',
          'thermometer', bestDeal: true),
      _P('Hand Sanitizer', 'cat_medical', 'Medical', 85, 99, '500 ml',
          'sanitizer'),
      _P('N95 Mask (Pack of 5)', 'cat_medical', 'Medical', 150, 200, '5 pcs',
          'mask', popular: true),
      _P('Dettol Antiseptic Liquid', 'cat_medical', 'Medical', 175, 199,
          '550 ml', 'antiseptic'),
      _P('Band-Aid (Pack of 20)', 'cat_medical', 'Medical', 60, 75, '20 pcs',
          'bandage', recent: true),

      // ---- Fruits & Vegetables ----
      _P('Bananas (Robusta)', 'cat_fruits', 'Fruits & Vegetables', 48, 60,
          '1 dozen', 'banana', popular: true),
      _P('Alphonso Mangoes', 'cat_fruits', 'Fruits & Vegetables', 399, 499,
          '1 kg', 'mango', featured: true, bestDeal: true),
      _P('Tomatoes', 'cat_fruits', 'Fruits & Vegetables', 32, 40, '1 kg',
          'tomato'),
      _P('Onions', 'cat_fruits', 'Fruits & Vegetables', 38, 45, '1 kg',
          'onion'),
      _P('Baby Spinach', 'cat_fruits', 'Fruits & Vegetables', 30, 38, '250 g',
          'spinach', recent: true),
      _P('Green Capsicum', 'cat_fruits', 'Fruits & Vegetables', 44, 55, '500 g',
          'capsicum'),
      _P('Pomegranate', 'cat_fruits', 'Fruits & Vegetables', 120, 150, '2 pcs',
          'pomegranate', popular: true),
      _P('Coriander Bunch', 'cat_fruits', 'Fruits & Vegetables', 15, 20, '100 g',
          'coriander,herbs', inStock: false),

      // ---- Dairy ----
      _P('Amul Gold Milk', 'cat_dairy', 'Dairy', 34, 36, '500 ml', 'milk',
          popular: true),
      _P('Amul Butter', 'cat_dairy', 'Dairy', 58, 62, '100 g', 'butter'),
      _P('Fresh Paneer', 'cat_dairy', 'Dairy', 95, 110, '200 g', 'paneer',
          bestDeal: true),
      _P('Curd (Dahi)', 'cat_dairy', 'Dairy', 40, 45, '400 g', 'curd,yogurt'),
      _P('Cheese Slices (Pack of 10)', 'cat_dairy', 'Dairy', 130, 145, '10 pcs',
          'cheese', recent: true),
      _P('Fresh Cream', 'cat_dairy', 'Dairy', 75, 85, '250 ml', 'cream'),

      // ---- Bakery ----
      _P('Brown Bread', 'cat_bakery', 'Bakery', 45, 50, '400 g', 'bread',
          popular: true),
      _P('Butter Croissant', 'cat_bakery', 'Bakery', 60, 75, '1 pc',
          'croissant', featured: true),
      _P('Chocolate Muffin', 'cat_bakery', 'Bakery', 55, 65, '1 pc', 'muffin'),
      _P('Whole Wheat Buns (Pack of 6)', 'cat_bakery', 'Bakery', 40, 48, '6 pcs',
          'buns', recent: true),
      _P('Fresh Cream Cake (500 g)', 'cat_bakery', 'Bakery', 349, 420, '500 g',
          'cake', bestDeal: true, popular: true),
      _P('Rusk Toast', 'cat_bakery', 'Bakery', 50, 58, '300 g', 'rusk,toast'),

      // ---- Other Shops ----
      _P('Dishwash Gel', 'cat_other', 'Other Shops', 99, 120, '750 ml',
          'dishwash', bestDeal: true),
      _P('AA Batteries (Pack of 4)', 'cat_other', 'Other Shops', 80, 99, '4 pcs',
          'battery'),
      _P('Notebook (200 pages)', 'cat_other', 'Other Shops', 55, 70, '1 unit',
          'notebook', recent: true),
      _P('Phone Charging Cable', 'cat_other', 'Other Shops', 149, 249, '1 unit',
          'cable,usb', popular: true),
    ];

    return List.generate(rows.length, (i) {
      final r = rows[i];
      return ProductModel(
        id: 'prd_${i + 1}',
        name: r.name,
        description:
            '${r.name} — sourced fresh from trusted local shops near you and '
            'delivered in a Kshan. Quality checked before every dispatch.',
        price: r.price,
        mrp: r.mrp,
        unit: r.unit,
        categoryId: r.categoryId,
        categoryName: r.categoryName,
        imageUrl: _img(r.kw, 100 + i),
        images: [_img(r.kw, 100 + i), _img('${r.kw},shop', 300 + i)],
        inStock: r.inStock,
        stockQty: r.inStock ? 25 : 0,
        rating: 3.9 + (i % 11) * 0.1,
        ratingCount: 40 + i * 7,
        shopName: r.categoryName == 'Food' ? 'Sharma Family Kitchen' : null,
        isFeatured: r.featured,
        isPopular: r.popular,
        isBestDeal: r.bestDeal,
        isRecentlyAdded: r.recent,
        createdAt: now.subtract(Duration(days: r.recent ? 1 : 20 + i)),
      );
    });
  }
}

class _P {
  final String name;
  final String categoryId;
  final String categoryName;
  final double price;
  final double mrp;
  final String unit;
  final String kw;
  final bool popular;
  final bool featured;
  final bool bestDeal;
  final bool recent;
  final bool inStock;

  _P(
    this.name,
    this.categoryId,
    this.categoryName,
    this.price,
    this.mrp,
    this.unit,
    this.kw, {
    this.popular = false,
    this.featured = false,
    this.bestDeal = false,
    this.recent = false,
    this.inStock = true,
  });
}
