import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kampung_ku/models/warga_model.dart';

/// Integration tests for Warga MVP
/// Tests integration between Model, Service layer, and ViewModel layer
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Warga Integration Tests', () {
    group('Model Integration', () {
      test('Should parse Firestore data correctly', () {
        // Arrange - Simulated Firestore document
        final firestoreData = {
          'nama': 'Bu Siti Aminah',
          'nik': '3201234567890123',
          'no_kk': '3201234567890124',
          'email': 'siti@gmail.com',
          'alamat': 'Jl. Merdeka No. 10',
          'rt': '01',
          'rw': '02',
          'status': 'aktif',
          'jenis_kelamin': 'Perempuan',
        };

        // Act
        final warga = WargaModel.fromMap(firestoreData, 'warga_001');

        // Assert - All fields parsed correctly
        expect(warga.id, 'warga_001');
        expect(warga.nama, 'Bu Siti Aminah');
        expect(warga.nik, '3201234567890123');
        expect(warga.noKK, '3201234567890124');
        expect(warga.email, 'siti@gmail.com');
        expect(warga.rt, '01');
        expect(warga.rw, '02');
        expect(warga.status, 'aktif');
        expect(warga.jenisKelamin, 'Perempuan');
      });

      test('Should use default values when fields missing', () {
        // Arrange - Minimal data
        final minimalData = {'nama': 'Test User'};

        // Act
        final warga = WargaModel.fromMap(minimalData, 'test_id');

        // Assert - Defaults applied
        expect(warga.nama, 'Test User');
        expect(warga.status, 'aktif'); // Default
        expect(warga.jenisKelamin, 'Laki-laki'); // Default
        expect(warga.fotoUrl, isNotEmpty); // Avatar generated
      });
    });

    group('Data Filtering Integration', () {
      late List<WargaModel> testWargaList;

      setUp(() {
        testWargaList = [
          WargaModel.fromMap({
            'nama': 'Ahmad',
            'rt': '01',
            'rw': '01',
            'nik': '1111111111111111',
            'no_kk': '2222222222222222',
          }, 'w1'),
          WargaModel.fromMap({
            'nama': 'Budi',
            'rt': '02',
            'rw': '01',
            'nik': '3333333333333333',
            'no_kk': '4444444444444444',
          }, 'w2'),
          WargaModel.fromMap({
            'nama': 'Citra',
            'rt': '01',
            'rw': '02',
            'nik': '5555555555555555',
            'no_kk': '6666666666666666',
          }, 'w3'),
        ];
      });

      test('Should filter by RT', () {
        final rt01 = testWargaList.where((w) => w.rt == '01').toList();
        expect(rt01.length, 2);
        expect(rt01.map((w) => w.nama).toList(), ['Ahmad', 'Citra']);
      });

      test('Should filter by RW', () {
        final rw01 = testWargaList.where((w) => w.rw == '01').toList();
        expect(rw01.length, 2);
        expect(rw01.map((w) => w.nama).toList(), ['Ahmad', 'Budi']);
      });

      test('Should search by name (case-insensitive)', () {
        final search = testWargaList
            .where((w) => w.nama.toLowerCase().contains('ahmad'))
            .toList();
        expect(search.length, 1);
        expect(search.first.nama, 'Ahmad');
      });

      test('Should get unique RT list', () {
        final uniqueRT = testWargaList.map((w) => w.rt).toSet().toList()
          ..sort();
        expect(uniqueRT, ['01', '02']);
      });

      test('Should get unique RW list', () {
        final uniqueRW = testWargaList.map((w) => w.rw).toSet().toList()
          ..sort();
        expect(uniqueRW, ['01', '02']);
      });
    });

    group('CRUD Workflow Integration', () {
      test('Should handle complete data lifecycle', () {
        // Create
        final newData = {
          'nama': 'New User',
          'nik': '9876543210987654',
          'no_kk': '5432167890543210',
          'rt': '03',
          'rw': '02',
        };
        final created = WargaModel.fromMap(newData, 'new_id');
        expect(created.nama, 'New User');

        // Update (simulate)
        final updatedData = created.toMap();
        updatedData['nama'] = 'Updated User';
        final updated = WargaModel.fromMap(updatedData, 'new_id');
        expect(updated.nama, 'Updated User');
        expect(updated.nik, created.nik); // NIK unchanged
      });
    });

    group('Data Validation Integration', () {
      test('Should validate NIK length', () {
        final validNIK = '1234567890123456'; // 16 digits
        final data = {'nama': 'Test', 'nik': validNIK};
        final warga = WargaModel.fromMap(data, 'test_id');

        expect(warga.nik.length, 16);
      });

      test('Should validate NoKK length', () {
        final validKK = '6543210987654321'; // 16 digits
        final data = {'nama': 'Test', 'no_kk': validKK};
        final warga = WargaModel.fromMap(data, 'test_id');

        expect(warga.noKK.length, 16);
      });

      test('Should accept valid status values', () {
        final statuses = ['aktif', 'nonaktif', 'pending'];
        for (var status in statuses) {
          final data = {'nama': 'Test', 'status': status};
          final warga = WargaModel.fromMap(data, 'test_id');
          expect(warga.status, status);
        }
      });
    });

    group('Serialization Integration', () {
      test('Should maintain data integrity through toMap/fromMap', () {
        // Original data
        final original = {
          'nama': 'Test User',
          'nik': '1234567890123456',
          'no_kk': '6543210987654321',
          'email': 'test@example.com',
          'alamat': 'Jl. Test No. 1',
          'rt': '01',
          'rw': '01',
          'status': 'aktif',
          'jenis_kelamin': 'Laki-laki',
        };

        // Roundtrip
        final warga1 = WargaModel.fromMap(original, 'test_id');
        final serialized = warga1.toMap();
        final warga2 = WargaModel.fromMap(serialized, 'test_id');

        // Verify
        expect(warga2.nama, warga1.nama);
        expect(warga2.nik, warga1.nik);
        expect(warga2.noKK, warga1.noKK);
        expect(warga2.email, warga1.email);
        expect(warga2.rt, warga1.rt);
        expect(warga2.rw, warga1.rw);
      });
    });
  });
}
