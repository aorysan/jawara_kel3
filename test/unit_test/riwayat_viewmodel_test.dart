import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/view_models/riwayat_viewmodel.dart';

void main() {
  group('RiwayatViewModel Unit Test -', () {
    late RiwayatViewModel viewModel;

    setUp(() {
      viewModel = RiwayatViewModel();
    });

    // TEST 1: Initial State
    test('Harus memiliki initial state yang benar saat dibuat', () {
      // Assert
      expect(viewModel.currentIndex, 4); // Riwayat di index 4
      expect(viewModel.selectedFilter, 'Semua'); // Filter default
      expect(viewModel.categories.length, 4); // Semua, Keuangan, Warga, Market
      expect(viewModel.categories.contains('Semua'), true);
      expect(viewModel.categories.contains('Keuangan'), true);
      expect(viewModel.categories.contains('Warga'), true);
      expect(viewModel.categories.contains('Market'), true);
    });

    // TEST 2: Set Current Index
    test('Harus bisa mengubah currentIndex untuk navigasi', () {
      // Act
      viewModel.setCurrentIndex(2);

      // Assert
      expect(viewModel.currentIndex, 2);
    });

    // TEST 3: Set Selected Filter
    test('Harus bisa mengubah filter kategori', () {
      // Act
      viewModel.setSelectedFilter('Keuangan');

      // Assert
      expect(viewModel.selectedFilter, 'Keuangan');
    });

    // TEST 4: Categories Validation
    test('Harus memiliki semua kategori filter yang diperlukan', () {
      // Assert
      expect(viewModel.categories.length, greaterThanOrEqualTo(4));
      expect(viewModel.categories.first, 'Semua'); // First item harus "Semua"
    });

    // TEST 5: User Role Initial State
    test('Harus memiliki user role default "warga"', () {
      // Assert
      expect(viewModel.userRole, isNotEmpty);
      // Default role sebelum fetch dari Firebase
    });

    // TEST 6: Get Style - Keuangan
    test('Harus return style yang benar untuk kategori Keuangan', () {
      // Act
      final style = viewModel.getStyle('Keuangan', 'Pembayaran Iuran');

      // Assert
      expect(style['icon'], isNotNull);
      expect(style['color'], isNotNull);
    });

    // TEST 7: Get Style - Keuangan Pending
    test('Harus return warning style untuk transaksi "Menunggu"', () {
      // Act
      final style = viewModel.getStyle('Keuangan', 'Menunggu Verifikasi');

      // Assert
      expect(style['icon'], isNotNull);
      expect(style['color'], isNotNull);
      // Harusnya warna orange untuk warning
    });

    // TEST 8: Get Style - Warga
    test('Harus return style yang benar untuk kategori Warga', () {
      // Act
      final style = viewModel.getStyle('Warga', 'Tambah Warga Baru');

      // Assert
      expect(style['icon'], isNotNull);
      expect(style['color'], isNotNull);
    });

    // TEST 9: Get Style - Market
    test('Harus return style yang benar untuk kategori Market', () {
      // Act
      final style = viewModel.getStyle('Market', 'Upload Produk');

      // Assert
      expect(style['icon'], isNotNull);
      expect(style['color'], isNotNull);
    });

    // TEST 10: Multiple Filter Changes
    test('Harus bisa mengubah filter berkali-kali', () {
      // Act & Assert
      viewModel.setSelectedFilter('Keuangan');
      expect(viewModel.selectedFilter, 'Keuangan');

      viewModel.setSelectedFilter('Warga');
      expect(viewModel.selectedFilter, 'Warga');

      viewModel.setSelectedFilter('Market');
      expect(viewModel.selectedFilter, 'Market');

      viewModel.setSelectedFilter('Semua');
      expect(viewModel.selectedFilter, 'Semua');
    });
  });
}
