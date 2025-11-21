import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jawara_kel3/models/marketplace_model.dart';

void main() {
  // ==========================================
  // TEST 2: MARKETPLACE MODEL
  // ==========================================
  group('MarketplaceModel Test -', () {
    test('Harus parsing data Produk dengan benar', () {
      final Map<String, dynamic> dataProduk = {
        'nama_penjual': 'Bu Tejo',
        'nama_produk': 'Keripik Pedas',
        'harga': 15000,
        'kategori': 'Makanan',
        'rating': 4.5,
        'foto_url': 'http://foto.com/kripik.jpg',
      };

      final result = MarketplaceModel.fromMap(dataProduk, 'produk_abc');

      expect(result.namaProduk, 'Keripik Pedas');
      expect(result.harga, 15000);
      expect(result.rating, 4.5);
    });

    test('Rating harus default ke 0.0 jika null', () {
      final Map<String, dynamic> dataBaru = {
        'nama_produk': 'Produk Baru',
        // rating belum ada
      };

      final result = MarketplaceModel.fromMap(dataBaru, 'id_baru');
      expect(result.rating, 0.0);
      expect(result.kategori, 'Umum'); // Cek default category
    });
  });
}
