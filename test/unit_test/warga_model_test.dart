import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/models/warga_model.dart'; // Cek nama package kamu!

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

    // TEST 4: Validasi NIK Format (16 digit)
    test('Harus dapat menerima NIK dengan format 16 digit yang valid', () {
      // Arrange
      final validNik = {
        'nama': 'Testing NIK',
        'nik': '3578012345678901', // 16 digit valid
        'alamat': 'Test',
        'rt': '01',
        'rw': '01',
        'noKK': '1234567890123456',
        'email': 'test@test.com',
      };

      // Act
      final result = WargaModel.fromMap(validNik, 'id_test');

      // Assert
      expect(result.nik, '3578012345678901');
      expect(result.nik.length, 16); // NIK harus 16 karakter
    });

    // TEST 5: Validasi No KK Format (16 digit)
    test('Harus dapat menerima No KK dengan format 16 digit yang valid', () {
      // Arrange
      final validKK = {
        'nama': 'Testing KK',
        'nik': '1234567890123456',
        'no_kk': '3578011234567890', // 16 digit KK
        'alamat': 'Test',
        'rt': '01',
        'rw': '01',
        'email': 'test@test.com',
      };

      // Act
      final result = WargaModel.fromMap(validKK, 'id_test');

      // Assert
      expect(result.noKK, '3578011234567890');
      expect(result.noKK.length, 16); // No KK harus 16 karakter
    });

    // TEST 6: Validasi Email Format
    test('Harus dapat menerima email dengan format yang valid', () {
      // Arrange
      final validEmail = {
        'nama': 'Testing Email',
        'nik': '1234567890123456',
        'noKK': '1234567890123456',
        'email': 'user.test@jawara.com',
        'alamat': 'Test',
        'rt': '01',
        'rw': '01',
      };

      // Act
      final result = WargaModel.fromMap(validEmail, 'id_test');

      // Assert
      expect(result.email, 'user.test@jawara.com');
      expect(result.email.contains('@'), true);
      expect(result.email.contains('.'), true);
    });

    // TEST 7: Handle Data Minimal (Field Opsional Kosong)
    test('Harus dapat handle data minimal tanpa field opsional', () {
      // Arrange - Data minimal wajib
      final minimalData = {
        'nama': 'User Minimal',
        'nik': '1234567890123456',
        'alamat': 'Alamat Minimal',
        'rt': '01',
        'rw': '01',
        // Tidak ada: noKK, email, foto_ktp_url
      };

      // Act
      final result = WargaModel.fromMap(minimalData, 'id_min');

      // Assert
      expect(result.nama, 'User Minimal');
      expect(result.noKK, isEmpty); // noKK default empty
      expect(result.email, isEmpty); // email default empty
      expect(result.fotoUrl, isNotEmpty); // Harus generate avatar
    });
  });
}

