import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/data/bakery_catalog.dart';
import 'package:project/main.dart';
import 'package:project/models/order.dart';
import 'package:project/state/app_state.dart';
import 'package:project/utils/formatters.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Formatters', () {
    test('formatRupiah formats Indonesian currency accurately', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(18000), 'Rp 18.000');
      expect(formatRupiah(1250000), 'Rp 1.250.000');
    });
  });

  group('AppState offline persistence & business logic', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('supports register, cart, voucher, order placement, and persistence', () async {
      final state = await AppState.create();
      expect(state.isLoggedIn, isFalse);

      final regErr = await state.register(
        name: 'Wahid',
        email: 'wahid@chilzbakery.id',
        password: 'password123',
        address: 'Jl. Roti Hangat No. 11, Sukoharjo',
      );
      expect(regErr, isNull);
      expect(state.isLoggedIn, isTrue);
      expect(state.currentUser?.loyaltyPoints, 10);

      final croissant = BakeryCatalog.products.first;
      await state.addToCart(product: croissant, quantity: 3);
      expect(state.cartItemCount, 3);
      expect(state.cartSubtotal, croissant.price * 3); // 72.000

      // Apply CHILZ10 (10% off min 50.000 => 7.200)
      final voucherErr = await state.applyVoucher('CHILZ10');
      expect(voucherErr, isNull);
      expect(state.voucherDiscount, 7200);

      // Place delivery order (subtotal 72.000 < 100.000 => ongkir 12.000)
      final order = await state.placeOrder(
        deliveryMethod: DeliveryMethod.delivery,
        deliveryAddress: 'Jl. Roti Hangat No. 11, Sukoharjo',
        pickupSlot: 'Secepatnya',
        paymentMethod: PaymentMethod.qris,
        orderNote: 'Hangatkan sebentar',
      );
      expect(order.total, 72000 - 7200 + 12000);
      expect(state.cartItems, isEmpty);
      expect(state.orders.length, 1);

      // Advance status & verify persistence in a freshly created AppState
      await state.advanceOrderStatus(order.id);
      final reloaded = await AppState.create();
      expect(reloaded.isLoggedIn, isTrue);
      expect(reloaded.currentUser?.name, 'Wahid');
      expect(reloaded.orders.length, 1);
      expect(reloaded.orders.first.status, OrderStatus.dipanggang);

      // Reorder pushes items back into cart
      await reloaded.reorder(reloaded.orders.first);
      expect(reloaded.cartItemCount, 3);
    });
  });

  group('Widget flow', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Demo login navigates to catalog, adds item, and checks out', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final state = await AppState.create();
      await tester.pumpWidget(ChilzBakeryApp(appState: state));
      await tester.pumpAndSettle();

      // Starts on LoginScreen
      expect(find.text('ChilzBakery'), findsOneWidget);
      final demoButton = find.text('Masuk Cepat (Akun Demo)');
      expect(demoButton, findsOneWidget);

      // Tap quick demo login
      await tester.ensureVisible(demoButton);
      await tester.pumpAndSettle();
      await tester.tap(demoButton);
      await tester.pumpAndSettle();

      // Now inside MainShell -> CatalogScreen
      expect(find.text('Menu Pilihan Hari Ini'), findsOneWidget);
      expect(find.text('French Butter Croissant'), findsOneWidget);

      // Tap quick add button on first product
      final quickAdd = find.byIcon(Icons.add_shopping_cart_rounded).first;
      await tester.ensureVisible(quickAdd);
      await tester.pumpAndSettle();
      await tester.tap(quickAdd);
      await tester.pumpAndSettle();
      expect(state.cartItemCount, 1);

      // Switch to Keranjang tab
      await tester.tap(find.text('Keranjang'));
      await tester.pumpAndSettle();
      expect(find.text('Keranjang Belanja'), findsOneWidget);
      expect(find.text('Lanjut ke Checkout'), findsOneWidget);

      // Proceed to Checkout
      await tester.tap(find.text('Lanjut ke Checkout'));
      await tester.pumpAndSettle();
      expect(find.text('Checkout Pesanan'), findsOneWidget);

      // Place Order
      await tester.tap(find.textContaining('Buat Pesanan'));
      await tester.pumpAndSettle();
      expect(find.text('Pesanan Berhasil Dibuat!'), findsOneWidget);

      // Navigate to Orders screen
      final trackButton = find.text('Pantau Status Pesanan');
      await tester.ensureVisible(trackButton);
      await tester.pumpAndSettle();
      await tester.tap(trackButton);
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Pesanan'), findsOneWidget);
      expect(state.orders.length, 1);
    });
  });
}
