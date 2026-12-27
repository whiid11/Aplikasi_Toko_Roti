enum ProductCategory {
  semua('Semua'),
  rotiManis('Roti Manis'),
  pastry('Pastry'),
  artisan('Artisan'),
  cake('Cake'),
  minuman('Minuman');

  const ProductCategory(this.label);
  final String label;
}

class ProductVariant {
  const ProductVariant({required this.name, this.additionalPrice = 0});

  final String name;
  final int additionalPrice;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.imageAsset,
    required this.rating,
    required this.reviewCount,
    required this.prepMinutes,
    required this.calories,
    required this.variants,
    this.isBestSeller = false,
    this.isNew = false,
    this.stock = 20,
  });

  final String id;
  final String name;
  final ProductCategory category;
  final int price;
  final String description;
  final String imageAsset;
  final double rating;
  final int reviewCount;
  final int prepMinutes;
  final int calories;
  final List<ProductVariant> variants;
  final bool isBestSeller;
  final bool isNew;
  final int stock;
}
