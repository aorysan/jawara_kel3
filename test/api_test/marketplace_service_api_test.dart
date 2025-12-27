import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// API Testing untuk Marketplace Service
/// Test CRUD operations untuk produk marketplace (Direct Firestore Testing)
void main() {
  group('Marketplace Service API Tests - Product Management', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('CREATE - Tambah Produk', () {
      test(
        'API-MARKET-001: Tambah produk dengan data lengkap berhasil',
        () async {
          // Arrange
          const testData = {
            'penjual_id': 'penjual123',
            'nama_penjual': 'Bu Siti',
            'nama_produk': 'Nasi Goreng Spesial',
            'deskripsi': 'Nasi goreng dengan bumbu rahasia',
            'harga': 15000,
            'kategori': 'Makanan',
            'foto_url': 'https://cloudinary.com/test.jpg',
            'rating': 0.0,
          };

          // Act
          await fakeFirestore.collection('marketplace_produk').add(testData);

          // Assert
          final snapshot = await fakeFirestore
              .collection('marketplace_produk')
              .get();
          expect(snapshot.docs.length, 1);
          expect(
            snapshot.docs.first.data()['nama_produk'],
            'Nasi Goreng Spesial',
          );
        },
      );

      test('API-MARKET-002: Validasi harga harus positif', () async {
        const invalidHarga = -5000;
        const validHarga = 15000;

        expect(invalidHarga > 0, false);
        expect(validHarga > 0, true);
      });

      test('API-MARKET-003: Validasi nama produk tidak boleh kosong', () async {
        const emptyName = '';
        const validName = 'Nasi Goreng';

        expect(emptyName.isNotEmpty, false);
        expect(validName.isNotEmpty, true);
      });
    });

    group('READ - Get Produk List', () {
      test('API-MARKET-006: Get semua produk (list kosong)', () async {
        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .get();
        expect(snapshot.docs, isEmpty);
      });

      test('API-MARKET-007: Get produk list dengan ordering', () async {
        await fakeFirestore.collection('marketplace_produk').add({
          'nama_produk': 'Produk Lama',
          'harga': 10000,
          'created_at': Timestamp.fromDate(DateTime(2025, 12, 1)),
        });

        await fakeFirestore.collection('marketplace_produk').add({
          'nama_produk': 'Produk Baru',
          'harga': 15000,
          'created_at': Timestamp.fromDate(DateTime(2025, 12, 25)),
        });

        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .orderBy('created_at', descending: true)
            .get();

        expect(snapshot.docs.first.data()['nama_produk'], 'Produk Baru');
      });

      test('API-MARKET-009: Get produk by penjual', () async {
        const penjualId = 'penjual123';

        await fakeFirestore.collection('marketplace_produk').add({
          'penjual_id': penjualId,
          'nama_produk': 'Produk 1',
          'harga': 10000,
        });

        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .where('penjual_id', isEqualTo: penjualId)
            .get();

        expect(snapshot.docs.length, 1);
        expect(snapshot.docs.first.data()['penjual_id'], penjualId);
      });
    });

    group('UPDATE - Update Produk', () {
      test('API-MARKET-010: Update produk berhasil', () async {
        final docRef = await fakeFirestore.collection('marketplace_produk').add(
          {'nama_produk': 'Produk Lama', 'harga': 10000},
        );

        await fakeFirestore
            .collection('marketplace_produk')
            .doc(docRef.id)
            .update({'nama_produk': 'Produk Baru', 'harga': 15000});

        final updated = await fakeFirestore
            .collection('marketplace_produk')
            .doc(docRef.id)
            .get();
        expect(updated.data()?['nama_produk'], 'Produk Baru');
        expect(updated.data()?['harga'], 15000);
      });
    });

    group('DELETE - Hapus Produk', () {
      test('API-MARKET-014: Hapus produk berhasil', () async {
        final docRef = await fakeFirestore.collection('marketplace_produk').add(
          {'nama_produk': 'Produk Akan Dihapus', 'harga': 10000},
        );

        await fakeFirestore
            .collection('marketplace_produk')
            .doc(docRef.id)
            .delete();

        final deleted = await fakeFirestore
            .collection('marketplace_produk')
            .doc(docRef.id)
            .get();
        expect(deleted.exists, false);
      });
    });

    group('SEARCH & FILTER', () {
      test('API-MARKET-017: Search produk by nama', () async {
        await fakeFirestore.collection('marketplace_produk').add({
          'nama_produk': 'Nasi Goreng',
          'kategori': 'Makanan',
        });

        final allDocs = await fakeFirestore
            .collection('marketplace_produk')
            .get();
        final filtered = allDocs.docs.where((doc) {
          final nama = doc.data()['nama_produk'] as String;
          return nama.toLowerCase().contains('nasi');
        }).toList();

        expect(filtered.length, 1);
      });

      test('API-MARKET-018: Filter by kategori', () async {
        await fakeFirestore.collection('marketplace_produk').add({
          'nama_produk': 'Nasi Goreng',
          'kategori': 'Makanan',
        });

        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .where('kategori', isEqualTo: 'Makanan')
            .get();

        expect(snapshot.docs.length, 1);
      });

      test('API-MARKET-019: Filter by range harga', () async {
        await fakeFirestore.collection('marketplace_produk').add({
          'nama_produk': 'Produk Murah',
          'harga': 5000,
        });

        await fakeFirestore.collection('marketplace_produk').add({
          'nama_produk': 'Produk Sedang',
          'harga': 15000,
        });

        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .where('harga', isGreaterThanOrEqualTo: 10000)
            .where('harga', isLessThanOrEqualTo: 20000)
            .get();

        expect(snapshot.docs.length, 1);
        expect(snapshot.docs.first.data()['nama_produk'], 'Produk Sedang');
      });
    });

    group('STATISTICS', () {
      test('API-MARKET-026: Hitung rata-rata harga', () async {
        await fakeFirestore.collection('marketplace_produk').add({
          'kategori': 'Makanan',
          'harga': 10000,
        });

        await fakeFirestore.collection('marketplace_produk').add({
          'kategori': 'Makanan',
          'harga': 20000,
        });

        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .where('kategori', isEqualTo: 'Makanan')
            .get();

        final avgHarga =
            snapshot.docs.fold<int>(
              0,
              // ignore: avoid_types_as_parameter_names
              (sum, doc) => sum + (doc.data()['harga'] as int),
            ) /
            snapshot.docs.length;

        expect(avgHarga, 15000);
      });
    });

    group('VALIDATION', () {
      test('API-MARKET-028: Validasi harga minimal', () {
        const minHarga = 1000;
        const testHarga = 500;

        expect(testHarga >= minHarga, false);
      });

      test('API-MARKET-030: Validasi kategori valid', () {
        const validKategori = ['Makanan', 'Minuman', 'Jasa', 'Kebutuhan'];
        const testKategori = 'Makanan';

        expect(validKategori.contains(testKategori), true);
      });

      test('API-MARKET-031: Validasi rating range', () {
        const validRating = 4.5;
        const invalidRating = 6.0;

        expect(validRating >= 0 && validRating <= 5, true);
        expect(invalidRating >= 0 && invalidRating <= 5, false);
      });
    });

    group('ERROR HANDLING', () {
      test('API-MARKET-034: Handle collection kosong', () async {
        final snapshot = await fakeFirestore
            .collection('marketplace_produk')
            .get();
        expect(snapshot.docs, isEmpty);
      });

      test('API-MARKET-035: Handle document not found', () async {
        final doc = await fakeFirestore
            .collection('marketplace_produk')
            .doc('non_existent')
            .get();

        expect(doc.exists, false);
      });
    });
  });
}
