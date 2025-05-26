import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/dashboard_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.jumlahBarang});

  final String jumlahBarang;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = const Color(0xFFFFF8F0); // krem lembut
    final primaryColor = const Color(0xFF8B5E3C); // coklat kopi susu
    final accentColor = const Color(0xFF5D3A00); // coklat tua

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Keranjang',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart, size: 64, color: primaryColor),
              const SizedBox(height: 24),
              Text(
                'Jumlah Barang di Keranjang:',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                jumlahBarang,
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => const DashboardScreen(
                            email:
                                'user@email.com', // Sesuaikan sesuai kebutuhan
                          ),
                    ),
                  );
                },
                icon: const Icon(Icons.dashboard),
                label: Text(
                  'Kembali ke Dashboard',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
