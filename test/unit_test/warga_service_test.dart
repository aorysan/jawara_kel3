import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/services/warga_service.dart';
import 'package:kampung_ku/models/warga_model.dart';

void main() {
  group('WargaService Unit Tests', () {
    group('Model Conversion Tests', () {
      test('Should convert Firestore data to WargaModel correctly', () {
        // Arrange
        final mockData = {
          'nama': 'Budi Santoso',
          'nik': '3578012345678901',
          'no_kk': '3578011234567890',
          'email': 'budi@example.com',
          'alamat': 'Jl. Mawar No 1',
          'rt': '01',
          'rw': '05',
          'jenis_kelamin': 'Laki-laki',
          'foto_ktp_url': 'https://example.com/foto.jpg',
          'status': 'aktif',
        };

        // Act
        final warga = WargaModel.fromMap(mockData, 'warga_123');

        // Assert
        expect(warga.id, 'warga_123');
        expect(warga.nama, 'Budi Santoso');
        expect(warga.nik, '3578012345678901');
        expect(warga.noKK, '3578011234567890');
        expect(warga.email, 'budi@example.com');
        expect(warga.alamat, 'Jl. Mawar No 1');
        expect(warga.rt, '01');
        expect(warga.rw, '05');
        expect(warga.jenisKelamin, 'Laki-laki');
        expect(warga.status, 'aktif');
      });

      test('Should handle missing optional fields with defaults', () {
        // Arrange
        final minimalData = {
          'nama': 'Siti Aminah',
          'nik': '3578019876543210',
          'alamat': 'Jl. Melati',
          'rt': '02',
          'rw': '03',
        };

        // Act
        final warga = WargaModel.fromMap(minimalData, 'warga_456');

        // Assert
        expect(warga.nama, 'Siti Aminah');
        expect(warga.noKK, ''); // Default empty
        expect(warga.email, ''); // Default empty
        expect(warga.fotoUrl, isNotEmpty); // Should have generated avatar
        expect(warga.fotoUrl, contains('ui-avatars.com'));
        expect(warga.status, 'aktif'); // Default status
        expect(warga.jenisKelamin, 'Laki-laki'); // Default gender
      });

      test('Should generate avatar URL when foto_ktp_url is missing', () {
        // Arrange
        final dataWithoutPhoto = {
          'nama': 'Ahmad Zaki',
          'nik': '3578015555555555',
          'alamat': 'Jl. Anggrek',
          'rt': '03',
          'rw': '04',
        };

        // Act
        final warga = WargaModel.fromMap(dataWithoutPhoto, 'warga_789');

        // Assert
        expect(warga.fotoUrl, contains('ui-avatars.com'));
        expect(warga.fotoUrl, contains('Ahmad'));
      });
    });

    group('Data Structure Validation', () {
      test('Should validate required fields are present', () {
        // Arrange
        final completeData = {
          'nama': 'Test User',
          'nik': '1234567890123456',
          'no_kk': '1234567890123456',
          'email': 'test@test.com',
          'alamat': 'Test Address',
          'rt': '01',
          'rw': '01',
          'jenis_kelamin': 'Perempuan',
          'status': 'aktif',
        };

        // Act
        final warga = WargaModel.fromMap(completeData, 'test_id');

        // Assert - All required fields should be populated
        expect(warga.nama, isNotEmpty);
        expect(warga.nik, isNotEmpty);
        expect(warga.alamat, isNotEmpty);
        expect(warga.rt, isNotEmpty);
        expect(warga.rw, isNotEmpty);
      });

      test('Should handle NIK with exactly 16 digits', () {
        // Arrange
        final data = {
          'nama': 'NIK Test',
          'nik': '3578011234567890', // 16 digits
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'nik_test');

        // Assert
        expect(warga.nik, '3578011234567890');
        expect(warga.nik.length, 16);
      });

      test('Should handle No KK with exactly 16 digits', () {
        // Arrange
        final data = {
          'nama': 'KK Test',
          'nik': '1234567890123456',
          'no_kk': '3578019999999999', // 16 digits
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'kk_test');

        // Assert
        expect(warga.noKK, '3578019999999999');
        expect(warga.noKK.length, 16);
      });

      test('Should handle valid email format', () {
        // Arrange
        final data = {
          'nama': 'Email Test',
          'nik': '1234567890123456',
          'email': 'valid.email@domain.com',
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'email_test');

        // Assert
        expect(warga.email, 'valid.email@domain.com');
        expect(warga.email, contains('@'));
        expect(warga.email, contains('.'));
      });
    });

    group('Status and Gender Validation', () {
      test('Should handle status aktif correctly', () {
        // Arrange
        final data = {
          'nama': 'Status Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
          'status': 'aktif',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'status_test');

        // Assert
        expect(warga.status, 'aktif');
      });

      test('Should handle status tidak aktif correctly', () {
        // Arrange
        final data = {
          'nama': 'Inactive Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
          'status': 'tidak aktif',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'inactive_test');

        // Assert
        expect(warga.status, 'tidak aktif');
      });

      test('Should handle Laki-laki gender', () {
        // Arrange
        final data = {
          'nama': 'Male Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
          'jenis_kelamin': 'Laki-laki',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'male_test');

        // Assert
        expect(warga.jenisKelamin, 'Laki-laki');
      });

      test('Should handle Perempuan gender', () {
        // Arrange
        final data = {
          'nama': 'Female Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '01',
          'rw': '01',
          'jenis_kelamin': 'Perempuan',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'female_test');

        // Assert
        expect(warga.jenisKelamin, 'Perempuan');
      });
    });

    group('toMap() Serialization Tests', () {
      test('Should convert WargaModel to Map correctly', () {
        // Arrange
        final warga = WargaModel(
          id: 'test_id',
          nama: 'Test User',
          nik: '1234567890123456',
          noKK: '9876543210987654',
          email: 'test@example.com',
          alamat: 'Test Address',
          rt: '05',
          rw: '03',
          fotoUrl: 'https://example.com/photo.jpg',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
          uidAkun: 'dummy_uid_123',
        );

        // Act
        final map = warga.toMap();

        // Assert
        expect(map['nama'], 'Test User');
        expect(map['nik'], '1234567890123456');
        expect(map['no_kk'], '9876543210987654');
        expect(map['email'], 'test@example.com');
        expect(map['alamat'], 'Test Address');
        expect(map['rt'], '05');
        expect(map['rw'], '03');
        expect(map['foto_ktp_url'], 'https://example.com/photo.jpg');
        expect(map['status'], 'aktif');
        expect(map['jenis_kelamin'], 'Laki-laki');
      });

      test('Should not include id field in toMap()', () {
        // Arrange
        final warga = WargaModel(
          id: 'should_not_appear',
          nama: 'Test',
          nik: '1234567890123456',
          noKK: '1234567890123456',
          email: 'test@test.com',
          alamat: 'Test',
          rt: '01',
          rw: '01',
          fotoUrl: 'https://test.com',
          uidAkun: 'uid_123',
        );

        // Act
        final map = warga.toMap();

        // Assert
        expect(map.containsKey('id'), false);
      });
    });

    group('RT and RW Formatting', () {
      test('Should handle RT with leading zero', () {
        // Arrange
        final data = {
          'nama': 'RT Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '01',
          'rw': '05',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'rt_test');

        // Assert
        expect(warga.rt, '01');
      });

      test('Should handle RW with leading zero', () {
        // Arrange
        final data = {
          'nama': 'RW Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '03',
          'rw': '02',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'rw_test');

        // Assert
        expect(warga.rw, '02');
      });

      test('Should handle RT and RW without leading zero', () {
        // Arrange
        final data = {
          'nama': 'RT RW Test',
          'nik': '1234567890123456',
          'alamat': 'Test',
          'rt': '10',
          'rw': '15',
        };

        // Act
        final warga = WargaModel.fromMap(data, 'rtrw_test');

        // Assert
        expect(warga.rt, '10');
        expect(warga.rw, '15');
      });
    });

    group('Edge Cases and Error Handling', () {
      test('Should handle empty string values', () {
        // Arrange
        final emptyData = {
          'nama': '',
          'nik': '',
          'no_kk': '',
          'email': '',
          'alamat': '',
          'rt': '',
          'rw': '',
        };

        // Act
        final warga = WargaModel.fromMap(emptyData, 'empty_test');

        // Assert
        expect(warga.nama, '');
        expect(warga.nik, '');
        expect(warga.noKK, '');
        expect(warga.email, '');
      });

      test('Should handle null values by providing defaults', () {
        // Arrange
        final nullData = <String, dynamic>{};

        // Act
        final warga = WargaModel.fromMap(nullData, 'null_test');

        // Assert
        expect(warga.nama, '');
        expect(warga.nik, '');
        expect(warga.alamat, '');
        expect(warga.status, 'aktif');
        expect(warga.jenisKelamin, 'Laki-laki');
      });

      test('Should roundtrip fromMap -> toMap -> fromMap correctly', () {
        // Arrange
        final originalData = {
          'nama': 'Roundtrip Test',
          'nik': '1234567890123456',
          'no_kk': '9876543210987654',
          'email': 'roundtrip@test.com',
          'alamat': 'Roundtrip Address',
          'rt': '07',
          'rw': '09',
          'jenis_kelamin': 'Perempuan',
          'foto_ktp_url': 'https://test.com/photo.jpg',
          'status': 'aktif',
        };

        // Act
        final warga1 = WargaModel.fromMap(originalData, 'roundtrip_id');
        final map = warga1.toMap();
        final warga2 = WargaModel.fromMap(map, 'roundtrip_id');

        // Assert
        expect(warga2.nama, warga1.nama);
        expect(warga2.nik, warga1.nik);
        expect(warga2.noKK, warga1.noKK);
        expect(warga2.email, warga1.email);
        expect(warga2.alamat, warga1.alamat);
        expect(warga2.rt, warga1.rt);
        expect(warga2.rw, warga1.rw);
        expect(warga2.jenisKelamin, warga1.jenisKelamin);
        expect(warga2.status, warga1.status);
      });
    });

    group('Service Method Structure Tests', () {
      test('WargaService type should exist', () {
        // Avoid instantiating WargaService in unit tests because it touches
        // FirebaseFirestore.instance in field initialization.
        expect(WargaService, isA<Type>());
      });

      test('IWargaService should expose expected methods', () {
        final service = _NoopWargaService();
        expect(service.tambahWarga, isA<Function>());
        expect(service.getWargaList, isA<Function>());
        expect(service.updateWarga, isA<Function>());
        expect(service.mutasiKeluar, isA<Function>());
      });
    });
  });
}

class _NoopWargaService implements IWargaService {
  @override
  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    String? fotoUrl,
  }) async {}

  @override
  Stream<List<WargaModel>> getWargaList() {
    return const Stream.empty();
  }

  @override
  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    required String uidAkun,
    required String newRole,
    required String fotoUrl,
  }) async {}

  @override
  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {}
}
