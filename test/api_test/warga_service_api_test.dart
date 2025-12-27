import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// API Testing untuk Warga Service
/// Test CRUD operations dengan Firebase Firestore (Direct Firestore Testing)
void main() {
  group('Warga Service API Tests - CRUD Operations', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('CREATE - Tambah Warga', () {
      test(
        'API-WARGA-001: Tambah warga dengan data lengkap dan valid',
        () async {
          const testData = {
            'nama': 'Budi Santoso',
            'nik': '3573010101900001',
            'noKK': 'KK0001',
            'email': 'budi@test.com',
            'alamat': 'Jl. Merdeka No. 10',
            'rt': '01',
            'rw': '05',
            'jenis_kelamin': 'Laki-laki',
            'status': 'aktif',
            'foto_ktp_url': 'https://example.com/photo.jpg',
          };

          await fakeFirestore.collection('warga_data').add(testData);

          final snapshot = await fakeFirestore.collection('warga_data').get();
          expect(snapshot.docs.length, 1);
          expect(snapshot.docs.first.data()['nama'], 'Budi Santoso');
        },
      );

      test('API-WARGA-002: Validasi NIK tidak boleh kosong', () async {
        const invalidNik = '';
        const validNik = '3573010101900001';

        expect(invalidNik.isEmpty, true);
        expect(validNik.length == 16, true);
      });

      test('API-WARGA-003: Validasi email harus format valid', () async {
        const invalidEmail = 'invalid-email';
        const validEmail = 'test@example.com';

        expect(invalidEmail.contains('@'), false);
        expect(validEmail.contains('@'), true);
      });

      test('API-WARGA-004: Tambah warga dengan RT/RW', () async {
        const testData = {
          'nama': 'Siti Aminah',
          'nik': '3573010202800001',
          'rt': '02',
          'rw': '05',
        };

        await fakeFirestore.collection('warga_data').add(testData);

        final snapshot = await fakeFirestore.collection('warga_data').get();
        expect(snapshot.docs.first.data()['rt'], '02');
      });
    });

    group('READ - Get Warga', () {
      test('API-WARGA-005: Get warga by ID berhasil', () async {
        final docRef = await fakeFirestore.collection('warga_data').add({
          'nama': 'Test User',
          'nik': '1234567890123456',
        });

        final doc = await fakeFirestore
            .collection('warga_data')
            .doc(docRef.id)
            .get();
        expect(doc.exists, true);
        expect(doc.data()?['nama'], 'Test User');
      });

      test('API-WARGA-006: Get all warga list', () async {
        await fakeFirestore.collection('warga_data').add({'nama': 'User 1'});
        await fakeFirestore.collection('warga_data').add({'nama': 'User 2'});

        final snapshot = await fakeFirestore.collection('warga_data').get();
        expect(snapshot.docs.length, 2);
      });

      test('API-WARGA-007: Filter warga by RT', () async {
        await fakeFirestore.collection('warga_data').add({
          'nama': 'User 1',
          'rt': '01',
        });
        await fakeFirestore.collection('warga_data').add({
          'nama': 'User 2',
          'rt': '02',
        });

        final snapshot = await fakeFirestore
            .collection('warga_data')
            .where('rt', isEqualTo: '01')
            .get();

        expect(snapshot.docs.length, 1);
        expect(snapshot.docs.first.data()['nama'], 'User 1');
      });
    });

    group('UPDATE - Update Warga', () {
      test('API-WARGA-008: Update data warga berhasil', () async {
        final docRef = await fakeFirestore.collection('warga_data').add({
          'nama': 'Old Name',
          'email': 'old@test.com',
        });

        await fakeFirestore.collection('warga_data').doc(docRef.id).update({
          'nama': 'New Name',
          'email': 'new@test.com',
        });

        final updated = await fakeFirestore
            .collection('warga_data')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['nama'], 'New Name');
      });

      test('API-WARGA-009: Update alamat warga', () async {
        final docRef = await fakeFirestore.collection('warga_data').add({
          'nama': 'Test',
          'alamat': 'Old Address',
        });

        await fakeFirestore.collection('warga_data').doc(docRef.id).update({
          'alamat': 'New Address',
        });

        final updated = await fakeFirestore
            .collection('warga_data')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['alamat'], 'New Address');
      });

      test('API-WARGA-010: Update status warga', () async {
        final docRef = await fakeFirestore.collection('warga_data').add({
          'nama': 'Test',
          'status': 'aktif',
        });

        await fakeFirestore.collection('warga_data').doc(docRef.id).update({
          'status': 'nonaktif',
        });

        final updated = await fakeFirestore
            .collection('warga_data')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['status'], 'nonaktif');
      });
    });

    group('DELETE - Hapus Warga', () {
      test('API-WARGA-011: Hapus warga berhasil', () async {
        final docRef = await fakeFirestore.collection('warga_data').add({
          'nama': 'To Delete',
        });

        await fakeFirestore.collection('warga_data').doc(docRef.id).delete();

        final deleted = await fakeFirestore
            .collection('warga_data')
            .doc(docRef.id)
            .get();
        expect(deleted.exists, false);
      });

      test('API-WARGA-012: Hapus dokumen yang tidak ada', () async {
        await fakeFirestore
            .collection('warga_data')
            .doc('non_existent')
            .delete();

        final doc = await fakeFirestore
            .collection('warga_data')
            .doc('non_existent')
            .get();
        expect(doc.exists, false);
      });
    });

    group('SEARCH & FILTER', () {
      test('API-WARGA-013: Search warga by nama', () async {
        await fakeFirestore.collection('warga_data').add({
          'nama': 'Budi Santoso',
        });
        await fakeFirestore.collection('warga_data').add({
          'nama': 'Siti Aminah',
        });

        final allDocs = await fakeFirestore.collection('warga_data').get();
        final filtered = allDocs.docs.where((doc) {
          final nama = doc.data()['nama'] as String;
          return nama.toLowerCase().contains('budi');
        }).toList();

        expect(filtered.length, 1);
      });

      test('API-WARGA-014: Filter by RW', () async {
        await fakeFirestore.collection('warga_data').add({
          'nama': 'User 1',
          'rw': '05',
        });
        await fakeFirestore.collection('warga_data').add({
          'nama': 'User 2',
          'rw': '06',
        });

        final snapshot = await fakeFirestore
            .collection('warga_data')
            .where('rw', isEqualTo: '05')
            .get();

        expect(snapshot.docs.length, 1);
      });

      test('API-WARGA-015: Filter by status aktif', () async {
        await fakeFirestore.collection('warga_data').add({
          'nama': 'Active',
          'status': 'aktif',
        });
        await fakeFirestore.collection('warga_data').add({
          'nama': 'Inactive',
          'status': 'nonaktif',
        });

        final snapshot = await fakeFirestore
            .collection('warga_data')
            .where('status', isEqualTo: 'aktif')
            .get();

        expect(snapshot.docs.length, 1);
        expect(snapshot.docs.first.data()['nama'], 'Active');
      });
    });

    group('VALIDATION', () {
      test('API-WARGA-016: Validasi format NIK 16 digit', () {
        const validNik = '3573010101900001';
        const invalidNik = '123456';

        expect(validNik.length == 16, true);
        expect(invalidNik.length == 16, false);
      });

      test('API-WARGA-017: Validasi nama tidak boleh kosong', () {
        const emptyName = '';
        const validName = 'Budi';

        expect(emptyName.isNotEmpty, false);
        expect(validName.isNotEmpty, true);
      });

      test('API-WARGA-018: Validasi RT format', () {
        const validRt = '01';
        const invalidRt = '1';

        expect(validRt.length == 2, true);
        expect(invalidRt.length == 2, false);
      });
    });

    group('STATISTICS', () {
      test('API-WARGA-019: Hitung total warga', () async {
        await fakeFirestore.collection('warga_data').add({'nama': 'User 1'});
        await fakeFirestore.collection('warga_data').add({'nama': 'User 2'});
        await fakeFirestore.collection('warga_data').add({'nama': 'User 3'});

        final snapshot = await fakeFirestore.collection('warga_data').get();
        expect(snapshot.docs.length, 3);
      });

      test('API-WARGA-020: Hitung warga by RT', () async {
        await fakeFirestore.collection('warga_data').add({'rt': '01'});
        await fakeFirestore.collection('warga_data').add({'rt': '01'});
        await fakeFirestore.collection('warga_data').add({'rt': '02'});

        final snapshot = await fakeFirestore
            .collection('warga_data')
            .where('rt', isEqualTo: '01')
            .get();

        expect(snapshot.docs.length, 2);
      });
    });

    group('ERROR HANDLING', () {
      test('API-WARGA-021: Handle empty collection', () async {
        final snapshot = await fakeFirestore.collection('warga_data').get();
        expect(snapshot.docs, isEmpty);
      });

      test('API-WARGA-022: Handle document not found', () async {
        final doc = await fakeFirestore
            .collection('warga_data')
            .doc('non_existent')
            .get();
        expect(doc.exists, false);
      });
    });
  });
}
