import 'package:flutter/material.dart';
import 'package:project/models/order.dart';
import 'package:project/screens/order_success_screen.dart';
import 'package:project/state/app_state.dart';
import 'package:project/theme/app_theme.dart';
import 'package:project/utils/formatters.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();

  DeliveryMethod _deliveryMethod = DeliveryMethod.pickup;
  PaymentMethod _paymentMethod = PaymentMethod.qris;
  String _pickupSlot = 'Secepatnya (15-25 mnt)';
  bool _initialized = false;
  bool _isPlacingOrder = false;

  static const _pickupSlots = [
    'Secepatnya (15-25 mnt)',
    '1 Jam Lagi',
    'Sore (16:00)',
    'Malam (19:00)',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = AppStateScope.of(context).currentUser;
      _addressController.text = user?.address ?? '';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (_deliveryMethod == DeliveryMethod.delivery &&
        !_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isPlacingOrder = true);

    final state = AppStateScope.of(context);
    final order = await state.placeOrder(
      deliveryMethod: _deliveryMethod,
      deliveryAddress: _deliveryMethod == DeliveryMethod.delivery
          ? _addressController.text
          : 'Outlet ChilzBakery Utama',
      pickupSlot: _pickupSlot,
      paymentMethod: _paymentMethod,
      orderNote: _noteController.text,
    );

    if (!mounted) return;
    final goToOrders = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(order: order),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, goToOrders ?? true);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final deliveryFee = state.calculateDeliveryFee(_deliveryMethod);
    final total = state.calculateTotal(_deliveryMethod);
    final earnedPoints = (total / 10000).floor();
    final remainingForFreeDelivery =
        AppState.freeDeliveryThreshold - state.cartSubtotal;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Pesanan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _SectionTitle('Metode Pengambilan'),
            const SizedBox(height: 8),
            ...DeliveryMethod.values.map((method) {
              final selected = _deliveryMethod == method;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 1.8 : 0.8,
                  ),
                ),
                child: ListTile(
                  onTap: () => setState(() => _deliveryMethod = method),
                  leading: Icon(
                    method == DeliveryMethod.pickup
                        ? Icons.storefront_rounded
                        : Icons.delivery_dining_rounded,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    method.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(method.subtitle),
                  trailing: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            if (_deliveryMethod == DeliveryMethod.pickup) ...[
              _SectionTitle('Waktu Pengambilan'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _pickupSlots.map((slot) {
                  final selected = _pickupSlot == slot;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _pickupSlot = slot),
                  );
                }).toList(),
              ),
            ] else ...[
              _SectionTitle('Alamat Pengiriman'),
              const SizedBox(height: 8),
              if (remainingForFreeDelivery > 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Tambah belanja ${formatRupiah(remainingForFreeDelivery)} lagi untuk GRATIS ongkir!',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Masukkan alamat lengkap, patokan, RT/RW...',
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                  ),
                ),
                validator: (value) {
                  if (_deliveryMethod == DeliveryMethod.delivery &&
                      (value == null || value.trim().length < 8)) {
                    return 'Masukkan alamat pengiriman yang jelas';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 20),
            _SectionTitle('Metode Pembayaran'),
            const SizedBox(height: 8),
            ...PaymentMethod.values.map((method) {
              final selected = _paymentMethod == method;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 1.8 : 0.8,
                  ),
                ),
                child: ListTile(
                  onTap: () => setState(() => _paymentMethod = method),
                  leading: Icon(
                    method == PaymentMethod.qris
                        ? Icons.qr_code_2_rounded
                        : method == PaymentMethod.transfer
                            ? Icons.account_balance_rounded
                            : Icons.payments_outlined,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    method.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(method.subtitle),
                  trailing: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            _SectionTitle('Catatan Pesanan (Opsional)'),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Contoh: Bungkus terpisah, tambah sendok/tisu...',
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Pembayaran',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _CostRow(
                      label: 'Subtotal (${state.cartItemCount} item)',
                      value: formatRupiah(state.cartSubtotal),
                    ),
                    if (state.voucherDiscount > 0) ...[
                      const SizedBox(height: 6),
                      _CostRow(
                        label: 'Diskon (${state.appliedVoucher?.code ?? ''})',
                        value: '-${formatRupiah(state.voucherDiscount)}',
                        valueColor: AppColors.success,
                      ),
                    ],
                    const SizedBox(height: 6),
                    _CostRow(
                      label: 'Ongkos Kirim',
                      value: deliveryFee == 0
                          ? 'Gratis'
                          : formatRupiah(deliveryFee),
                      valueColor: deliveryFee == 0 ? AppColors.success : null,
                    ),
                    const Divider(height: 20),
                    _CostRow(
                      label: 'Total Bayar',
                      value: formatRupiah(total),
                      isBold: true,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Anda akan mendapat +$earnedPoints poin ChilzBakery',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: ElevatedButton.icon(
            onPressed: _isPlacingOrder ? null : _submitOrder,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: Text('Buat Pesanan • ${formatRupiah(total)}'),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
    );
  }
}

class _CostRow extends StatelessWidget {
  const _CostRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: (isBold ? textTheme.titleSmall : textTheme.bodyMedium)
              ?.copyWith(
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? AppColors.primaryDark : AppColors.textSecondary,
              ),
        ),
        Text(
          value,
          style: (isBold ? textTheme.titleMedium : textTheme.bodyMedium)
              ?.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor ??
                    (isBold ? AppColors.primary : AppColors.textPrimary),
              ),
        ),
      ],
    );
  }
}
