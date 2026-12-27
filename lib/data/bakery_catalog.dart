import 'package:project/models/product.dart';
import 'package:project/models/voucher.dart';

class BakeryCatalog {
  static const List<Product> products = [
    Product(
      id: 'butter-croissant',
      name: 'French Butter Croissant',
      category: ProductCategory.pastry,
      price: 24000,
      description:
          'Croissant renyah berlapis-lapis dibuat dari mentega Prancis premium dengan aroma harum dan tekstur lembut di dalam.',
      imageAsset: 'assets/products/butter_croissant.jpg',
      rating: 4.9,
      reviewCount: 186,
      prepMinutes: 10,
      calories: 310,
      isBestSeller: true,
      stock: 18,
      variants: [
        ProductVariant(name: 'Original Butter', additionalPrice: 0),
        ProductVariant(name: 'Almond Glaze', additionalPrice: 6000),
        ProductVariant(name: 'Dark Choco Dip', additionalPrice: 5000),
      ],
    ),
    Product(
      id: 'roti-coklat-lumer',
      name: 'Brioche Coklat Lumer',
      category: ProductCategory.rotiManis,
      price: 18000,
      description:
          'Roti brioche super empuk berisi lelehan dark chocolate Belgian 60% yang lumer saat hangat. Cocok untuk sarapan dan teman ngopi.',
      imageAsset: 'assets/products/roti_coklat_lumer.jpg',
      rating: 4.8,
      reviewCount: 240,
      prepMinutes: 8,
      calories: 285,
      isBestSeller: true,
      stock: 24,
      variants: [
        ProductVariant(name: 'Single Isi Coklat', additionalPrice: 0),
        ProductVariant(name: 'Extra Lumer + Choco Chips', additionalPrice: 4000),
        ProductVariant(name: 'Isi Coklat Keju', additionalPrice: 5000),
      ],
    ),
    Product(
      id: 'cinnamon-roll',
      name: 'Cinnamon Roll Cream Cheese',
      category: ProductCategory.rotiManis,
      price: 26000,
      description:
          'Gulungan roti kayu manis harum gula palem, disiram frosting cream cheese lembut yang manis dan sedikit gurih.',
      imageAsset: 'assets/products/cinnamon_roll.jpg',
      rating: 4.9,
      reviewCount: 152,
      prepMinutes: 12,
      calories: 360,
      isBestSeller: true,
      stock: 15,
      variants: [
        ProductVariant(name: 'Cream Cheese Glaze', additionalPrice: 0),
        ProductVariant(name: 'Salted Caramel Pecan', additionalPrice: 6000),
        ProductVariant(name: 'Extra Cinnamon Sugar', additionalPrice: 2000),
      ],
    ),
    Product(
      id: 'country-sourdough',
      name: 'Country Sourdough Loaf',
      category: ProductCategory.artisan,
      price: 42000,
      description:
          'Roti artisan fermentasi alami 24 jam tanpa pengawet. Kulit renyah keemasan dengan remah lembut dan aroma khas sourdough.',
      imageAsset: 'illustration:sourdough',
      rating: 4.8,
      reviewCount: 94,
      prepMinutes: 15,
      calories: 480,
      isNew: true,
      stock: 10,
      variants: [
        ProductVariant(name: 'Utuh (Whole Loaf)', additionalPrice: 0),
        ProductVariant(name: 'Potong Tebal (Sliced)', additionalPrice: 0),
        ProductVariant(name: 'Tambah Garlic Herb Butter', additionalPrice: 8000),
      ],
    ),
    Product(
      id: 'choco-tiramisu',
      name: 'Espresso Tiramisu Slice',
      category: ProductCategory.cake,
      price: 35000,
      description:
          'Kue lapis ladyfinger yang direndam espresso house-blend dengan krim mascarpone lembut dan taburan bubuk kakao premium.',
      imageAsset: 'illustration:tiramisu',
      rating: 4.9,
      reviewCount: 128,
      prepMinutes: 5,
      calories: 340,
      isBestSeller: true,
      stock: 12,
      variants: [
        ProductVariant(name: 'Reguler Slice', additionalPrice: 0),
        ProductVariant(name: 'Box Isi 2 Slice', additionalPrice: 31000),
      ],
    ),
    Product(
      id: 'caramel-latte',
      name: 'Caramel Gula Aren Latte',
      category: ProductCategory.minuman,
      price: 25000,
      description:
          'Perpaduan espresso arabika segar, susu creamy, dan saus karamel gula aren organik — pasangan paling pas untuk roti ChilzBakery.',
      imageAsset: 'illustration:latte',
      rating: 4.7,
      reviewCount: 110,
      prepMinutes: 6,
      calories: 195,
      stock: 30,
      variants: [
        ProductVariant(name: 'Iced Regular', additionalPrice: 0),
        ProductVariant(name: 'Hot Regular', additionalPrice: 0),
        ProductVariant(name: 'Oat Milk Upgrade', additionalPrice: 7000),
      ],
    ),
    Product(
      id: 'cheese-danish',
      name: 'Golden Cheese Danish',
      category: ProductCategory.pastry,
      price: 22000,
      description:
          'Pastry flaky renyah dengan isian krim keju lembut dan parutan cheddar panggang keemasan di atasnya.',
      imageAsset: 'illustration:danish',
      rating: 4.8,
      reviewCount: 79,
      prepMinutes: 10,
      calories: 325,
      isNew: true,
      stock: 16,
      variants: [
        ProductVariant(name: 'Original Cheese', additionalPrice: 0),
        ProductVariant(name: 'Blueberry Cream Cheese', additionalPrice: 5000),
      ],
    ),
    Product(
      id: 'matcha-swiss-roll',
      name: 'Kyoto Matcha Roll Cake',
      category: ProductCategory.cake,
      price: 32000,
      description:
          'Bolu gulung lembut beraroma matcha Uji Jepang dengan isian whipped cream ringan dan taburan kacang merah manis.',
      imageAsset: 'illustration:matcha',
      rating: 4.8,
      reviewCount: 64,
      prepMinutes: 5,
      calories: 290,
      isNew: true,
      stock: 14,
      variants: [
        ProductVariant(name: 'Per Slice', additionalPrice: 0),
        ProductVariant(name: 'Half Roll (4 Slice)', additionalPrice: 82000),
      ],
    ),
  ];

  static const List<Voucher> vouchers = [
    Voucher(
      code: 'MANISPAGI',
      title: 'Potongan Rp 8.000',
      description: 'Min. belanja Rp 30.000 untuk semua menu roti & minuman',
      minPurchase: 30000,
      flatDiscount: 8000,
    ),
    Voucher(
      code: 'CHILZ10',
      title: 'Diskon 10% (Maks. Rp 20.000)',
      description: 'Min. belanja Rp 50.000 untuk pelanggan setia ChilzBakery',
      minPurchase: 50000,
      percentDiscount: 10,
      maxDiscount: 20000,
    ),
    Voucher(
      code: 'ROTIHEMAT',
      title: 'Potongan Rp 15.000',
      description: 'Min. belanja Rp 75.000, cocok untuk pesan rame-rame',
      minPurchase: 75000,
      flatDiscount: 15000,
    ),
  ];

  static Product? findById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  static Voucher? findVoucher(String code) {
    final normalized = code.trim().toUpperCase();
    for (final voucher in vouchers) {
      if (voucher.code == normalized) return voucher;
    }
    return null;
  }
}
