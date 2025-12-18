import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import '../models/marketplace_model.dart';
import 'dart:math'; // Buat generate rating acak
import 'cloudinary_service.dart';
import '../utils/cloudinary_config.dart';

class MarketplaceService {
  final CollectionReference _produkRef = FirebaseFirestore.instance.collection(
    'marketplace_produk',
  );
  final CloudinaryService _cloudinary = CloudinaryService();

  // 1. CREATE: Tambah Produk Jualan (WAJIB dengan gambar real)
  Future<void> tambahProduk({
    required String penjualId,
    required String namaPenjual,
    required String namaProduk,
    required String deskripsi,
    required int harga,
    required String kategori,
    io.File? imageFile, // WAJIB untuk alur pengguna
    Uint8List?
    imageBytes, // Alternatif: unggah dari data mentah (misal testing)
  }) async {
    try {
      if (imageFile == null && imageBytes == null) {
        throw ArgumentError('Image source (file/bytes) harus diberikan.');
      }

      // Upload gambar ke Cloudinary
      final fotoUrl = await _uploadImageToCloudinary(
        penjualId: penjualId,
        imageFile: imageFile,
        imageBytes: imageBytes,
      );

      // Trik: Rating awal acak biar kelihatan variatif (3.5 - 5.0)
      double randomRating = 3.5 + Random().nextDouble() * 1.5;

      await _produkRef.add({
        'penjual_id': penjualId,
        'nama_penjual': namaPenjual,
        'nama_produk': namaProduk,
        'deskripsi': deskripsi,
        'harga': harga,
        'kategori': kategori,
        'foto_url': fotoUrl,
        'rating': double.parse(randomRating.toStringAsFixed(1)),
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal upload produk: $e');
    }
  }

  // Helper: Upload gambar ke Cloudinary
  Future<String> _uploadImageToCloudinary({
    required String penjualId,
    io.File? imageFile,
    Uint8List? imageBytes,
  }) async {
    try {
      final imageUrl = await _cloudinary.uploadImage(
        penjualId: penjualId,
        imageFile: imageFile,
        imageBytes: imageBytes,
      );
      return imageUrl;
    } catch (e) {
      throw Exception('Gagal upload gambar: $e');
    }
  }

  // 2. READ: Ambil Katalog Produk
  Stream<List<MarketplaceModel>> getProdukList({int limit = 50}) {
    return _produkRef
        .orderBy('created_at', descending: true)
        .limit(limit) // Batasi jumlah produk yang diambil
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return MarketplaceModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }).toList();
        });
  }

  // 3. UPDATE: Edit Produk (tanpa ganti gambar atau dengan ganti gambar)
  Future<void> updateProduk({
    required String docId,
    required String namaProduk,
    required String deskripsi,
    required int harga,
    required String kategori,
    io.File? newImageFile, // Optional: jika user ganti foto
    required String penjualId,
  }) async {
    try {
      Map<String, dynamic> updateData = {
        'nama_produk': namaProduk,
        'deskripsi': deskripsi,
        'harga': harga,
        'kategori': kategori,
      };

      // Jika ada gambar baru, upload dan update foto_url
      if (newImageFile != null) {
        final newFotoUrl = await _uploadImageToCloudinary(
          penjualId: penjualId,
          imageFile: newImageFile,
        );
        updateData['foto_url'] = newFotoUrl;
      }

      await _produkRef.doc(docId).update(updateData);
    } catch (e) {
      throw Exception('Gagal update produk: $e');
    }
  }

  // 4. DELETE: Hapus Produk (dengan opsi delete image dari Cloudinary)
  Future<void> hapusProduk(String id, {String? imageUrl}) async {
    try {
      // Jika ada imageUrl dan strategy = backend, coba delete dari Cloudinary
      if (imageUrl != null &&
          imageUrl.isNotEmpty &&
          CloudinaryConfig.deleteStrategy == 'backend') {
        debugPrint(
          '[Marketplace] Attempting to delete image from Cloudinary: $imageUrl',
        );

        final deleteSuccess = await _cloudinary.deleteImage(
          imageUrl: imageUrl,
          backendApiUrl: CloudinaryConfig.backendDeleteApiUrl,
        );

        if (deleteSuccess) {
          debugPrint('[Marketplace] Image delete request sent successfully');
        } else {
          debugPrint(
            '[Marketplace] Image delete failed or not configured. Image will remain in Cloudinary.',
          );
        }
      } else {
        debugPrint(
          '[Marketplace] Soft delete mode. Image remains in Cloudinary.\n'
          'Strategy: ${CloudinaryConfig.deleteStrategy}\n'
          'Manual cleanup: https://console.cloudinary.com/console/media_library',
        );
      }

      // Hapus dokumen dari Firestore
      await _produkRef.doc(id).delete();
      debugPrint('[Marketplace] Product deleted from Firestore: $id');
    } catch (e) {
      debugPrint('[Marketplace] Delete error: $e');
      throw Exception('Gagal hapus produk: $e');
    }
  }

  // Helper: Hapus produk dengan auto-fetch imageUrl dari Firestore
  Future<void> hapusProdukWithAutoCleanup(String id) async {
    try {
      // Ambil data produk dulu untuk mendapatkan imageUrl
      final doc = await _produkRef.doc(id).get();

      if (!doc.exists) {
        throw Exception('Produk tidak ditemukan');
      }

      final data = doc.data() as Map<String, dynamic>;
      final imageUrl = data['foto_url'] as String?;

      // Hapus produk dengan imageUrl
      await hapusProduk(id, imageUrl: imageUrl);
    } catch (e) {
      throw Exception('Gagal hapus produk: $e');
    }
  }
}

