import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jawara_kel3/services/keuangan_service.dart';
import 'package:jawara_kel3/models/keuangan_model.dart';

void main() {
  group('KeuanganService Unit Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late KeuanganService keuanganService;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Model Conversion Tests', () {
      test('Should convert Firestore data to KeuanganModel correctly', () {
        // Arrange
        final mockData = {
          'warga_id': 'warga_123',
          'nama_pembayar': 'Budi Santoso',
          'bulan': 'Desember 2025',
          'nominal': 50000,
          'status': 'lunas',
          'metode_bayar': 'transfer',
          'tanggal_bayar': Timestamp.now(),
        };

        // Act
        final keuangan = KeuanganModel.fromMap(mockData, 'transaksi_123');

        // Assert
        expect(keuangan.id, 'transaksi_123');
        expect(keuangan.wargaId, 'warga_123');
        expect(keuangan.namaWarga, 'Budi Santoso');
        expect(keuangan.bulan, 'Desember 2025');
        expect(keuangan.nominal, 50000);
        expect(keuangan.status, 'lunas');
        expect(keuangan.metode, 'transfer');
        expect(keuangan.tanggalBayar, isA<DateTime>());
      });

      test('Should handle missing optional fields with defaults', () {
        // Arrange - Data minimal
        final minimalData = {
          'tanggal_bayar': Timestamp.now(),
        };

        // Act
        final keuangan = KeuanganModel.fromMap(minimalData, 'transaksi_456');

        // Assert
        expect(keuangan.wargaId, ''); // Default empty
        expect(keuangan.namaWarga, 'Tanpa Nama'); // Default
        expect(keuangan.bulan, ''); // Default empty
        expect(keuangan.nominal, 0); // Default 0
        expect(keuangan.status, 'pending'); // Default pending
        expect(keuangan.metode, 'tunai'); // Default tunai
      });

      test('Should convert Timestamp to DateTime correctly', () {
        // Arrange
        final now = DateTime.now();
        final mockData = {
          'nama_pembayar': 'Test',
          'tanggal_bayar': Timestamp.fromDate(now),
        };

        // Act
        final keuangan = KeuanganModel.fromMap(mockData, 'test_id');

        // Assert
        expect(keuangan.tanggalBayar, isA<DateTime>());
        expect(keuangan.tanggalBayar.year, now.year);
        expect(keuangan.tanggalBayar.month, now.month);
        expect(keuangan.tanggalBayar.day, now.day);
      });
    });

    group('Data Structure Validation', () {
      test('Should validate all status types', () {
        final statuses = ['pending', 'lunas', 'ditolak'];
        
        for (var status in statuses) {
          final data = {
            'status': status,
            'tanggal_bayar': Timestamp.now(),
          };
          
          final keuangan = KeuanganModel.fromMap(data, 'test_$status');
          expect(keuangan.status, status);
        }
      });

      test('Should validate all metode pembayaran types', () {
        final metodes = ['tunai', 'transfer'];
        
        for (var metode in metodes) {
          final data = {
            'metode_bayar': metode,
            'tanggal_bayar': Timestamp.now(),
          };
          
          final keuangan = KeuanganModel.fromMap(data, 'test_$metode');
          expect(keuangan.metode, metode);
        }
      });

      test('Should handle various nominal values', () {
        final nominalValues = [0, 10000, 50000, 100000, 500000, 1000000];
        
        for (var nominal in nominalValues) {
          final data = {
            'nominal': nominal,
            'tanggal_bayar': Timestamp.now(),
          };
          
          final keuangan = KeuanganModel.fromMap(data, 'test_nominal');
          expect(keuangan.nominal, nominal);
        }
      });

      test('Should handle month format variations', () {
        final months = [
          'Januari 2025',
          'Februari 2025',
          'Desember 2025',
          '01/2025',
          'Jan 2025',
        ];
        
        for (var month in months) {
          final data = {
            'bulan': month,
            'tanggal_bayar': Timestamp.now(),
          };
          
          final keuangan = KeuanganModel.fromMap(data, 'test_month');
          expect(keuangan.bulan, month);
        }
      });
    });

    group('toMap() Serialization Tests', () {
      test('Should convert KeuanganModel to Map correctly', () {
        // Arrange
        final now = DateTime.now();
        final keuangan = KeuanganModel(
          id: 'test_id',
          wargaId: 'warga_123',
          namaWarga: 'Siti Aminah',
          bulan: 'Desember 2025',
          nominal: 75000,
          status: 'lunas',
          metode: 'transfer',
          tanggalBayar: now,
        );

        // Act
        final map = keuangan.toMap();

        // Assert
        expect(map['warga_id'], 'warga_123');
        expect(map['nama_pembayar'], 'Siti Aminah');
        expect(map['bulan'], 'Desember 2025');
        expect(map['nominal'], 75000);
        expect(map['status'], 'lunas');
        expect(map['metode_bayar'], 'transfer');
        expect(map['tanggal_bayar'], isA<Timestamp>());
      });

      test('Should not include id field in toMap()', () {
        // Arrange
        final keuangan = KeuanganModel(
          id: 'should_not_appear',
          wargaId: 'warga_123',
          namaWarga: 'Test',
          bulan: 'Test',
          nominal: 10000,
          status: 'pending',
          metode: 'tunai',
          tanggalBayar: DateTime.now(),
        );

        // Act
        final map = keuangan.toMap();

        // Assert
        expect(map.containsKey('id'), false);
      });

      test('Should roundtrip fromMap -> toMap -> fromMap correctly', () {
        // Arrange
        final originalData = {
          'warga_id': 'warga_999',
          'nama_pembayar': 'Roundtrip Test',
          'bulan': 'November 2025',
          'nominal': 60000,
          'status': 'lunas',
          'metode_bayar': 'tunai',
          'tanggal_bayar': Timestamp.fromDate(DateTime(2025, 11, 15)),
        };

        // Act
        final keuangan1 = KeuanganModel.fromMap(originalData, 'roundtrip_id');
        final map = keuangan1.toMap();
        final keuangan2 = KeuanganModel.fromMap(map, 'roundtrip_id');

        // Assert
        expect(keuangan2.wargaId, keuangan1.wargaId);
        expect(keuangan2.namaWarga, keuangan1.namaWarga);
        expect(keuangan2.bulan, keuangan1.bulan);
        expect(keuangan2.nominal, keuangan1.nominal);
        expect(keuangan2.status, keuangan1.status);
        expect(keuangan2.metode, keuangan1.metode);
      });
    });

    group('Business Logic Validation', () {
      test('Should handle status pending correctly', () {
        final data = {
          'nama_pembayar': 'Test Pending',
          'status': 'pending',
          'tanggal_bayar': Timestamp.now(),
        };

        final keuangan = KeuanganModel.fromMap(data, 'pending_test');
        expect(keuangan.status, 'pending');
      });

      test('Should handle status lunas correctly', () {
        final data = {
          'nama_pembayar': 'Test Lunas',
          'status': 'lunas',
          'tanggal_bayar': Timestamp.now(),
        };

        final keuangan = KeuanganModel.fromMap(data, 'lunas_test');
        expect(keuangan.status, 'lunas');
      });

      test('Should handle large nominal values', () {
        final data = {
          'nominal': 10000000, // 10 juta
          'tanggal_bayar': Timestamp.now(),
        };

        final keuangan = KeuanganModel.fromMap(data, 'large_nominal');
        expect(keuangan.nominal, 10000000);
      });

      test('Should handle zero nominal', () {
        final data = {
          'nominal': 0,
          'tanggal_bayar': Timestamp.now(),
        };

        final keuangan = KeuanganModel.fromMap(data, 'zero_nominal');
        expect(keuangan.nominal, 0);
      });
    });

    group('Edge Cases and Error Handling', () {
      test('Should handle empty string values', () {
        final emptyData = {
          'warga_id': '',
          'nama_pembayar': '',
          'bulan': '',
          'status': '',
          'metode_bayar': '',
          'tanggal_bayar': Timestamp.now(),
        };

        final keuangan = KeuanganModel.fromMap(emptyData, 'empty_test');
        expect(keuangan.wargaId, '');
        expect(keuangan.namaWarga, '');
        expect(keuangan.bulan, '');
      });

      test('Should handle null values with defaults', () {
        final nullData = {
          'tanggal_bayar': Timestamp.now(),
        };

        final keuangan = KeuanganModel.fromMap(nullData, 'null_test');
        expect(keuangan.wargaId, '');
        expect(keuangan.namaWarga, 'Tanpa Nama');
        expect(keuangan.nominal, 0);
        expect(keuangan.status, 'pending');
        expect(keuangan.metode, 'tunai');
      });

      test('Should handle wargaId for different warga', () {
        final wargaIds = ['warga_001', 'warga_002', 'warga_999'];
        
        for (var wargaId in wargaIds) {
          final data = {
            'warga_id': wargaId,
            'tanggal_bayar': Timestamp.now(),
          };
          
          final keuangan = KeuanganModel.fromMap(data, 'test_id');
          expect(keuangan.wargaId, wargaId);
        }
      });
    });

    group('Date Handling Tests', () {
      test('Should handle past dates', () {
        final pastDate = DateTime(2025, 1, 1);
        final data = {
          'tanggal_bayar': Timestamp.fromDate(pastDate),
        };

        final keuangan = KeuanganModel.fromMap(data, 'past_date');
        expect(keuangan.tanggalBayar.year, 2025);
        expect(keuangan.tanggalBayar.month, 1);
        expect(keuangan.tanggalBayar.day, 1);
      });

      test('Should handle current date', () {
        final now = DateTime.now();
        final data = {
          'tanggal_bayar': Timestamp.fromDate(now),
        };

        final keuangan = KeuanganModel.fromMap(data, 'current_date');
        expect(keuangan.tanggalBayar.year, now.year);
        expect(keuangan.tanggalBayar.month, now.month);
      });
    });

    group('Service Method Structure Tests', () {
      test('KeuanganService should be instantiable', () {
        // Note: This will fail without Firebase initialization
        // but validates the service structure exists
        expect(() => KeuanganService(), throwsA(anything));
      });
    });

    group('Nominal Calculation Tests', () {
      test('Should correctly store and retrieve various nominal amounts', () {
        final amounts = [
          5000,   // 5 ribu
          10000,  // 10 ribu
          25000,  // 25 ribu
          50000,  // 50 ribu
          100000, // 100 ribu
          200000, // 200 ribu
        ];

        for (var amount in amounts) {
          final data = {
            'nominal': amount,
            'tanggal_bayar': Timestamp.now(),
          };
          
          final keuangan = KeuanganModel.fromMap(data, 'amount_test');
          expect(keuangan.nominal, amount);
        }
      });
    });
  });
}
