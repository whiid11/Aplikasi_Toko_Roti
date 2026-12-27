import 'package:project/models/cart_item.dart';

enum OrderStatus {
  diproses('Diproses', 'Pesanan diterima oleh dapur ChilzBakery'),
  dipanggang('Dipanggang', 'Roti sedang dipanggang hangat & dikemas'),
  siap('Siap', 'Pesanan siap diambil atau sedang diantar kurir'),
  selesai('Selesai', 'Pesanan telah diterima dengan baik');

  const OrderStatus(this.label, this.description);
  final String label;
  final String description;

  OrderStatus? get nextStatus {
    final idx = OrderStatus.values.indexOf(this);
    if (idx < OrderStatus.values.length - 1) {
      return OrderStatus.values[idx + 1];
    }
    return null;
  }
}

enum DeliveryMethod {
  pickup('Ambil di Toko', 'Gratis • Siap dalam 15-25 menit'),
  delivery('Antar ke Alamat', 'Rp 12.000 • Gratis ongkir min. Rp 100.000');

  const DeliveryMethod(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum PaymentMethod {
  qris('QRIS', 'Scan QR instan (GoPay, OVO, Dana, ShopeePay, m-Banking)'),
  transfer('Transfer Bank', 'BCA / Mandiri / BRI Virtual Account'),
  cod('Tunai / COD', 'Bayar langsung di kasir atau saat pesanan tiba');

  const PaymentMethod(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

class BakeryOrder {
  const BakeryOrder({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.deliveryMethod,
    required this.deliveryAddress,
    required this.pickupSlot,
    required this.paymentMethod,
    required this.orderNote,
    required this.status,
    required this.earnedPoints,
    this.voucherCode,
  });

  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final int subtotal;
  final int discount;
  final int deliveryFee;
  final int total;
  final String? voucherCode;
  final DeliveryMethod deliveryMethod;
  final String deliveryAddress;
  final String pickupSlot;
  final PaymentMethod paymentMethod;
  final String orderNote;
  final OrderStatus status;
  final int earnedPoints;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  BakeryOrder copyWith({OrderStatus? status}) {
    return BakeryOrder(
      id: id,
      createdAt: createdAt,
      items: items,
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      total: total,
      voucherCode: voucherCode,
      deliveryMethod: deliveryMethod,
      deliveryAddress: deliveryAddress,
      pickupSlot: pickupSlot,
      paymentMethod: paymentMethod,
      orderNote: orderNote,
      status: status ?? this.status,
      earnedPoints: earnedPoints,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'deliveryFee': deliveryFee,
      'total': total,
      'voucherCode': voucherCode,
      'deliveryMethod': deliveryMethod.name,
      'deliveryAddress': deliveryAddress,
      'pickupSlot': pickupSlot,
      'paymentMethod': paymentMethod.name,
      'orderNote': orderNote,
      'status': status.name,
      'earnedPoints': earnedPoints,
    };
  }

  factory BakeryOrder.fromJson(Map<String, dynamic> json) {
    return BakeryOrder(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toInt(),
      discount: (json['discount'] as num).toInt(),
      deliveryFee: (json['deliveryFee'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      voucherCode: json['voucherCode'] as String?,
      deliveryMethod: DeliveryMethod.values.firstWhere(
        (m) => m.name == json['deliveryMethod'],
        orElse: () => DeliveryMethod.pickup,
      ),
      deliveryAddress: (json['deliveryAddress'] as String?) ?? '',
      pickupSlot: (json['pickupSlot'] as String?) ?? 'Secepatnya',
      paymentMethod: PaymentMethod.values.firstWhere(
        (p) => p.name == json['paymentMethod'],
        orElse: () => PaymentMethod.qris,
      ),
      orderNote: (json['orderNote'] as String?) ?? '',
      status: OrderStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => OrderStatus.diproses,
      ),
      earnedPoints: (json['earnedPoints'] as num?)?.toInt() ?? 0,
    );
  }
}
