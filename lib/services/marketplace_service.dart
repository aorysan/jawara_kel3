import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/marketplace_model.dart';
import 'dart:math'; // Buat generate rating acak

class MarketplaceService {
  final CollectionReference _produkRef = FirebaseFirestore.instance.collection(
    'marketplace_produk',
  );

  // 1. CREATE: Tambah Produk Jualan
  Future<void> tambahProduk({
    required String penjualId,
    required String namaPenjual,
    required String namaProduk,
    required String deskripsi,
    required int harga,
    required String kategori, // "food", "technics", "business"
  }) async {
    // Trik: Generate gambar random berdasarkan kategori
    // Tambah angka random di akhir url biar gambarnya beda-beda
    int randomId = DateTime.now().millisecondsSinceEpoch % 1000;
    String dummyImage =
        "https://loremflickr.com/320/240/$kategori?lock=$randomId";

    // Trik: Rating awal acak biar kelihatan variatif (3.5 - 5.0)
    double randomRating = 3.5 + Random().nextDouble() * 1.5;

    try {
      await _produkRef.add({
        'penjual_id': penjualId,
        'nama_penjual': namaPenjual,
        'nama_produk': namaProduk,
        'deskripsi': deskripsi,
        'harga': harga,
        'kategori': kategori,
        'foto_url': dummyImage,
        'rating': double.parse(
          randomRating.toStringAsFixed(1),
        ), // Ambil 1 angka belakang koma
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal upload produk: $e');
    }
  }

  // 2. READ: Ambil Katalog Produk
  Stream<List<MarketplaceModel>> getProdukList() {
    return _produkRef.orderBy('created_at', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return MarketplaceModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // 3. DELETE: Hapus Produk
  Future<void> hapusProduk(String id) async {
    await _produkRef.doc(id).delete();
  }
}
