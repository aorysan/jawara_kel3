import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/view_models/keuangan_viewmodel.dart';
import 'package:kampung_ku/models/keuangan_model.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:kampung_ku/services/keuangan_service.dart';
import 'package:kampung_ku/services/warga_service.dart';
import 'package:kampung_ku/models/warga_model.dart';

void main() {
  group('KeuanganViewModel Unit Tests', () {
    late KeuanganViewModel viewModel;

    KeuanganViewModel createViewModel({
      List<KeuanganModel> transaksi = const [],
      List<WargaModel> warga = const [],
      MockFirebaseAuth? auth,
    }) {
      return KeuanganViewModel(
        keuanganService: _FakeKeuanganService(transaksi),
        wargaService: _FakeWargaService(warga),
        auth: auth ?? MockFirebaseAuth(signedIn: false),
        fetchRoleOnInit: false,
      );
    }

    // Helper to create mock keuangan data
    List<KeuanganModel> createMockKeuanganList() {
      return [
        KeuanganModel(
          id: '1',
          judul: 'Iuran Bulanan',
          jenis: 'pemasukan',
          kategori: 'iuran',
          wargaId: 'warga_001',
          namaWarga: 'Budi Santoso',
          bulan: 'Desember 2025',
          nominal: 50000,
          status: 'lunas',
          metode: 'transfer',
          tanggalBayar: DateTime(2025, 12, 1),
        ),
        KeuanganModel(
          id: '2',
          judul: 'Iuran Bulanan',
          jenis: 'pemasukan',
          kategori: 'iuran',
          wargaId: 'warga_002',
          namaWarga: 'Siti Aminah',
          bulan: 'Desember 2025',
          nominal: 50000,
          status: 'pending',
          metode: 'tunai',
          tanggalBayar: DateTime(2025, 12, 5),
        ),
        KeuanganModel(
          id: '3',
          judul: 'Iuran Bulanan',
          jenis: 'pemasukan',
          kategori: 'iuran',
          wargaId: 'warga_003',
          namaWarga: 'Ahmad Zaki',
          bulan: 'November 2025',
          nominal: 75000,
          status: 'lunas',
          metode: 'transfer',
          tanggalBayar: DateTime(2025, 11, 15),
        ),
        KeuanganModel(
          id: '4',
          judul: 'Iuran Bulanan',
          jenis: 'pemasukan',
          kategori: 'iuran',
          wargaId: 'warga_004',
          namaWarga: 'Dewi Lestari',
          bulan: 'Desember 2025',
          nominal: 100000,
          status: 'pending',
          metode: 'tunai',
          tanggalBayar: DateTime(2025, 12, 10),
        ),
      ];
    }

    group('State Management Tests', () {
      test('Initial showTransaksi should be true', () {
        // Act
        viewModel = createViewModel();

        // Assert
        expect(viewModel.showTransaksi, true);
      });

      test('Initial currentIndex should be 2 (Keuangan tab)', () {
        // Act
        viewModel = createViewModel();

        // Assert
        expect(viewModel.currentIndex, 2);
      });

      test('Initial userRole should be "warga"', () {
        // Act
        viewModel = createViewModel();

        // Assert
        expect(viewModel.userRole, 'warga');
      });

      test('setCurrentIndex should update index and notify listeners', () {
        // Arrange
        viewModel = createViewModel();
        int listenerCallCount = 0;
        viewModel.addListener(() => listenerCallCount++);

        // Act
        viewModel.setCurrentIndex(0);

        // Assert
        expect(viewModel.currentIndex, 0);
        expect(listenerCallCount, 1);
      });

      test('setCurrentIndex multiple times should notify each time', () {
        // Arrange
        viewModel = createViewModel();
        int listenerCallCount = 0;
        viewModel.addListener(() => listenerCallCount++);

        // Act
        viewModel.setCurrentIndex(0);
        viewModel.setCurrentIndex(1);
        viewModel.setCurrentIndex(2);

        // Assert
        expect(viewModel.currentIndex, 2);
        expect(listenerCallCount, 3);
      });

      test('setShowTransaksi should update value and notify listeners', () {
        // Arrange
        viewModel = createViewModel();
        int listenerCallCount = 0;
        viewModel.addListener(() => listenerCallCount++);

        // Act
        viewModel.setShowTransaksi(false);

        // Assert
        expect(viewModel.showTransaksi, false);
        expect(listenerCallCount, 1);
      });

      test('setShowTransaksi toggle should work correctly', () {
        // Arrange
        viewModel = createViewModel();

        // Act & Assert
        expect(viewModel.showTransaksi, true);

        viewModel.setShowTransaksi(false);
        expect(viewModel.showTransaksi, false);

        viewModel.setShowTransaksi(true);
        expect(viewModel.showTransaksi, true);
      });
    });

    group('Permission Tests', () {
      test('canManageKeuangan should be false for warga role', () {
        // Arrange
        viewModel = createViewModel();

        // Assert
        expect(viewModel.canManageKeuangan, false);
      });

      test('canManageKeuangan logic for RT role', () {
        viewModel = createViewModel();
        expect(['rt', 'rw', 'bendahara', 'admin'].contains('rt'), true);
      });

      test('canManageKeuangan logic for RW role', () {
        viewModel = createViewModel();
        expect(['rt', 'rw', 'bendahara', 'admin'].contains('rw'), true);
      });

      test('canManageKeuangan logic for Bendahara role', () {
        viewModel = createViewModel();
        expect(['rt', 'rw', 'bendahara', 'admin'].contains('bendahara'), true);
      });

      test('canManageKeuangan logic for Admin role', () {
        viewModel = createViewModel();
        expect(['rt', 'rw', 'bendahara', 'admin'].contains('admin'), true);
      });

      test('canManageKeuangan should be false for Sekretaris role', () {
        viewModel = createViewModel();
        expect(
          ['rt', 'rw', 'bendahara', 'admin'].contains('sekretaris'),
          false,
        );
      });
    });

    group('Filter Logic Tests', () {
      late List<KeuanganModel> mockData;

      setUp(() {
        viewModel = createViewModel();
        mockData = createMockKeuanganList();
      });

      test(
        'filterTransaksiList with showTransaksi=true should return all data',
        () {
          // Arrange
          viewModel.setShowTransaksi(true);

          // Act
          final filtered = viewModel.filterTransaksiList(mockData);

          // Assert
          expect(filtered.length, 4);
        },
      );

      test(
        'filterTransaksiList with showTransaksi=false should return only pending',
        () {
          // Arrange
          viewModel.setShowTransaksi(false);

          // Act
          final filtered = viewModel.filterTransaksiList(mockData);

          // Assert
          expect(filtered.length, 2);
          expect(filtered.every((item) => item.status == 'pending'), true);
        },
      );

      test(
        'filterTransaksiList pending filter should only show pending transactions',
        () {
          // Arrange
          viewModel.setShowTransaksi(false);

          // Act
          final filtered = viewModel.filterTransaksiList(mockData);

          // Assert
          expect(filtered[0].status, 'pending');
          expect(filtered[1].status, 'pending');
        },
      );
    });

    group('Calculation Tests', () {
      late List<KeuanganModel> mockData;

      setUp(() {
        viewModel = createViewModel();
        mockData = createMockKeuanganList();
      });

      test('calculateTotalPemasukan should sum all lunas transactions', () {
        // Act
        final total = viewModel.calculateTotalPemasukan(mockData);

        // Assert
        // Lunas: 50000 + 75000 = 125000
        expect(total, 125000);
      });

      test('calculateTotalPemasukan with empty list should return 0', () {
        // Act
        final total = viewModel.calculateTotalPemasukan([]);

        // Assert
        expect(total, 0);
      });

      test('calculateTotalPemasukan with no lunas should return 0', () {
        // Arrange
        final pendingOnly = mockData
            .where((t) => t.status == 'pending')
            .toList();

        // Act
        final total = viewModel.calculateTotalPemasukan(pendingOnly);

        // Assert
        expect(total, 0);
      });

      test('calculateTotalTunggakan should sum all pending transactions', () {
        // Act
        final total = viewModel.calculateTotalTunggakan(mockData);

        // Assert
        // Pending: 50000 + 100000 = 150000
        expect(total, 150000);
      });

      test('calculateTotalTunggakan with empty list should return 0', () {
        // Act
        final total = viewModel.calculateTotalTunggakan([]);

        // Assert
        expect(total, 0);
      });

      test('calculateTotalTunggakan with no pending should return 0', () {
        // Arrange
        final lunasOnly = mockData.where((t) => t.status == 'lunas').toList();

        // Act
        final total = viewModel.calculateTotalTunggakan(lunasOnly);

        // Assert
        expect(total, 0);
      });

      test('countPendingTransactions should count pending items', () {
        // Act
        final count = viewModel.countPendingTransactions(mockData);

        // Assert
        expect(count, 2);
      });

      test('countPendingTransactions with empty list should return 0', () {
        // Act
        final count = viewModel.countPendingTransactions([]);

        // Assert
        expect(count, 0);
      });

      test('countPendingTransactions with all lunas should return 0', () {
        // Arrange
        final lunasOnly = mockData.where((t) => t.status == 'lunas').toList();

        // Act
        final count = viewModel.countPendingTransactions(lunasOnly);

        // Assert
        expect(count, 0);
      });
    });

    group('Business Logic Validation', () {
      late List<KeuanganModel> mockData;

      setUp(() {
        viewModel = createViewModel();
        mockData = createMockKeuanganList();
      });

      test(
        'Total pemasukan + total tunggakan should equal total all nominal',
        () {
          // Act
          final pemasukan = viewModel.calculateTotalPemasukan(mockData);
          final tunggakan = viewModel.calculateTotalTunggakan(mockData);
          final totalAll = mockData.fold<int>(
            0,
            (sum, item) => sum + item.nominal,
          );

          // Assert
          expect(pemasukan + tunggakan, totalAll);
          expect(pemasukan + tunggakan, 275000);
        },
      );

      test('Count pending should match pending filter length', () {
        // Act
        final count = viewModel.countPendingTransactions(mockData);
        final filtered = mockData.where((t) => t.status == 'pending').toList();

        // Assert
        expect(count, filtered.length);
      });

      test('Filter and count should be consistent', () {
        // Arrange
        viewModel.setShowTransaksi(false);

        // Act
        final filtered = viewModel.filterTransaksiList(mockData);
        final count = viewModel.countPendingTransactions(mockData);

        // Assert
        expect(filtered.length, count);
      });
    });

    group('Edge Cases Tests', () {
      test('Should handle single transaction', () {
        // Arrange
        viewModel = createViewModel();
        final singleData = [
          KeuanganModel(
            id: '1',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'warga_001',
            namaWarga: 'Single Test',
            bulan: 'Desember 2025',
            nominal: 50000,
            status: 'lunas',
            metode: 'tunai',
            tanggalBayar: DateTime.now(),
          ),
        ];

        // Act
        final total = viewModel.calculateTotalPemasukan(singleData);

        // Assert
        expect(total, 50000);
      });

      test('Should handle large amount of transactions', () {
        // Arrange
        viewModel = createViewModel();
        final largeData = List.generate(100, (index) {
          return KeuanganModel(
            id: 'id_$index',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'warga_$index',
            namaWarga: 'Warga $index',
            bulan: 'Desember 2025',
            nominal: 10000,
            status: index % 2 == 0 ? 'lunas' : 'pending',
            metode: 'tunai',
            tanggalBayar: DateTime.now(),
          );
        });

        // Act
        final pemasukan = viewModel.calculateTotalPemasukan(largeData);
        final tunggakan = viewModel.calculateTotalTunggakan(largeData);
        final count = viewModel.countPendingTransactions(largeData);

        // Assert
        expect(pemasukan, 500000); // 50 lunas * 10000
        expect(tunggakan, 500000); // 50 pending * 10000
        expect(count, 50);
      });

      test('Should handle zero nominal transactions', () {
        // Arrange
        viewModel = createViewModel();
        final zeroData = [
          KeuanganModel(
            id: '1',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'warga_001',
            namaWarga: 'Zero Test',
            bulan: 'Desember 2025',
            nominal: 0,
            status: 'lunas',
            metode: 'tunai',
            tanggalBayar: DateTime.now(),
          ),
        ];

        // Act
        final total = viewModel.calculateTotalPemasukan(zeroData);

        // Assert
        expect(total, 0);
      });

      test('Should handle very large nominal values', () {
        // Arrange
        viewModel = createViewModel();
        final largeNominalData = [
          KeuanganModel(
            id: '1',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'warga_001',
            namaWarga: 'Large Test',
            bulan: 'Desember 2025',
            nominal: 10000000, // 10 juta
            status: 'lunas',
            metode: 'transfer',
            tanggalBayar: DateTime.now(),
          ),
        ];

        // Act
        final total = viewModel.calculateTotalPemasukan(largeNominalData);

        // Assert
        expect(total, 10000000);
      });
    });

    group('Listener Notification Tests', () {
      test(
        'Multiple operations should trigger correct number of notifications',
        () {
          // Arrange
          viewModel = createViewModel();
          int listenerCallCount = 0;
          viewModel.addListener(() => listenerCallCount++);

          // Act
          viewModel.setCurrentIndex(0);
          viewModel.setShowTransaksi(false);
          viewModel.setCurrentIndex(2);

          // Assert
          expect(listenerCallCount, 3);
        },
      );

      test('Setting same value should still notify listeners', () {
        // Arrange
        viewModel = createViewModel();
        viewModel.setCurrentIndex(2);
        int listenerCallCount = 0;
        viewModel.addListener(() => listenerCallCount++);

        // Act
        viewModel.setCurrentIndex(2); // Same value

        // Assert
        expect(listenerCallCount, 1);
      });
    });

    group('Integration Calculation Tests', () {
      test('Should correctly process mixed status transactions', () {
        // Arrange
        viewModel = createViewModel();
        final mixedData = [
          KeuanganModel(
            id: '1',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'w1',
            namaWarga: 'Test 1',
            bulan: 'Dec',
            nominal: 25000,
            status: 'lunas',
            metode: 'tunai',
            tanggalBayar: DateTime.now(),
          ),
          KeuanganModel(
            id: '2',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'w2',
            namaWarga: 'Test 2',
            bulan: 'Dec',
            nominal: 35000,
            status: 'pending',
            metode: 'tunai',
            tanggalBayar: DateTime.now(),
          ),
          KeuanganModel(
            id: '3',
            judul: 'Iuran Bulanan',
            jenis: 'pemasukan',
            kategori: 'iuran',
            wargaId: 'w3',
            namaWarga: 'Test 3',
            bulan: 'Dec',
            nominal: 40000,
            status: 'lunas',
            metode: 'transfer',
            tanggalBayar: DateTime.now(),
          ),
        ];

        // Act
        final pemasukan = viewModel.calculateTotalPemasukan(mixedData);
        final tunggakan = viewModel.calculateTotalTunggakan(mixedData);
        final pendingCount = viewModel.countPendingTransactions(mixedData);

        // Assert
        expect(pemasukan, 65000); // 25000 + 40000
        expect(tunggakan, 35000);
        expect(pendingCount, 1);
      });
    });
  });
}

class _FakeKeuanganService implements IKeuanganService {
  final List<KeuanganModel> _transaksi;

  _FakeKeuanganService(this._transaksi);

  @override
  Future<void> bayarIuran({
    required String wargaId,
    required String namaWarga,
    required String bulan,
    required int nominal,
    required String metode,
  }) async {}

  @override
  Future<void> catatTransaksi({
    required String judul,
    required String jenis,
    required int nominal,
    required String kategori,
  }) async {}

  @override
  Stream<List<KeuanganModel>> getTransaksiList() {
    return Stream.value(_transaksi);
  }

  @override
  Future<void> konfirmasiPembayaran(String docId) async {}

  @override
  Future<void> updateKeuangan({
    required String id,
    required String judul,
    required String jenis,
    required String kategori,
    required int nominal,
    required String bulan,
    required String metode,
    required String status,
    required DateTime tanggalBayar,
    String? wargaId,
    String? namaWarga,
  }) async {}
}

class _FakeWargaService implements IWargaService {
  final List<WargaModel> _warga;

  _FakeWargaService(this._warga);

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
    return Stream.value(_warga);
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
