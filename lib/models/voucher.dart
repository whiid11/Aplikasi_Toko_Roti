class Voucher {
  const Voucher({
    required this.code,
    required this.title,
    required this.description,
    required this.minPurchase,
    this.flatDiscount = 0,
    this.percentDiscount = 0,
    this.maxDiscount,
  });

  final String code;
  final String title;
  final String description;
  final int minPurchase;
  final int flatDiscount;
  final int percentDiscount;
  final int? maxDiscount;

  int calculateDiscount(int subtotal) {
    if (subtotal < minPurchase) return 0;
    if (percentDiscount > 0) {
      final raw = (subtotal * percentDiscount / 100).round();
      if (maxDiscount != null && raw > maxDiscount!) {
        return maxDiscount!;
      }
      return raw;
    }
    return flatDiscount > subtotal ? subtotal : flatDiscount;
  }
}
