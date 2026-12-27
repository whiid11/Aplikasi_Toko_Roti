import 'package:flutter/material.dart';
import 'package:project/models/order.dart';
import 'package:project/state/app_state.dart';
import 'package:project/theme/app_theme.dart';
import 'package:project/utils/formatters.dart';
import 'package:project/widgets/empty_state.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.onBrowseMenu,
    required this.onOpenCart,
  });

  final VoidCallback onBrowseMenu;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final orders = state.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              subtitle:
                  'Semua pesanan yang kamu buat akan tercatat di sini lengkap dengan pelacakan statusnya.',
              actionLabel: 'Pesan Roti Sekarang',
              onAction: onBrowseMenu,
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderCard(
                  order: order,
                  onAdvanceStatus: order.status.nextStatus != null
                      ? () => state.advanceOrderStatus(order.id)
                      : null,
                  onReorder: () async {
                    await state.reorder(order);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item pesanan ditambahkan ke keranjang'),
                      ),
                    );
                    onOpenCart();
                  },
                );
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onAdvanceStatus,
    required this.onReorder,
  });

  final BakeryOrder order;
  final VoidCallback? onAdvanceStatus;
  final VoidCallback onReorder;

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.diproses:
        return AppColors.warning;
      case OrderStatus.dipanggang:
        return AppColors.primary;
      case OrderStatus.siap:
        return const Color(0xFF1565C0);
      case OrderStatus.selesai:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = _statusColor(order.status);
    final currentStep = OrderStatus.values.indexOf(order.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.id,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Text(
                        formatDateTime(order.createdAt),
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(OrderStatus.values.length, (i) {
                final reached = i <= currentStep;
                final s = OrderStatus.values[i];
                return Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (i > 0)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: reached
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: reached ? AppColors.primary : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: reached
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: 2,
                              ),
                            ),
                            child: reached
                                ? const Icon(
                                    Icons.check,
                                    size: 11,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          if (i < OrderStatus.values.length - 1)
                            Expanded(
                              child: Container(
                                height: 3,
                                color: i < currentStep
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.label,
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight:
                              reached ? FontWeight.w700 : FontWeight.w500,
                          color: reached
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            Text(
              order.status.description,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Divider(height: 22),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text(
                      '${item.quantity}x ',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${item.productName} (${item.variantName})',
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      formatRupiah(item.subtotal),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  order.deliveryMethod == DeliveryMethod.pickup
                      ? Icons.storefront_outlined
                      : Icons.delivery_dining_outlined,
                  size: 15,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.deliveryMethod == DeliveryMethod.pickup
                        ? 'Pickup • ${order.pickupSlot} • ${order.paymentMethod.label}'
                        : 'Delivery • ${order.deliveryAddress} • ${order.paymentMethod.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            if (order.orderNote.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Catatan: ${order.orderNote}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const Divider(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total (${order.totalItems} item)',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      formatRupiah(order.total),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onAdvanceStatus != null)
                      TextButton(
                        onPressed: onAdvanceStatus,
                        child: Text(
                          'Ke ${order.status.nextStatus!.label}',
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: onReorder,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 16),
                      label: const Text('Pesan Lagi'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
