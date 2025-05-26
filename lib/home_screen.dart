import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 1, 1),
        title: const Text(
          "Biodata Mahasiswa",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture
            CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/1.png"),
            ),

            const SizedBox(height: 10),
            const Text(
              "Wahid Aji Oktavianto",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white, // Menjadikan teks berwarna putih
              ),
            ),
            const SizedBox(height: 20),

            // Biodata Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    biodataItem("NIM", "230101039"),
                    biodataItem("Kelas", "SI 23 A1"),
                    biodataItem("TTL", "Batam, 11 Oktober 2003"),
                    biodataItem(
                      "Alamat",
                      "Sukoharjo, kec.baki, desa Kuncen, RT.5/RW.3",
                    ),
                    biodataItem("Hobi", "Bermain Game"),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget biodataItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(Icons.label, color: const Color.fromARGB(255, 255, 0, 0)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "$title: $value",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
