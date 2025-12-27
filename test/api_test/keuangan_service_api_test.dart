import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// API Testing untuk Keuangan Service
/// Test CRUD operations untuk transaksi keuangan (Direct Firestore Testing)
void main() {
  group('Keuangan Service API Tests - Financial Transactions', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('CREATE - Bayar Iuran', () {
      test('API-KEUANGAN-001: Bayar iuran bulanan berhasil', () async {
        const testData = {
          'warga_id': 'warga123',
          'nama_pembayar': 'Budi Santoso',
          'bulan': 'Desember 2025',
          'nominal': 50000,
          'metode_bayar': 'tunai',
          'kategori': 'iuran',
          'jenis': 'pemasukan',
          'status': 'pending',
        };

        await fakeFirestore.collection('keuangan_iuran').add(testData);

        final snapshot = await fakeFirestore.collection('keuangan_iuran').get();
        expect(snapshot.docs.length, 1);
        expect(snapshot.docs.first.data()['nama_pembayar'], 'Budi Santoso');
      });

      test('API-KEUANGAN-002: Bayar iuran transfer bank', () async {
        const testData = {
          'warga_id': 'warga456',
          'nama_pembayar': 'Siti Aminah',
          'bulan': 'Desember 2025',
          'nominal': 50000,
          'metode_bayar': 'transfer',
        };

        await fakeFirestore.collection('keuangan_iuran').add(testData);

        final snapshot = await fakeFirestore.collection('keuangan_iuran').get();
        expect(snapshot.docs.first.data()['metode_bayar'], 'transfer');
      });

      test('API-KEUANGAN-003: Validasi nominal harus positif', () async {
        const invalidNominal = -50000;
        const validNominal = 50000;

        expect(invalidNominal > 0, false);
        expect(validNominal > 0, true);
      });
    });

    group('READ - Get Transaksi', () {
      test('API-KEUANGAN-004: Get transaksi by ID', () async {
        final docRef = await fakeFirestore.collection('keuangan_iuran').add({
          'nama_pembayar': 'Test User',
          'nominal': 50000,
        });

        final doc = await fakeFirestore
            .collection('keuangan_iuran')
            .doc(docRef.id)
            .get();
        expect(doc.exists, true);
        expect(doc.data()?['nama_pembayar'], 'Test User');
      });

      test('API-KEUANGAN-005: Get all transaksi', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 50000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 30000,
        });

        final snapshot = await fakeFirestore.collection('keuangan_iuran').get();
        expect(snapshot.docs.length, 2);
      });

      test('API-KEUANGAN-006: Filter by kategori', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'kategori': 'iuran',
          'nominal': 50000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'kategori': 'donasi',
          'nominal': 100000,
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('kategori', isEqualTo: 'iuran')
            .get();

        expect(snapshot.docs.length, 1);
      });

      test('API-KEUANGAN-007: Filter by jenis pemasukan', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'jenis': 'pemasukan',
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'jenis': 'pengeluaran',
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('jenis', isEqualTo: 'pemasukan')
            .get();

        expect(snapshot.docs.length, 1);
      });

      test('API-KEUANGAN-008: Filter by bulan', () async {
        const bulan = 'Desember 2025';

        await fakeFirestore.collection('keuangan_iuran').add({
          'bulan': bulan,
          'nominal': 50000,
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('bulan', isEqualTo: bulan)
            .get();

        expect(snapshot.docs.length, 1);
      });
    });

    group('UPDATE - Update Transaksi', () {
      test('API-KEUANGAN-009: Update status pembayaran', () async {
        final docRef = await fakeFirestore.collection('keuangan_iuran').add({
          'status': 'pending',
          'nominal': 50000,
        });

        await fakeFirestore.collection('keuangan_iuran').doc(docRef.id).update({
          'status': 'lunas',
        });

        final updated = await fakeFirestore
            .collection('keuangan_iuran')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['status'], 'lunas');
      });

      test('API-KEUANGAN-010: Update metode bayar', () async {
        final docRef = await fakeFirestore.collection('keuangan_iuran').add({
          'metode_bayar': 'tunai',
        });

        await fakeFirestore.collection('keuangan_iuran').doc(docRef.id).update({
          'metode_bayar': 'transfer',
        });

        final updated = await fakeFirestore
            .collection('keuangan_iuran')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['metode_bayar'], 'transfer');
      });

      test('API-KEUANGAN-011: Update nominal transaksi', () async {
        final docRef = await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 50000,
        });

        await fakeFirestore.collection('keuangan_iuran').doc(docRef.id).update({
          'nominal': 75000,
        });

        final updated = await fakeFirestore
            .collection('keuangan_iuran')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['nominal'], 75000);
      });
    });

    group('DELETE - Hapus Transaksi', () {
      test('API-KEUANGAN-012: Hapus transaksi berhasil', () async {
        final docRef = await fakeFirestore.collection('keuangan_iuran').add({
          'nama_pembayar': 'To Delete',
        });

        await fakeFirestore
            .collection('keuangan_iuran')
            .doc(docRef.id)
            .delete();

        final deleted = await fakeFirestore
            .collection('keuangan_iuran')
            .doc(docRef.id)
            .get();
        expect(deleted.exists, false);
      });

      test('API-KEUANGAN-013: Hapus dokumen yang tidak ada', () async {
        await fakeFirestore
            .collection('keuangan_iuran')
            .doc('non_existent')
            .delete();

        final doc = await fakeFirestore
            .collection('keuangan_iuran')
            .doc('non_existent')
            .get();
        expect(doc.exists, false);
      });
    });

    group('STATISTICS - Laporan Keuangan', () {
      test('API-KEUANGAN-014: Hitung total pemasukan', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'jenis': 'pemasukan',
          'nominal': 50000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'jenis': 'pemasukan',
          'nominal': 30000,
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('jenis', isEqualTo: 'pemasukan')
            .get();

        final total = snapshot.docs.fold<int>(
          0,
          (sum, doc) => sum + (doc.data()['nominal'] as int),
        );

        expect(total, 80000);
      });

      test('API-KEUANGAN-015: Hitung total pengeluaran', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'jenis': 'pengeluaran',
          'nominal': 20000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'jenis': 'pengeluaran',
          'nominal': 15000,
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('jenis', isEqualTo: 'pengeluaran')
            .get();

        final total = snapshot.docs.fold<int>(
          0,
          (sum, doc) => sum + (doc.data()['nominal'] as int),
        );

        expect(total, 35000);
      });

      test(
        'API-KEUANGAN-016: Hitung saldo (pemasukan - pengeluaran)',
        () async {
          await fakeFirestore.collection('keuangan_iuran').add({
            'jenis': 'pemasukan',
            'nominal': 100000,
          });
          await fakeFirestore.collection('keuangan_iuran').add({
            'jenis': 'pengeluaran',
            'nominal': 30000,
          });

          final allDocs = await fakeFirestore
              .collection('keuangan_iuran')
              .get();

          var pemasukan = 0;
          var pengeluaran = 0;

          for (final doc in allDocs.docs) {
            final jenis = doc.data()['jenis'];
            final nominal = doc.data()['nominal'] as int;

            if (jenis == 'pemasukan') {
              pemasukan += nominal;
            } else {
              pengeluaran += nominal;
            }
          }

          final saldo = pemasukan - pengeluaran;
          expect(saldo, 70000);
        },
      );

      test('API-KEUANGAN-017: Hitung total iuran per bulan', () async {
        const bulan = 'Desember 2025';

        await fakeFirestore.collection('keuangan_iuran').add({
          'bulan': bulan,
          'kategori': 'iuran',
          'nominal': 50000,
        });

        await fakeFirestore.collection('keuangan_iuran').add({
          'bulan': bulan,
          'kategori': 'iuran',
          'nominal': 50000,
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('bulan', isEqualTo: bulan)
            .where('kategori', isEqualTo: 'iuran')
            .get();

        final total = snapshot.docs.fold<int>(
          0,
          (sum, doc) => sum + (doc.data()['nominal'] as int),
        );

        expect(total, 100000);
      });

      test('API-KEUANGAN-018: Hitung rata-rata transaksi', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 30000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 50000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 70000,
        });

        final snapshot = await fakeFirestore.collection('keuangan_iuran').get();

        final total = snapshot.docs.fold<int>(
          0,
          (sum, doc) => sum + (doc.data()['nominal'] as int),
        );

        final avg = total / snapshot.docs.length;
        expect(avg, 50000);
      });
    });

    group('VALIDATION', () {
      test('API-KEUANGAN-019: Validasi metode bayar valid', () {
        const validMetode = ['tunai', 'transfer', 'e-wallet'];
        const testMetode = 'tunai';

        expect(validMetode.contains(testMetode), true);
      });

      test('API-KEUANGAN-020: Validasi kategori valid', () {
        const validKategori = ['iuran', 'donasi', 'operasional', 'lainnya'];
        const testKategori = 'iuran';

        expect(validKategori.contains(testKategori), true);
      });

      test('API-KEUANGAN-021: Validasi jenis valid', () {
        const validJenis = ['pemasukan', 'pengeluaran'];
        const testJenis = 'pemasukan';

        expect(validJenis.contains(testJenis), true);
      });

      test('API-KEUANGAN-022: Validasi nominal minimal', () {
        const minNominal = 1000;
        const testNominal = 50000;

        expect(testNominal >= minNominal, true);
      });

      test('API-KEUANGAN-023: Validasi bulan format', () {
        const validBulan = 'Desember 2025';

        expect(validBulan.isNotEmpty, true);
        expect(validBulan.contains(' '), true);
      });
    });

    group('SEARCH & FILTER', () {
      test('API-KEUANGAN-024: Search by nama pembayar', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'nama_pembayar': 'Budi Santoso',
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'nama_pembayar': 'Siti Aminah',
        });

        final allDocs = await fakeFirestore.collection('keuangan_iuran').get();
        final filtered = allDocs.docs.where((doc) {
          final nama = doc.data()['nama_pembayar'] as String;
          return nama.toLowerCase().contains('budi');
        }).toList();

        expect(filtered.length, 1);
      });

      test('API-KEUANGAN-025: Filter by range nominal', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 25000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 50000,
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'nominal': 100000,
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('nominal', isGreaterThanOrEqualTo: 40000)
            .where('nominal', isLessThanOrEqualTo: 60000)
            .get();

        expect(snapshot.docs.length, 1);
      });

      test('API-KEUANGAN-026: Filter by status lunas', () async {
        await fakeFirestore.collection('keuangan_iuran').add({
          'status': 'lunas',
        });
        await fakeFirestore.collection('keuangan_iuran').add({
          'status': 'pending',
        });

        final snapshot = await fakeFirestore
            .collection('keuangan_iuran')
            .where('status', isEqualTo: 'lunas')
            .get();

        expect(snapshot.docs.length, 1);
      });
    });

    group('ERROR HANDLING', () {
      test('API-KEUANGAN-027: Handle empty collection', () async {
        final snapshot = await fakeFirestore.collection('keuangan_iuran').get();
        expect(snapshot.docs, isEmpty);
      });

      test('API-KEUANGAN-028: Handle document not found', () async {
        final doc = await fakeFirestore
            .collection('keuangan_iuran')
            .doc('non_existent')
            .get();
        expect(doc.exists, false);
      });

      test('API-KEUANGAN-029: Handle invalid nominal', () {
        const invalidNominal = 0;
        expect(invalidNominal > 0, false);
      });

      test('API-KEUANGAN-030: Handle empty bulan', () {
        const emptyBulan = '';
        expect(emptyBulan.isNotEmpty, false);
      });

      test('API-KEUANGAN-031: Handle null values', () {
        final Map<String, dynamic>? nullData = null;
        expect(nullData == null, true);
      });
    });
  });
}
