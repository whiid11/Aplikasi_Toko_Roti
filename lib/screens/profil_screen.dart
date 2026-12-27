import 'package:flutter/material.dart';
import 'package:project/state/app_state.dart';
import 'package:project/theme/app_theme.dart';
import 'package:project/utils/formatters.dart';
import 'package:project/widgets/product_image.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key, required this.onOpenOrders});

  final VoidCallback onOpenOrders;

  Future<void> _showEditProfileDialog(
    BuildContext context,
    AppState state,
  ) async {
    final user = state.currentUser;
    if (user == null) return;

    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phone);
    final addressController = TextEditingController(text: user.address);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'No. WhatsApp / HP',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Utama Pengiriman',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await state.updateProfile(
        name: nameController.text,
        phone: phoneController.text,
        address: addressController.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui')),
        );
      }
    }

    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
  }

  void _showFavoritesSheet(BuildContext context, AppState state) {
    final favorites = state.favoriteProducts;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Menu Favorit Saya (${favorites.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                ),
                const SizedBox(height: 12),
                if (favorites.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Belum ada roti favorit yang disimpan.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: favorites.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final product = favorites[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            leading: SizedBox(
                              width: 52,
                              height: 52,
                              child: ProductImage(
                                imageAsset: product.imageAsset,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            title: Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(formatRupiah(product.price)),
                            trailing: IconButton(
                              tooltip: 'Tambah ke Keranjang',
                              icon: const Icon(
                                Icons.add_shopping_cart_rounded,
                                color: AppColors.primary,
                              ),
                              onPressed: () async {
                                await state.addToCart(product: product);
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.name} ditambahkan ke keranjang',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context, AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Riwayat pesanan dan akun Anda tetap tersimpan di perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            tooltip: 'Edit Profil',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditProfileDialog(context, state),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.surfaceWarm,
                    backgroundImage: AssetImage('assets/profile.png'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.name ?? 'Pelanggan ChilzBakery',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user?.email ?? '',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (user != null && user.phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.phone,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          icon: Icons.workspace_premium_rounded,
                          value: '${user?.loyaltyPoints ?? 0}',
                          label: 'Poin Chilz',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatBox(
                          icon: Icons.receipt_long_rounded,
                          value: '${state.orders.length}',
                          label: 'Pesanan',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatBox(
                          icon: Icons.favorite_rounded,
                          value: '${state.favoriteIds.length}',
                          label: 'Favorit',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Alamat Utama',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    user != null && user.address.isNotEmpty
                        ? user.address
                        : 'Belum diatur — ketuk untuk menambahkan',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showEditProfileDialog(context, state),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.favorite_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Menu Favorit Saya',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${state.favoriteIds.length} menu tersimpan'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showFavoritesSheet(context, state),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.history_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Riwayat Pesanan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${state.orders.length} transaksi tercatat'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenOrders,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Tentang ChilzBakery',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Sweet & Delicious • Buka 07:00 - 21:00'),
                  trailing: const Icon(Icons.info_outline_rounded),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'ChilzBakery',
                      applicationVersion: '2.0.0',
                      applicationLegalese:
                          'Aplikasi pemesanan roti & pastry artisan ChilzBakery.',
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _confirmLogout(context, state),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar Akun'),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
