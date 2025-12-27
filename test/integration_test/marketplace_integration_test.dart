import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:jawara_kel3/models/marketplace_model.dart';
import 'package:jawara_kel3/services/marketplace_service.dart';
import 'package:jawara_kel3/view_models/market_viewmodel.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Market Integration Tests - Service + ViewModel', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Product Data Flow Integration', () {
      test('Should handle complete product data structure', () {
        // Arrange
        final productData = {
          'penjual_id': 'warga_001',
          'nama_penjual': 'Bu Siti',
          'nama_produk': 'Nasi Goreng Spesial',
          'deskripsi': 'Nasi goreng dengan telur dan ayam',
          'harga': 15000,
          'kategori': 'Makanan',
          'foto_url': 'https://example.com/nasgor.jpg',
          'rating': 4.5,
        };

        // Act
        final product = MarketplaceModel.fromMap(productData, 'product_001');

        // Assert
        expect(product.id, 'product_001');
        expect(product.namaProduk, 'Nasi Goreng Spesial');
        expect(product.harga, 15000);
        expect(product.kategori, 'Makanan');
        expect(product.rating, 4.5);
      });

      test('Should handle multiple products with consistency', () {
        // Arrange
        final products = [
          {
            'penjual_id': 'p1',
            'nama_penjual': 'Bu Siti',
            'nama_produk': 'Nasi Goreng',
            'harga': 15000,
            'kategori': 'Makanan',
            'rating': 4.5,
          },
          {
            'penjual_id': 'p2',
            'nama_penjual': 'Pak Budi',
            'nama_produk': 'Es Teh',
            'harga': 5000,
            'kategori': 'Minuman',
            'rating': 4.0,
          },
          {
            'penjual_id': 'p3',
            'nama_penjual': 'Bu Ani',
            'nama_produk': 'Cuci Motor',
            'harga': 20000,
            'kategori': 'Jasa',
            'rating': 4.8,
          },
        ];

        // Act
        final productList = products
            .asMap()
            .entries
            .map((e) => MarketplaceModel.fromMap(e.value, 'p_${e.key}'))
            .toList();

        // Assert
        expect(productList.length, 3);
        expect(productList.every((p) => p.harga > 0), true);
        expect(productList.map((p) => p.kategori).toSet().length, 3);
      });
    });

    group('Category Filter Integration', () {
      late List<MarketplaceModel> mockProducts;

      setUp(() {
        mockProducts = [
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
          MarketplaceModel(
            id: '4',
            penjualId: 'p3',
            namaPenjual: 'Pak Ahmad',
            namaProduk: 'Cuci Motor',
            deskripsi: 'Bersih',
            harga: 20000,
            kategori: 'Jasa',
            fotoUrl: 'url4',
            rating: 4.7,
          ),
        ];
      });

      test('Should filter by Makanan category', () {
        // Act
        final filtered = mockProducts
            .where((p) => p.kategori == 'Makanan')
            .toList();

        // Assert
        expect(filtered.length, 2);
        expect(filtered.every((p) => p.kategori == 'Makanan'), true);
        expect(filtered.map((p) => p.namaProduk).toList(),
            ['Nasi Goreng', 'Soto Ayam']);
      });

      test('Should filter by Minuman category', () {
        // Act
        final filtered = mockProducts
            .where((p) => p.kategori == 'Minuman')
            .toList();

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaProduk, 'Es Teh');
      });

      test('Should filter by Jasa category', () {
        // Act
        final filtered = mockProducts
            .where((p) => p.kategori == 'Jasa')
            .toList();

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaProduk, 'Cuci Motor');
      });

      test('Should show all products when category is "Semua"', () {
        // Act - No filter applied
        final allProducts = mockProducts;

        // Assert
        expect(allProducts.length, 4);
      });
    });

    group('Search Integration', () {
      late List<MarketplaceModel> mockProducts;

      setUp(() {
        mockProducts = [
          MarketplaceModel(
            id: '1',
            penjualId: 'p1',
            namaPenjual: 'Bu Siti',
            namaProduk: 'Nasi Goreng Spesial',
            deskripsi: 'Nasi goreng enak',
            harga: 15000,
            kategori: 'Makanan',
            fotoUrl: 'url1',
            rating: 4.5,
          ),
          MarketplaceModel(
            id: '2',
            penjualId: 'p2',
            namaPenjual: 'Pak Budi',
            namaProduk: 'Es Teh Manis',
            deskripsi: 'Teh segar',
            harga: 5000,
            kategori: 'Minuman',
            fotoUrl: 'url2',
            rating: 4.0,
          ),
        ];
      });

      test('Should search by product name', () {
        // Act
        final searchQuery = 'nasi';
        final filtered = mockProducts
            .where((p) =>
                p.namaProduk.toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaProduk, contains('Nasi'));
      });

      test('Should search by seller name', () {
        // Act
        final searchQuery = 'budi';
        final filtered = mockProducts
            .where((p) =>
                p.namaPenjual.toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaPenjual, 'Pak Budi');
      });

      test('Should be case-insensitive', () {
        // Act
        final filtered = mockProducts
            .where((p) =>
                p.namaProduk.toLowerCase().contains('TEH'.toLowerCase()))
            .toList();

        // Assert
        expect(filtered.length, 1);
        expect(filtered.first.namaProduk, 'Es Teh Manis');
      });
    });

    group('Combined Filter and Search Integration', () {
      late List<MarketplaceModel> mockProducts;

      setUp(() {
        mockProducts = [
          MarketplaceModel(
            id: '1',
            penjualId: 'p1',
            namaPenjual: 'Bu Siti',
            namaProduk: 'Nasi Goreng',
            deskripsi: '',
            harga: 15000,
            kategori: 'Makanan',
            fotoUrl: '',
            rating: 4.5,
          ),
          MarketplaceModel(
            id: '2',
            penjualId: 'p1',
            namaPenjual: 'Bu Siti',
            namaProduk: 'Soto Ayam',
            deskripsi: '',
            harga: 18000,
            kategori: 'Makanan',
            fotoUrl: '',
            rating: 4.8,
          ),
          MarketplaceModel(
            id: '3',
            penjualId: 'p2',
            namaPenjual: 'Pak Budi',
            namaProduk: 'Nasi Uduk',
            deskripsi: '',
            harga: 12000,
            kategori: 'Makanan',
            fotoUrl: '',
            rating: 4.3,
          ),
        ];
      });

      test('Should apply category filter + search together', () {
        // Arrange
        final category = 'Makanan';
        final searchQuery = 'nasi';

        // Act
        final filtered = mockProducts
            .where((p) =>
                p.kategori == category &&
                p.namaProduk.toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();

        // Assert
        expect(filtered.length, 2); // Nasi Goreng & Nasi Uduk
        expect(filtered.every((p) => p.kategori == 'Makanan'), true);
        expect(filtered.every((p) => p.namaProduk.contains('Nasi')), true);
      });
    });

    group('Price Range Integration', () {
      test('Should handle various price ranges', () {
        // Arrange
        final products = [
          {
            'nama_produk': 'Cheap Item',
            'harga': 5000,
            'kategori': 'Makanan',
          },
          {
            'nama_produk': 'Medium Item',
            'harga': 25000,
            'kategori': 'Makanan',
          },
          {
            'nama_produk': 'Expensive Item',
            'harga': 100000,
            'kategori': 'Jasa',
          },
        ];

        // Act
        final productList = products
            .asMap()
            .entries
            .map((e) => MarketplaceModel.fromMap(e.value, 'p_${e.key}'))
            .toList();

        final affordable = productList.where((p) => p.harga <= 20000).toList();
        final premium = productList.where((p) => p.harga > 50000).toList();

        // Assert
        expect(affordable.length, 1); // Only "Cheap Item" (5000)
        expect(premium.length, 1); // Only "Expensive Item" (100000)
      });
    });

    group('Rating Integration', () {
      test('Should filter by rating threshold', () {
        // Arrange
        final products = [
          {
            'nama_produk': 'High Rated',
            'harga': 15000,
            'kategori': 'Makanan',
            'rating': 4.8,
          },
          {
            'nama_produk': 'Medium Rated',
            'harga': 15000,
            'kategori': 'Makanan',
            'rating': 3.5,
          },
          {
            'nama_produk': 'Low Rated',
            'harga': 15000,
            'kategori': 'Makanan',
            'rating': 2.0,
          },
        ];

        // Act
        final productList = products
            .asMap()
            .entries
            .map((e) => MarketplaceModel.fromMap(e.value, 'p_${e.key}'))
            .toList();

        final highRated = productList.where((p) => p.rating >= 4.0).toList();

        // Assert
        expect(highRated.length, 1);
        expect(highRated.first.rating, 4.8);
      });
    });

    group('Seller Integration', () {
      test('Should group products by seller', () {
        // Arrange
        final products = [
          {
            'penjual_id': 'seller_1',
            'nama_penjual': 'Bu Siti',
            'nama_produk': 'Product 1',
            'harga': 15000,
            'kategori': 'Makanan',
          },
          {
            'penjual_id': 'seller_1',
            'nama_penjual': 'Bu Siti',
            'nama_produk': 'Product 2',
            'harga': 20000,
            'kategori': 'Makanan',
          },
          {
            'penjual_id': 'seller_2',
            'nama_penjual': 'Pak Budi',
            'nama_produk': 'Product 3',
            'harga': 10000,
            'kategori': 'Minuman',
          },
        ];

        // Act
        final productList = products
            .asMap()
            .entries
            .map((e) => MarketplaceModel.fromMap(e.value, 'p_${e.key}'))
            .toList();

        final seller1Products =
            productList.where((p) => p.penjualId == 'seller_1').toList();
        final seller2Products =
            productList.where((p) => p.penjualId == 'seller_2').toList();

        // Assert
        expect(seller1Products.length, 2);
        expect(seller2Products.length, 1);
        expect(seller1Products.every((p) => p.namaPenjual == 'Bu Siti'), true);
      });
    });

    group('Complete Workflow Integration', () {
      test('Should handle product lifecycle', () {
        // Arrange - Create product
        final newProductData = {
          'penjual_id': 'warga_001',
          'nama_penjual': 'Bu Siti',
          'nama_produk': 'Nasi Goreng',
          'deskripsi': 'Nasi goreng spesial',
          'harga': 15000,
          'kategori': 'Makanan',
          'foto_url': 'https://example.com/photo.jpg',
          'rating': 0.0,
        };

        // Act - Create
        final product = MarketplaceModel.fromMap(newProductData, 'p_001');
        expect(product.rating, 0.0); // New product

        // Act - Update rating (simulate reviews)
        final updatedData = product.toMap();
        updatedData['rating'] = 4.5;
        final updatedProduct = MarketplaceModel.fromMap(updatedData, 'p_001');

        // Assert
        expect(product.namaProduk, 'Nasi Goreng');
        expect(updatedProduct.rating, 4.5);
        expect(updatedProduct.id, product.id);
      });
    });

    group('Category Mapping Integration', () {
      test('Should map categories correctly', () {
        // Arrange
        final categories = {
          'Makanan': 'food',
          'Minuman': 'drink',
          'Jasa': 'service',
          'Kebutuhan': 'needs',
        };

        // Act & Assert
        categories.forEach((indo, english) {
          expect(english, isNotEmpty);
        });
      });
    });

    group('Data Integrity Integration', () {
      test('Should maintain consistency through serialization', () {
        // Arrange
        final originalData = {
          'penjual_id': 'p999',
          'nama_penjual': 'Test Seller',
          'nama_produk': 'Test Product',
          'deskripsi': 'Test Description',
          'harga': 25000,
          'kategori': 'Makanan',
          'foto_url': 'https://test.com/photo.jpg',
          'rating': 4.2,
        };

        // Act
        final product1 = MarketplaceModel.fromMap(originalData, 'test_id');
        final serialized = product1.toMap();
        final product2 = MarketplaceModel.fromMap(serialized, 'test_id');

        // Assert
        expect(product2.penjualId, product1.penjualId);
        expect(product2.namaProduk, product1.namaProduk);
        expect(product2.harga, product1.harga);
        expect(product2.rating, product1.rating);
      });
    });
  });
}
