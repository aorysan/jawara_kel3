import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kampung_ku/models/keuangan_model.dart';

void main() {
  // ==========================================
  // TEST 1: KEUANGAN MODEL
  // ==========================================
  group('KeuanganModel Test -', () {
    test('Harus parsing data Keuangan dari Firestore dengan benar', () {
      // Arrange (Siapkan data pura-pura dari backend)
      final Map<String, dynamic> dataIuran = {
        'warga_id': 'warga_01',
        'nama_pembayar': 'Pak RT',
        'bulan': 'November 2025',
        'nominal': 50000,
        'status': 'lunas',
        'metode_bayar': 'tunai',
        'tanggal_bayar': Timestamp.now(), // Simulasi Timestamp Firebase
      };

      // Act
      final result = KeuanganModel.fromMap(dataIuran, 'transaksi_123');

      // Assert
      expect(result.id, 'transaksi_123');
      expect(result.namaWarga, 'Pak RT');
      expect(result.nominal, 50000);
      expect(result.status, 'lunas');
      // Pastikan tanggal terkonversi dari Timestamp ke DateTime
      expect(result.tanggalBayar, isA<DateTime>());
    });

    test('Harus handle jika data nominal kosong (default 0)', () {
      final Map<String, dynamic> dataRusak = {
        'nama_pembayar': 'Orang Iseng',
        // nominal tidak ada
        'tanggal_bayar': Timestamp.now(),
      };

      final result = KeuanganModel.fromMap(dataRusak, 'id_error');
      expect(result.nominal, 0); // Harus default ke 0, jangan error
    });
  });
}

