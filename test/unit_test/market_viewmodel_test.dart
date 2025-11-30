import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:jawara_kel3/view_models/market_viewmodel.dart';
import 'package:jawara_kel3/services/marketplace_service.dart';
import 'package:jawara_kel3/models/marketplace_model.dart';

// Generate mocks with: flutter pub run build_runner build
@GenerateMocks([MarketplaceService])
import 'market_viewmodel_test.mocks.dart';

void main() {
  group('MarketViewModel Tests', () {
    late MarketViewModel viewModel;
    late MockMarketplaceService mockService;

    setUp(() {
      mockService = MockMarketplaceService();
      viewModel = MarketViewModel(marketService: mockService);
    });

    group('State Management', () {
      test('Initial state should be correct', () {
        expect(viewModel.currentIndex, 3);
        expect(viewModel.selectedCategory, 'Semua');
        expect(viewModel.categories.length, 5);
      });

      test('setCurrentIndex should update index and notify listeners', () {
        // Arrange
        int listenerCallCount = 0;
        viewModel.addListener(() => listenerCallCount++);

        // Act
        viewModel.setCurrentIndex(2);

        // Assert
        expect(viewModel.currentIndex, 2);
        expect(listenerCallCount, 1);
      });

      test('setSelectedCategory should update category and notify', () {
        // Arrange
        int listenerCallCount = 0;
        viewModel.addListener(() => listenerCallCount++);

        // Act
        viewModel.setSelectedCategory('Makanan');

        // Assert
        expect(viewModel.selectedCategory, 'Makanan');
        expect(listenerCallCount, 1);
      });
    });

    group('Filter Products', () {
      final mockProducts = [
        MarketplaceModel(
          id: '1',
          penjualId: 'p1',
          namaPenjual: 'Bu Siti',
          namaProduk: 'Nasi Goreng',
          deskripsi: 'Enak',
          harga: 15000,
          kategori: 'Makanan',
          fotoUrl: 'url1',
          rating: 4.5,
        ),
        MarketplaceModel(
          id: '2',
          penjualId: 'p2',
          namaPenjual: 'Pak Budi',
          namaProduk: 'Es Teh',
          deskripsi: 'Segar',
          harga: 5000,
          kategori: 'Minuman',
          fotoUrl: 'url2',
          rating: 4.0,
        ),
        MarketplaceModel(
          id: '3',
          penjualId: 'p1',
          namaPenjual: 'Bu Siti',
          namaProduk: 'Soto Ayam',
          deskripsi: 'Hangat',
          harga: 18000,
          kategori: 'Makanan',
          fotoUrl: 'url3',
          rating: 4.8,
        ),
      ];

      test('Should return all products when category is "Semua"', () {
        // Arrange
        viewModel.setSelectedCategory('Semua');

        // Act
        final filtered = viewModel.filterProdukList(mockProducts, '');

        // Assert
        expect(filtered.length, 3);
      });

      test('Should filter by category', () {
        // Arrange
        viewModel.setSelectedCategory('Makanan');

        // Act
        final filtered = viewModel.filterProdukList(mockProducts, '');

        // Assert
        expect(filtered.length, 2);
        expect(filtered.every((p) => p.kategori == 'Makanan'), true);
      });

      test('Should filter by search query (product name)', () {
        // Act
        final filtered = viewModel.filterProdukList(mockProducts, 'nasi');

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaProduk, 'Nasi Goreng');
      });

      test('Should filter by search query (seller name)', () {
        // Act
        final filtered = viewModel.filterProdukList(mockProducts, 'budi');

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaPenjual, 'Pak Budi');
      });

      test('Should apply both category and search filters', () {
        // Arrange
        viewModel.setSelectedCategory('Makanan');

        // Act
        final filtered = viewModel.filterProdukList(mockProducts, 'soto');

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaProduk, 'Soto Ayam');
      });

      test('Should be case-insensitive for search', () {
        // Act
        final filtered = viewModel.filterProdukList(mockProducts, 'NASI');

        // Assert
        expect(filtered.length, 1);
      });

      test('Should return empty list when no matches', () {
        // Act
        final filtered = viewModel.filterProdukList(mockProducts, 'pizza');

        // Assert
        expect(filtered, isEmpty);
      });
    });

    group('Kategori Mapping', () {
      test('Should map Indonesian category to English', () {
        expect(viewModel.mapKategoriToEnglish('Makanan'), 'food');
        expect(viewModel.mapKategoriToEnglish('Minuman'), 'drink');
        expect(viewModel.mapKategoriToEnglish('Jasa'), 'service');
        expect(viewModel.mapKategoriToEnglish('Kebutuhan'), 'needs');
      });

      test('Should return default "food" for unknown category', () {
        expect(viewModel.mapKategoriToEnglish('Unknown'), 'food');
      });
    });
  });
}
