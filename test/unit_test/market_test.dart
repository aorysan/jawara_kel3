import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/models/marketplace_model.dart';

void main() {
  group('MarketplaceModel Unit Tests', () {
    group('Model Conversion Tests', () {
      test('Should parse complete product data correctly', () {
        // Arrange
        final Map<String, dynamic> dataProduk = {
          'penjual_id': 'penjual_123',
          'nama_penjual': 'Bu Tejo',
          'nama_produk': 'Keripik Pedas',
          'deskripsi': 'Keripik singkong pedas level 5',
          'harga': 15000,
          'kategori': 'Makanan',
          'rating': 4.5,
          'foto_url': 'http://foto.com/kripik.jpg',
        };

        // Act
        final result = MarketplaceModel.fromMap(dataProduk, 'produk_abc');

        // Assert
        expect(result.id, 'produk_abc');
        expect(result.penjualId, 'penjual_123');
        expect(result.namaPenjual, 'Bu Tejo');
        expect(result.namaProduk, 'Keripik Pedas');
        expect(result.deskripsi, 'Keripik singkong pedas level 5');
        expect(result.harga, 15000);
        expect(result.kategori, 'Makanan');
        expect(result.rating, 4.5);
        expect(result.fotoUrl, 'http://foto.com/kripik.jpg');
      });

      test('Should handle missing optional fields with defaults', () {
        // Arrange - minimal data
        final Map<String, dynamic> minimalData = {};

        // Act
        final result = MarketplaceModel.fromMap(minimalData, 'id_minimal');

        // Assert
        expect(result.penjualId, '');
        expect(result.namaPenjual, 'Warga'); // Default
        expect(result.namaProduk, 'Produk Tanpa Nama'); // Default
        expect(result.deskripsi, '');
        expect(result.harga, 0);
        expect(result.kategori, 'Umum'); // Default
        expect(result.fotoUrl, contains('ui-avatars.com'));
        expect(result.rating, 0.0); // Default
      });

      test('Should generate avatar URL when foto_url is missing', () {
        // Arrange
        final dataWithoutPhoto = {
          'nama_produk': 'Test Product',
        };

        // Act
        final result = MarketplaceModel.fromMap(dataWithoutPhoto, 'test_id');

        // Assert
        expect(result.fotoUrl, contains('ui-avatars.com'));
        expect(result.fotoUrl, contains('Item'));
      });
    });

    group('Data Structure Validation', () {
      test('Should validate all kategori types', () {
        final categories = ['Makanan', 'Minuman', 'Jasa', 'Kebutuhan', 'Umum'];
        
        for (var category in categories) {
          final data = {
            'kategori': category,
          };
          
          final result = MarketplaceModel.fromMap(data, 'test_$category');
          expect(result.kategori, category);
        }
      });

      test('Should handle various price ranges', () {
        final prices = [0, 5000, 10000, 50000, 100000, 500000, 1000000];
        
        for (var price in prices) {
          final data = {
            'harga': price,
          };
          
          final result = MarketplaceModel.fromMap(data, 'test_price');
          expect(result.harga, price);
        }
      });

      test('Should handle rating range 0.0 to 5.0', () {
        final ratings = [0.0, 1.5, 2.5, 3.0, 4.0, 4.5, 5.0];
        
        for (var rating in ratings) {
          final data = {
            'rating': rating,
          };
          
          final result = MarketplaceModel.fromMap(data, 'test_rating');
          expect(result.rating, rating);
        }
      });

      test('Should convert integer rating to double', () {
        // Arrange
        final data = {
          'rating': 4, // Integer
        };

        // Act
        final result = MarketplaceModel.fromMap(data, 'test_int_rating');

        // Assert
        expect(result.rating, 4.0);
        expect(result.rating, isA<double>());
      });
    });

    group('toMap() Serialization Tests', () {
      test('Should convert MarketplaceModel to Map correctly', () {
        // Arrange
        final product = MarketplaceModel(
          id: 'test_id',
          penjualId: 'penjual_123',
          namaPenjual: 'Bu Siti',
          namaProduk: 'Nasi Goreng',
          deskripsi: 'Nasi goreng spesial',
          harga: 15000,
          kategori: 'Makanan',
          fotoUrl: 'https://example.com/photo.jpg',
          rating: 4.5,
        );

        // Act
        final map = product.toMap();

        // Assert
        expect(map['penjual_id'], 'penjual_123');
        expect(map['nama_penjual'], 'Bu Siti');
        expect(map['nama_produk'], 'Nasi Goreng');
        expect(map['deskripsi'], 'Nasi goreng spesial');
        expect(map['harga'], 15000);
        expect(map['kategori'], 'Makanan');
        expect(map['foto_url'], 'https://example.com/photo.jpg');
        expect(map['rating'], 4.5);
      });

      test('Should not include id field in toMap()', () {
        // Arrange
        final product = MarketplaceModel(
          id: 'should_not_appear',
          penjualId: 'p1',
          namaPenjual: 'Test',
          namaProduk: 'Test Product',
          deskripsi: 'Test',
          harga: 10000,
          kategori: 'Makanan',
          fotoUrl: 'https://test.com',
          rating: 4.0,
        );

        // Act
        final map = product.toMap();

        // Assert
        expect(map.containsKey('id'), false);
      });

      test('Should roundtrip fromMap -> toMap -> fromMap correctly', () {
        // Arrange
        final originalData = {
          'penjual_id': 'p999',
          'nama_penjual': 'Roundtrip Test',
          'nama_produk': 'Test Product',
          'deskripsi': 'Test Description',
          'harga': 25000,
          'kategori': 'Jasa',
          'foto_url': 'https://test.com/photo.jpg',
          'rating': 3.5,
        };

        // Act
        final product1 = MarketplaceModel.fromMap(originalData, 'roundtrip_id');
        final map = product1.toMap();
        final product2 = MarketplaceModel.fromMap(map, 'roundtrip_id');

        // Assert
        expect(product2.penjualId, product1.penjualId);
        expect(product2.namaPenjual, product1.namaPenjual);
        expect(product2.namaProduk, product1.namaProduk);
        expect(product2.deskripsi, product1.deskripsi);
        expect(product2.harga, product1.harga);
        expect(product2.kategori, product1.kategori);
        expect(product2.fotoUrl, product1.fotoUrl);
        expect(product2.rating, product1.rating);
      });
    });

    group('Business Logic Validation', () {
      test('Should handle product with zero price', () {
        final data = {
          'nama_produk': 'Free Item',
          'harga': 0,
        };

        final result = MarketplaceModel.fromMap(data, 'free_item');
        expect(result.harga, 0);
      });

      test('Should handle product with very high price', () {
        final data = {
          'nama_produk': 'Expensive Item',
          'harga': 50000000, // 50 juta
        };

        final result = MarketplaceModel.fromMap(data, 'expensive');
        expect(result.harga, 50000000);
      });

      test('Should handle product with no rating (new product)', () {
        final data = {
          'nama_produk': 'New Product',
          'rating': 0.0,
        };

        final result = MarketplaceModel.fromMap(data, 'new_product');
        expect(result.rating, 0.0);
      });

      test('Should handle product with perfect rating', () {
        final data = {
          'nama_produk': 'Perfect Product',
          'rating': 5.0,
        };

        final result = MarketplaceModel.fromMap(data, 'perfect');
        expect(result.rating, 5.0);
      });
    });

    group('Edge Cases and Error Handling', () {
      test('Should handle empty string values', () {
        final emptyData = {
          'penjual_id': '',
          'nama_penjual': '',
          'nama_produk': '',
          'deskripsi': '',
          'kategori': '',
        };

        final result = MarketplaceModel.fromMap(emptyData, 'empty_test');
        expect(result.penjualId, '');
        expect(result.namaPenjual, '');
        expect(result.namaProduk, '');
        expect(result.deskripsi, '');
        expect(result.kategori, '');
      });

      test('Should handle null values with defaults', () {
        final nullData = <String, dynamic>{};

        final result = MarketplaceModel.fromMap(nullData, 'null_test');
        expect(result.penjualId, '');
        expect(result.namaPenjual, 'Warga');
        expect(result.namaProduk, 'Produk Tanpa Nama');
        expect(result.harga, 0);
        expect(result.kategori, 'Umum');
        expect(result.rating, 0.0);
      });

      test('Should handle long product names', () {
        final data = {
          'nama_produk': 'Nasi Goreng Spesial Kampung dengan Telur dan Ayam Suwir Plus Kerupuk',
        };

        final result = MarketplaceModel.fromMap(data, 'long_name');
        expect(result.namaProduk.length, greaterThan(50));
      });

      test('Should handle long descriptions', () {
        final data = {
          'deskripsi': 'Lorem ipsum dolor sit amet ' * 10,
        };

        final result = MarketplaceModel.fromMap(data, 'long_desc');
        expect(result.deskripsi.length, greaterThan(100));
      });

      test('Should handle special characters in name', () {
        final data = {
          'nama_produk': 'Nasi Goreng & Ayam @Special #Best!',
        };

        final result = MarketplaceModel.fromMap(data, 'special_chars');
        expect(result.namaProduk, contains('&'));
        expect(result.namaProduk, contains('@'));
        expect(result.namaProduk, contains('#'));
      });
    });

    group('Seller Information Tests', () {
      test('Should track penjualId correctly', () {
        final data = {
          'penjual_id': 'warga_123',
          'nama_penjual': 'Bu Siti',
        };

        final result = MarketplaceModel.fromMap(data, 'test_id');
        expect(result.penjualId, 'warga_123');
        expect(result.namaPenjual, 'Bu Siti');
      });

      test('Should use default seller name when missing', () {
        final data = {
          'penjual_id': 'warga_456',
        };

        final result = MarketplaceModel.fromMap(data, 'test_id');
        expect(result.namaPenjual, 'Warga');
      });
    });

    group('Photo URL Validation', () {
      test('Should accept various photo URL formats', () {
        final urls = [
          'https://example.com/photo.jpg',
          'http://example.com/photo.png',
          'https://cloudinary.com/image/upload/photo.jpg',
        ];

        for (var url in urls) {
          final data = {'foto_url': url};
          final result = MarketplaceModel.fromMap(data, 'test_url');
          expect(result.fotoUrl, url);
        }
      });

      test('Should generate default avatar when no foto_url', () {
        final data = {'nama_produk': 'Test'};
        final result = MarketplaceModel.fromMap(data, 'test_id');
        
        expect(result.fotoUrl, isNotEmpty);
        expect(result.fotoUrl, contains('ui-avatars.com'));
      });
    });
  });
}
