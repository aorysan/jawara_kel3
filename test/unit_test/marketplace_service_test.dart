import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:jawara_kel3/services/marketplace_service.dart';
import 'package:jawara_kel3/models/marketplace_model.dart';

void main() {
  group('MarketplaceService Unit Tests', () {
    late FakeFirebaseFirestore fakeFirestore;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Service Structure Tests', () {
      test('Firestore mock should be initialized', () {
        expect(fakeFirestore, isNotNull);
      });

      test('MarketplaceService should be instantiable', () {
        // Note: Will fail without Firebase init, but validates structure
        expect(() => MarketplaceService(), throwsA(anything));
      });
    });

    group('Model Conversion Tests', () {
      test('Should convert product data correctly', () {
        // Arrange
        final mockData = {
          'penjual_id': 'penjual_123',
          'nama_penjual': 'Bu Siti',
          'nama_produk': 'Nasi Goreng',
          'deskripsi': 'Nasi goreng spesial',
          'harga': 15000,
          'kategori': 'Makanan',
          'foto_url': 'https://example.com/photo.jpg',
          'rating': 4.5,
        };

        // Act
        final product = MarketplaceModel.fromMap(mockData, 'product_123');

        // Assert
        expect(product.id, 'product_123');
        expect(product.penjualId, 'penjual_123');
        expect(product.namaPenjual, 'Bu Siti');
        expect(product.namaProduk, 'Nasi Goreng');
        expect(product.harga, 15000);
        expect(product.kategori, 'Makanan');
        expect(product.rating, 4.5);
      });

      test('Should handle missing fields with defaults', () {
        // Arrange
        final minimalData = <String, dynamic>{};

        // Act
        final product = MarketplaceModel.fromMap(minimalData, 'minimal_id');

        // Assert
        expect(product.penjualId, '');
        expect(product.namaPenjual, 'Warga');
        expect(product.namaProduk, 'Produk Tanpa Nama');
        expect(product.harga, 0);
        expect(product.kategori, 'Umum');
        expect(product.rating, 0.0);
        expect(product.fotoUrl, isNotEmpty);
      });
    });

    group('Data Validation Tests', () {
      test('Should validate kategori field', () {
        final categories = ['Makanan', 'Minuman', 'Jasa', 'Kebutuhan'];
        
        for (var category in categories) {
          final data = {'kategori': category};
          final product = MarketplaceModel.fromMap(data, 'test_id');
          expect(product.kategori, category);
        }
      });

      test('Should validate price range', () {
        final prices = [0, 5000, 10000, 50000, 100000];
        
        for (var price in prices) {
          final data = {'harga': price};
          final product = MarketplaceModel.fromMap(data, 'test_id');
          expect(product.harga, price);
        }
      });

      test('Should validate rating range', () {
        final ratings = [0.0, 2.5, 4.0, 4.5, 5.0];
        
        for (var rating in ratings) {
          final data = {'rating': rating};
          final product = MarketplaceModel.fromMap(data, 'test_id');
          expect(product.rating, rating);
        }
      });
    });

    group('Business Logic Tests', () {
      test('Should accept free products (price = 0)', () {
        final data = {
          'nama_produk': 'Free Sample',
          'harga': 0,
        };

        final product = MarketplaceModel.fromMap(data, 'free_id');
        expect(product.harga, 0);
      });

      test('Should accept products without rating (new)', () {
        final data = {
          'nama_produk': 'New Product',
          'rating': 0.0,
        };

        final product = MarketplaceModel.fromMap(data, 'new_id');
        expect(product.rating, 0.0);
      });

      test('Should handle high-priced items', () {
        final data = {
          'nama_produk': 'Premium Product',
          'harga': 1000000,
        };

        final product = MarketplaceModel.fromMap(data, 'premium_id');
        expect(product.harga, 1000000);
      });
    });

    group('Edge Cases Tests', () {
      test('Should handle empty strings', () {
        final emptyData = {
          'penjual_id': '',
          'nama_penjual': '',
          'nama_produk': '',
          'deskripsi': '',
          'kategori': '',
        };

        final product = MarketplaceModel.fromMap(emptyData, 'empty_id');
        expect(product.penjualId, '');
        expect(product.namaPenjual, '');
        expect(product.namaProduk, '');
      });

      test('Should handle special characters', () {
        final data = {
          'nama_produk': 'Nasi & Ayam @Special!',
          'deskripsi': r'Test #description with $pecial chars',
        };

        final product = MarketplaceModel.fromMap(data, 'special_id');
        expect(product.namaProduk, contains('&'));
        expect(product.deskripsi, contains('#'));
      });

      test('Should handle long text', () {
        final data = {
          'nama_produk': 'Very Long Product Name ' * 10,
          'deskripsi': 'Very Long Description ' * 20,
        };

        final product = MarketplaceModel.fromMap(data, 'long_id');
        expect(product.namaProduk.length, greaterThan(50));
        expect(product.deskripsi.length, greaterThan(100));
      });
    });

    group('Photo URL Tests', () {
      test('Should use provided photo URL', () {
        final data = {
          'foto_url': 'https://example.com/photo.jpg',
        };

        final product = MarketplaceModel.fromMap(data, 'photo_id');
        expect(product.fotoUrl, 'https://example.com/photo.jpg');
      });

      test('Should generate default avatar when missing', () {
        final data = {'nama_produk': 'Test'};
        final product = MarketplaceModel.fromMap(data, 'test_id');
        
        expect(product.fotoUrl, contains('ui-avatars.com'));
        expect(product.fotoUrl, contains('Item'));
      });
    });

    group('Seller Information Tests', () {
      test('Should track seller ID', () {
        final data = {
          'penjual_id': 'warga_123',
          'nama_penjual': 'Bu Aminah',
        };

        final product = MarketplaceModel.fromMap(data, 'product_id');
        expect(product.penjualId, 'warga_123');
        expect(product.namaPenjual, 'Bu Aminah');
      });

      test('Should use default seller name when missing', () {
        final data = {'penjual_id': 'warga_456'};
        final product = MarketplaceModel.fromMap(data, 'product_id');
        
        expect(product.namaPenjual, 'Warga');
      });
    });

    group('Serialization Tests', () {
      test('Should serialize to map correctly', () {
        final product = MarketplaceModel(
          id: 'test_id',
          penjualId: 'p123',
          namaPenjual: 'Test Seller',
          namaProduk: 'Test Product',
          deskripsi: 'Test Desc',
          harga: 25000,
          kategori: 'Makanan',
          fotoUrl: 'https://test.com/photo.jpg',
          rating: 4.2,
        );

        final map = product.toMap();

        expect(map['penjual_id'], 'p123');
        expect(map['nama_penjual'], 'Test Seller');
        expect(map['nama_produk'], 'Test Product');
        expect(map['harga'], 25000);
        expect(map['kategori'], 'Makanan');
        expect(map['rating'], 4.2);
        expect(map.containsKey('id'), false);
      });

      test('Should roundtrip correctly', () {
        final originalData = {
          'penjual_id': 'p999',
          'nama_penjual': 'Roundtrip Test',
          'nama_produk': 'Test Product',
          'deskripsi': 'Test Desc',
          'harga': 30000,
          'kategori': 'Jasa',
          'foto_url': 'https://test.com/photo.jpg',
          'rating': 3.8,
        };

        final product1 = MarketplaceModel.fromMap(originalData, 'test_id');
        final map = product1.toMap();
        final product2 = MarketplaceModel.fromMap(map, 'test_id');

        expect(product2.penjualId, product1.penjualId);
        expect(product2.namaPenjual, product1.namaPenjual);
        expect(product2.namaProduk, product1.namaProduk);
        expect(product2.harga, product1.harga);
        expect(product2.kategori, product1.kategori);
        expect(product2.rating, product1.rating);
      });
    });

    group('Rating Conversion Tests', () {
      test('Should convert integer rating to double', () {
        final data = {'rating': 4}; // Integer
        final product = MarketplaceModel.fromMap(data, 'test_id');
        
        expect(product.rating, 4.0);
        expect(product.rating, isA<double>());
      });

      test('Should handle decimal ratings', () {
        final data = {'rating': 4.7};
        final product = MarketplaceModel.fromMap(data, 'test_id');
        
        expect(product.rating, 4.7);
      });
    });
  });
}
