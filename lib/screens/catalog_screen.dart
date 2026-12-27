import 'package:flutter/material.dart';
import 'package:project/models/product.dart';
import 'package:project/screens/product_detail_screen.dart';
import 'package:project/state/app_state.dart';
import 'package:project/theme/app_theme.dart';
import 'package:project/utils/formatters.dart';
import 'package:project/widgets/empty_state.dart';
import 'package:project/widgets/product_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.onOpenCart});

  final VoidCallback onOpenCart;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  ProductCategory _selectedCategory = ProductCategory.semua;
  bool _favoritesOnly = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filteredProducts(AppState state) {
    return state.products.where((product) {
      if (_selectedCategory != ProductCategory.semua &&
          product.category != _selectedCategory) {
        return false;
      }
      if (_favoritesOnly && !state.isFavorite(product.id)) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final matchesName = product.name.toLowerCase().contains(q);
        final matchesDesc = product.description.toLowerCase().contains(q);
        final matchesCat = product.category.label.toLowerCase().contains(q);
        if (!matchesName && !matchesDesc && !matchesCat) return false;
      }
      return true;
    }).toList();
  }

  void _openProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          onOpenCart: widget.onOpenCart,
        ),
      ),
    );
  }

  Future<void> _quickAdd(Product product) async {
    final state = AppStateScope.of(context);
    await state.addToCart(product: product);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} ditambahkan ke keranjang'),
          action: SnackBarAction(
            label: 'Lihat',
            textColor: AppColors.accent,
            onPressed: widget.onOpenCart,
          ),
        ),
      );
  }

  void _showVouchersSheet(AppState state) {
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
                  'Voucher Promo ChilzBakery',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih voucher untuk langsung dipakai saat keranjang memenuhi syarat.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 16),
                ...state.availableVouchers.map((voucher) {
                  final isApplied = state.appliedVoucher?.code == voucher.code;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWarm,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_offer_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(
                        '${voucher.code} • ${voucher.title}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(voucher.description),
                      trailing: TextButton(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(this.context);
                          final err = await state.applyVoucher(voucher.code);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                err ??
                                    'Voucher ${voucher.code} berhasil diterapkan!',
                              ),
                            ),
                          );
                        },
                        child: Text(isApplied ? 'Dipakai' : 'Pakai'),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    final filtered = _filteredProducts(state);
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 900
        ? 4
        : width >= 600
            ? 3
            : 2;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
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
                                'Halo, ${user?.name ?? 'BreadLover'}!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Mau roti hangat apa hari ini?',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWarm,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${user?.loyaltyPoints ?? 0} Poin',
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                      decoration: InputDecoration(
                        hintText: 'Cari croissant, brioche, tiramisu...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primary,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () => _showVouchersSheet(state),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryDark, AppColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'PROMO FRESH OVEN',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Diskon hingga ${formatRupiah(20000)}',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Pakai kode CHILZ10 atau MANISPAGI • Ketuk lihat voucher',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.local_offer_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('Favorit'),
                            avatar: Icon(
                              _favoritesOnly
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 16,
                              color: _favoritesOnly
                                  ? Colors.white
                                  : AppColors.danger,
                            ),
                            selected: _favoritesOnly,
                            selectedColor: AppColors.danger,
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: _favoritesOnly
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (selected) {
                              setState(() => _favoritesOnly = selected);
                            },
                          ),
                          const SizedBox(width: 8),
                          ...ProductCategory.values.map((category) {
                            final isSelected = _selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category.label),
                                selected: isSelected,
                                selectedColor: AppColors.primary,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) {
                                  setState(() => _selectedCategory = category);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _favoritesOnly
                                ? 'Menu Favorit Anda'
                                : _selectedCategory == ProductCategory.semua
                                    ? 'Menu Pilihan Hari Ini'
                                    : 'Kategori ${_selectedCategory.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${filtered.length} menu',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: _favoritesOnly
                      ? Icons.favorite_border_rounded
                      : Icons.search_off_rounded,
                  title: _favoritesOnly
                      ? 'Belum ada menu favorit'
                      : 'Menu tidak ditemukan',
                  subtitle: _favoritesOnly
                      ? 'Ketuk ikon hati pada roti kesukaanmu agar mudah dipesan lagi.'
                      : 'Coba kata kunci lain atau ubah filter kategori.',
                  actionLabel: 'Reset Filter',
                  onAction: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _selectedCategory = ProductCategory.semua;
                      _favoritesOnly = false;
                    });
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = filtered[index];
                    return ProductCard(
                      product: product,
                      isFavorite: state.isFavorite(product.id),
                      onTap: () => _openProductDetail(product),
                      onToggleFavorite: () => state.toggleFavorite(product.id),
                      onQuickAdd: () => _quickAdd(product),
                    );
                  }, childCount: filtered.length),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
