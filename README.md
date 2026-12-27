# ChilzBakery — Aplikasi Pemesanan Toko Roti (Flutter)

Aplikasi mobile/web pemesanan roti & pastry artisan **ChilzBakery** (*Sweet & Delicious*) berbasis Flutter dengan arsitektur **offline-first** menggunakan penyimpanan lokal (`shared_preferences`).

## Fitur Utama

- **Autentikasi Lokal (Masuk, Daftar & Demo Cepat):** Validasi email/password, registrasi akun baru dengan bonus poin selamat datang, dan sesi tersimpan otomatis di perangkat.
- **Katalog Menu Roti & Pastry:** 8 menu unggulan lintas kategori (*Roti Manis*, *Pastry*, *Artisan*, *Cake*, *Minuman*) dilengkapi pencarian real-time, filter kategori, filter favorit, dan banner promo voucher.
- **Halaman Detail Produk:** Pemilihan varian/topping dengan perhitungan harga dinamis, informasi kalori & waktu saji, catatan khusus per item, dan tombol favorit.
- **Keranjang Belanja Interaktif:** Pengaturan kuantitas (`+`/`-`), hapus item, penerapan kode voucher promo (`MANISPAGI`, `CHILZ10`, `ROTIHEMAT`), dan ringkasan biaya otomatis.
- **Checkout & Struk Digital:** Pilihan *Ambil di Toko (Pickup)* dengan slot waktu atau *Antar ke Alamat (Delivery)* (gratis ongkir min. Rp 100.000), pilihan pembayaran (*QRIS*, *Transfer Bank*, *Tunai/COD*), catatan pesanan, dan struk digital dengan perolehan poin loyalitas.
- **Riwayat & Pelacakan Status Pesanan:** Visualisasi 4 tahap status (*Diproses → Dipanggang → Siap → Selesai*), simulasi perpindahan status, serta tombol **Pesan Lagi** sekali ketuk.
- **Profil Pelanggan:** Edit nama, nomor HP, alamat pengiriman utama, ringkasan poin loyalitas, daftar menu favorit, dan logout aman.

## Struktur Proyek

```text
lib/
├── main.dart                     # Entry point & AuthGate
├── theme/app_theme.dart          # Palet warna & Material 3 ThemeData ChilzBakery
├── utils/formatters.dart         # Formatter Rupiah & tanggal Bahasa Indonesia
├── models/                       # Product, CartItem, BakeryOrder, UserProfile, Voucher
├── data/bakery_catalog.dart      # Data katalog menu & kode voucher promo
├── state/app_state.dart          # State management ChangeNotifier + SharedPreferences
├── widgets/                      # ProductCard, ProductImage, EmptyState
└── screens/                      # Login, MainShell, Catalog, ProductDetail, Cart, Checkout, OrderSuccess, Orders, Profil
```

## Menjalankan Proyek

```bash
flutter pub get
flutter run
```

## Menjalankan Pengujian

```bash
flutter test
```
