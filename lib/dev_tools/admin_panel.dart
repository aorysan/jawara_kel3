import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/seeder_service.dart';
import '../services/keuangan_service.dart';
import '../services/marketplace_service.dart'; // IMPORT BARU
import '../models/marketplace_model.dart'; // IMPORT BARU

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});
  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final AuthService _auth = AuthService();
  final SeederService _seeder = SeederService();
  final KeuanganService _keuangan = KeuanganService();
  final MarketplaceService _marketplace = MarketplaceService(); // SERVICE BARU
  static const String _placeholderImageBase64 =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAuwB9Yx1+S8AAAAASUVORK5CYII=';

  String _status = "Siap.";
  void updateStatus(String text) => setState(() {
    _status = text;
  });

  Uint8List _buildSampleImageBytes() => base64Decode(_placeholderImageBase64);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Backend Master Panel"),
        backgroundColor: Colors.blue[100],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATUS BOX
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.yellow[100],
              child: Text(
                "STATUS: $_status",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            // BAGIAN 1: AUTH & DATA
            const Text(
              "1. Core System",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 10,
              children: [
                ElevatedButton(
                  onPressed: () => _seeder.seedDatabase(),
                  child: const Text("Reset Data Dummy"),
                ),
                OutlinedButton(
                  onPressed: () => _auth.signOut(),
                  child: const Text("Logout"),
                ),
              ],
            ),
            const Divider(),

            // BAGIAN 2: KEUANGAN (Yang tadi)
            const Text(
              "2. Keuangan (Ringkasan)",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ElevatedButton(
              onPressed: () => _keuangan.bayarIuran(
                wargaId: "test",
                namaWarga: "Simulasi Warga",
                bulan: "Des 2025",
                nominal: 50000,
                metode: "tunai",
              ),
              child: const Text("Test Bayar Rp 50.000"),
            ),
            const Divider(),

            // ================= BAGIAN 3: MARKETPLACE (BARU) =================
            const Text(
              "3. Marketplace / Jawara Shop ðŸ›ï¸",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Tombol Tambah Produk
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.fastfood),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    label: const Text("Jual Nasi Goreng"),
                    onPressed: () async {
                      if (kIsWeb) {
                        updateStatus(
                          "Upload dummy image belum didukung di Web. Gunakan perangkat mobile/emulator.",
                        );
                        return;
                      }
                      try {
                        await _marketplace.tambahProduk(
                          penjualId: "id_bu_siti",
                          namaPenjual: "Bu Siti",
                          namaProduk: "Nasi Goreng Spesial",
                          deskripsi: "Pedas mantap pakai telur",
                          harga: 15000,
                          kategori: "food",
                          imageBytes: _buildSampleImageBytes(),
                        );
                        updateStatus("Produk Makanan ditambahkan!");
                      } catch (e) {
                        updateStatus("Gagal menambah produk makanan: $e");
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.handyman),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    label: const Text("Jual Jasa Servis"),
                    onPressed: () async {
                      if (kIsWeb) {
                        updateStatus(
                          "Upload dummy image belum didukung di Web. Gunakan perangkat mobile/emulator.",
                        );
                        return;
                      }
                      try {
                        await _marketplace.tambahProduk(
                          penjualId: "id_pak_budi",
                          namaPenjual: "Pak Budi",
                          namaProduk: "Servis AC Murah",
                          deskripsi: "Bergaransi dingin kembali",
                          harga: 75000,
                          kategori: "technics",
                          imageBytes: _buildSampleImageBytes(),
                        );
                        updateStatus("Jasa Servis ditambahkan!");
                      } catch (e) {
                        updateStatus("Gagal menambah jasa servis: $e");
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            const Text(
              "Katalog Produk (Grid View):",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            // Tampilan Katalog Grid
            Container(
              height: 400, // Tinggi area katalog
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
              child: StreamBuilder<List<MarketplaceModel>>(
                stream: _marketplace.getProdukList(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final produkList = snapshot.data!;

                  if (produkList.isEmpty) {
                    return const Center(
                      child: Text("Belum ada produk dijual."),
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // 2 Kolom
                          childAspectRatio: 0.75, // Perbandingan tinggi lebar
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: produkList.length,
                    itemBuilder: (context, index) {
                      final p = produkList[index];
                      return Card(
                        elevation: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Gambar Produk (Auto dari Internet)
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                color: Colors.grey[300],
                                child: Image.network(
                                  p.fotoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, o, s) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                            ),
                            // Info Produk
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.namaProduk,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    "Rp ${p.harga}",
                                    style: const TextStyle(color: Colors.green),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        size: 14,
                                        color: Colors.amber,
                                      ),
                                      Text(
                                        " ${p.rating} | ${p.namaPenjual}",
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Tombol Hapus (Kecil di pojok)
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  size: 16,
                                  color: Colors.red,
                                ),
                                onPressed: () => _marketplace.hapusProduk(p.id),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            // ================= END MARKETPLACE =================
          ],
        ),
      ),
    );
  }
}

