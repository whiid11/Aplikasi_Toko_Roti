class CartItem {
  const CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.imageAsset,
    required this.unitPrice,
    required this.variantName,
    required this.variantPrice,
    required this.quantity,
    this.note = '',
  });

  final String id;
  final String productId;
  final String productName;
  final String imageAsset;
  final int unitPrice;
  final String variantName;
  final int variantPrice;
  final int quantity;
  final String note;

  int get effectiveUnitPrice => unitPrice + variantPrice;
  int get subtotal => effectiveUnitPrice * quantity;

  CartItem copyWith({int? quantity, String? note}) {
    return CartItem(
      id: id,
      productId: productId,
      productName: productName,
      imageAsset: imageAsset,
      unitPrice: unitPrice,
      variantName: variantName,
      variantPrice: variantPrice,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'imageAsset': imageAsset,
      'unitPrice': unitPrice,
      'variantName': variantName,
      'variantPrice': variantPrice,
      'quantity': quantity,
      'note': note,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      imageAsset: json['imageAsset'] as String,
      unitPrice: (json['unitPrice'] as num).toInt(),
      variantName: json['variantName'] as String,
      variantPrice: (json['variantPrice'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
      note: (json['note'] as String?) ?? '',
    );
  }
}
