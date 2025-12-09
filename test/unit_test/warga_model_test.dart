import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/models/warga_model.dart'; // Cek nama package kamu!

void main() {
  group('WargaModel Unit Test -', () {
    // DATA CONTOH (MOCK DATA)
    final Map<String, dynamic> dataLengkap = {
      'nama': 'Budi Santoso',
      'nik': '357000000001',
      'alamat': 'Jl. Mawar No 1',
      'rt': '01',
      'rw': '05',
      'foto_ktp_url': 'https://contoh.com/foto.jpg',
    };

    final Map<String, dynamic> dataTanpaFoto = {
      'nama': 'Siti Aminah',
      'nik': '357000000002',
      'alamat': 'Jl. Melati',
      'rt': '02',
      'rw': '05',
      // Field foto_ktp_url TIDAK ADA (null)
    };

    // TEST 1: Parsing Data Lengkap
    test('Harus berhasil mengubah JSON lengkap menjadi WargaModel', () {
      // Act (Lakukan konversi)
      final result = WargaModel.fromMap(dataLengkap, 'id_123');

      // Assert (Cek hasilnya)
      expect(result.id, 'id_123');
      expect(result.nama, 'Budi Santoso');
      expect(result.nik, '357000000001');
      expect(result.fotoUrl, 'https://contoh.com/foto.jpg');
    });

    // TEST 2: Parsing Data Tidak Lengkap (Handling Null)
    test('Harus otomatis generate avatar jika foto URL kosong', () {
      // Act
      final result = WargaModel.fromMap(dataTanpaFoto, 'id_456');

      // Assert
      expect(result.nama, 'Siti Aminah');
      // Cek apakah logic "ui-avatars.com" kamu jalan?
      expect(result.fotoUrl, contains('ui-avatars.com'));
      expect(
        result.fotoUrl,
        contains('Siti'),
      ); // URL harus mengandung nama orangnya
    });

    // TEST 3: Serialisasi (Object ke JSON)
    test('Harus berhasil mengubah WargaModel kembali menjadi JSON', () {
      // Arrange
      final warga = WargaModel(
        id: 'id_999',
        uidAkun: 'dummy_uid_123',
        nama: 'Test User',
        nik: '123',
        noKK: '3570000000000001',
        email: 'test@example.com',
        alamat: 'Alamat',
        rt: '01',
        rw: '01',
        fotoUrl: 'http://foto.com',
      );

      // Act
      final json = warga.toMap();

      // Assert
      expect(json['nama'], 'Test User');
      expect(json['foto_ktp_url'], 'http://foto.com');
      // ID biasanya tidak ikut dikirim ke Firebase body, jadi tidak dicek di map
    });
  });
}
