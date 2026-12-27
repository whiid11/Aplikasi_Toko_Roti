import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:project/data/bakery_catalog.dart';
import 'package:project/models/cart_item.dart';
import 'package:project/models/order.dart';
import 'package:project/models/product.dart';
import 'package:project/models/user_profile.dart';
import 'package:project/models/voucher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  static const _keyCurrentUser = 'chilz_current_user_v1';
  static const _keyAccounts = 'chilz_accounts_v1';
  static const _keyCart = 'chilz_cart_v1';
  static const _keyOrders = 'chilz_orders_v1';
  static const _keyFavorites = 'chilz_favorites_v1';
  static const _keyAppliedVoucher = 'chilz_applied_voucher_v1';

  static const int standardDeliveryFee = 12000;
  static const int freeDeliveryThreshold = 100000;

  final SharedPreferences _prefs;

  UserProfile? _currentUser;
  final Map<String, Map<String, dynamic>> _accounts = {};
  final List<CartItem> _cartItems = [];
  final List<BakeryOrder> _orders = [];
  final Set<String> _favoriteIds = {};
  String? _appliedVoucherCode;

  static Future<AppState> create() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._loadFromDisk();
    return state;
  }

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  List<Product> get products => BakeryCatalog.products;
  List<Voucher> get availableVouchers => BakeryCatalog.vouchers;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<BakeryOrder> get orders => List.unmodifiable(_orders);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  int get cartItemCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get cartSubtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.subtotal);

  Voucher? get appliedVoucher => _appliedVoucherCode == null
      ? null
      : BakeryCatalog.findVoucher(_appliedVoucherCode!);

  int get voucherDiscount {
    final voucher = appliedVoucher;
    if (voucher == null) return 0;
    return voucher.calculateDiscount(cartSubtotal);
  }

  int calculateDeliveryFee(DeliveryMethod method) {
    if (method == DeliveryMethod.pickup) return 0;
    if (cartSubtotal >= freeDeliveryThreshold) return 0;
    return standardDeliveryFee;
  }

  int calculateTotal(DeliveryMethod method) {
    final raw = cartSubtotal - voucherDiscount + calculateDeliveryFee(method);
    return raw < 0 ? 0 : raw;
  }

  int get activeOrderCount =>
      _orders.where((o) => o.status != OrderStatus.selesai).length;

  List<Product> get favoriteProducts =>
      products.where((p) => _favoriteIds.contains(p.id)).toList();

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  void _loadFromDisk() {
    final accountsRaw = _prefs.getString(_keyAccounts);
    if (accountsRaw != null) {
      try {
        final decoded = jsonDecode(accountsRaw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            _accounts[key] = value;
          }
        });
      } catch (_) {}
    }

    final userRaw = _prefs.getString(_keyCurrentUser);
    if (userRaw != null) {
      try {
        _currentUser = UserProfile.fromJson(
          jsonDecode(userRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    final cartRaw = _prefs.getString(_keyCart);
    if (cartRaw != null) {
      try {
        final decoded = jsonDecode(cartRaw) as List<dynamic>;
        _cartItems
          ..clear()
          ..addAll(
            decoded.map((e) => CartItem.fromJson(e as Map<String, dynamic>)),
          );
      } catch (_) {}
    }

    final ordersRaw = _prefs.getString(_keyOrders);
    if (ordersRaw != null) {
      try {
        final decoded = jsonDecode(ordersRaw) as List<dynamic>;
        _orders
          ..clear()
          ..addAll(
            decoded.map(
              (e) => BakeryOrder.fromJson(e as Map<String, dynamic>),
            ),
          );
      } catch (_) {}
    }

    final favList = _prefs.getStringList(_keyFavorites);
    if (favList != null) {
      _favoriteIds
        ..clear()
        ..addAll(favList);
    }

    _appliedVoucherCode = _prefs.getString(_keyAppliedVoucher);
  }

  Future<void> _persistUser() async {
    if (_currentUser == null) {
      await _prefs.remove(_keyCurrentUser);
    } else {
      await _prefs.setString(
        _keyCurrentUser,
        jsonEncode(_currentUser!.toJson()),
      );
      final key = _currentUser!.email.toLowerCase();
      final existing = _accounts[key];
      if (existing != null) {
        _accounts[key] = {
          ...existing,
          'profile': _currentUser!.toJson(),
        };
        await _prefs.setString(_keyAccounts, jsonEncode(_accounts));
      }
    }
  }

  Future<void> _persistCart() async {
    await _prefs.setString(
      _keyCart,
      jsonEncode(_cartItems.map((e) => e.toJson()).toList()),
    );
    if (_appliedVoucherCode == null) {
      await _prefs.remove(_keyAppliedVoucher);
    } else {
      await _prefs.setString(_keyAppliedVoucher, _appliedVoucherCode!);
    }
  }

  Future<void> _persistOrders() async {
    await _prefs.setString(
      _keyOrders,
      jsonEncode(_orders.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _persistFavorites() async {
    await _prefs.setStringList(_keyFavorites, _favoriteIds.toList());
  }

  /// Registers a new local account and logs in automatically.
  /// Returns null on success, or an error message if email already exists.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      return 'Email sudah terdaftar. Silakan masuk menggunakan akun Anda.';
    }

    final profile = UserProfile(
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      address: address.trim(),
      loyaltyPoints: 10, // Bonus poin selamat datang
    );

    _accounts[normalizedEmail] = {
      'password': password,
      'profile': profile.toJson(),
    };
    _currentUser = profile;
    await _prefs.setString(_keyAccounts, jsonEncode(_accounts));
    await _persistUser();
    notifyListeners();
    return null;
  }

  /// Logs in an existing local account, or seamlessly creates a local session
  /// if the email has not been registered yet (preserves smooth offline demo UX).
  /// Returns null on success, or an error message if password is wrong.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = _accounts[normalizedEmail];

    if (existing != null) {
      if (existing['password'] != password) {
        return 'Password tidak cocok dengan akun yang terdaftar.';
      }
      _currentUser = UserProfile.fromJson(
        existing['profile'] as Map<String, dynamic>,
      );
    } else {
      final localPart = normalizedEmail.split('@').first;
      final derivedName = localPart.isEmpty
          ? 'Pelanggan Chilz'
          : localPart[0].toUpperCase() + localPart.substring(1);
      final profile = UserProfile(
        name: derivedName,
        email: normalizedEmail,
        loyaltyPoints: 10,
      );
      _accounts[normalizedEmail] = {
        'password': password,
        'profile': profile.toJson(),
      };
      _currentUser = profile;
      await _prefs.setString(_keyAccounts, jsonEncode(_accounts));
    }

    await _persistUser();
    notifyListeners();
    return null;
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      address: address.trim(),
    );
    await _persistUser();
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _persistUser();
    notifyListeners();
  }

  Future<void> toggleFavorite(String productId) async {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    await _persistFavorites();
    notifyListeners();
  }

  Future<void> addToCart({
    required Product product,
    ProductVariant? variant,
    int quantity = 1,
    String note = '',
  }) async {
    final chosenVariant = variant ?? product.variants.first;
    final cleanNote = note.trim();
    final itemKey =
        '${product.id}__${chosenVariant.name}__${cleanNote.toLowerCase()}';

    final existingIndex = _cartItems.indexWhere((item) => item.id == itemKey);
    if (existingIndex >= 0) {
      final current = _cartItems[existingIndex];
      _cartItems[existingIndex] = current.copyWith(
        quantity: current.quantity + quantity,
      );
    } else {
      _cartItems.add(
        CartItem(
          id: itemKey,
          productId: product.id,
          productName: product.name,
          imageAsset: product.imageAsset,
          unitPrice: product.price,
          variantName: chosenVariant.name,
          variantPrice: chosenVariant.additionalPrice,
          quantity: quantity,
          note: cleanNote,
        ),
      );
    }

    await _persistCart();
    notifyListeners();
  }

  Future<void> updateCartItemQuantity(String itemId, int newQuantity) async {
    final index = _cartItems.indexWhere((item) => item.id == itemId);
    if (index < 0) return;

    if (newQuantity <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = _cartItems[index].copyWith(quantity: newQuantity);
    }

    _validateVoucherAgainstSubtotal();
    await _persistCart();
    notifyListeners();
  }

  Future<void> removeCartItem(String itemId) async {
    _cartItems.removeWhere((item) => item.id == itemId);
    _validateVoucherAgainstSubtotal();
    await _persistCart();
    notifyListeners();
  }

  Future<void> clearCart() async {
    _cartItems.clear();
    _appliedVoucherCode = null;
    await _persistCart();
    notifyListeners();
  }

  void _validateVoucherAgainstSubtotal() {
    final voucher = appliedVoucher;
    if (voucher != null && cartSubtotal < voucher.minPurchase) {
      _appliedVoucherCode = null;
    }
  }

  /// Applies a voucher code. Returns null if applied, or a user-facing error message.
  Future<String?> applyVoucher(String code) async {
    final voucher = BakeryCatalog.findVoucher(code);
    if (voucher == null) {
      return 'Kode voucher tidak ditemukan.';
    }
    if (cartSubtotal < voucher.minPurchase) {
      return 'Minimal belanja Rp ${voucher.minPurchase} untuk memakai ${voucher.code}.';
    }
    _appliedVoucherCode = voucher.code;
    await _persistCart();
    notifyListeners();
    return null;
  }

  Future<void> removeVoucher() async {
    _appliedVoucherCode = null;
    await _persistCart();
    notifyListeners();
  }

  Future<BakeryOrder> placeOrder({
    required DeliveryMethod deliveryMethod,
    required String deliveryAddress,
    required String pickupSlot,
    required PaymentMethod paymentMethod,
    required String orderNote,
  }) async {
    final now = DateTime.now();
    final subtotal = cartSubtotal;
    final discount = voucherDiscount;
    final deliveryFee = calculateDeliveryFee(deliveryMethod);
    final total = calculateTotal(deliveryMethod);
    final earnedPoints = (total / 10000).floor();
    final voucherCode = discount > 0 ? _appliedVoucherCode : null;

    final seq = (_orders.length + 1).toString().padLeft(3, '0');
    final dateTag =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

    final order = BakeryOrder(
      id: 'CB-$dateTag-$seq',
      createdAt: now,
      items: List<CartItem>.from(_cartItems),
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      total: total,
      voucherCode: voucherCode,
      deliveryMethod: deliveryMethod,
      deliveryAddress: deliveryAddress.trim(),
      pickupSlot: pickupSlot,
      paymentMethod: paymentMethod,
      orderNote: orderNote.trim(),
      status: OrderStatus.diproses,
      earnedPoints: earnedPoints,
    );

    _orders.insert(0, order);
    _cartItems.clear();
    _appliedVoucherCode = null;

    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        loyaltyPoints: _currentUser!.loyaltyPoints + earnedPoints,
        address: deliveryMethod == DeliveryMethod.delivery &&
                deliveryAddress.trim().isNotEmpty
            ? deliveryAddress.trim()
            : _currentUser!.address,
      );
      await _persistUser();
    }

    await _persistCart();
    await _persistOrders();
    notifyListeners();
    return order;
  }

  Future<void> advanceOrderStatus(String orderId) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index < 0) return;
    final next = _orders[index].status.nextStatus;
    if (next == null) return;
    _orders[index] = _orders[index].copyWith(status: next);
    await _persistOrders();
    notifyListeners();
  }

  Future<void> reorder(BakeryOrder order) async {
    for (final item in order.items) {
      final existingIndex = _cartItems.indexWhere((c) => c.id == item.id);
      if (existingIndex >= 0) {
        final current = _cartItems[existingIndex];
        _cartItems[existingIndex] = current.copyWith(
          quantity: current.quantity + item.quantity,
        );
      } else {
        _cartItems.add(item);
      }
    }
    await _persistCart();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
