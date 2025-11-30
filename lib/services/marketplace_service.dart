import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import '../models/marketplace_model.dart';
import 'dart:math'; // Buat generate rating acak

class MarketplaceService {
  final CollectionReference _produkRef = FirebaseFirestore.instance.collection(
    'marketplace_produk',
  );
  final FirebaseStorage _storage = FirebaseStorage.instance;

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

      // Upload gambar ke Firebase Storage
      final fotoUrl = await _uploadImageToStorage(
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

  // Helper: Upload gambar ke Firebase Storage
  Future<String> _uploadImageToStorage({
    required String penjualId,
    io.File? imageFile,
    Uint8List? imageBytes,
  }) async {
    try {
      // Buat nama file unik
      String fileName =
          '${penjualId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Reference ke storage
      // Gunakan struktur folder per penjual agar rapih & mudah dihapus massal jika perlu
      Reference ref = _storage
          .ref()
          .child('marketplace_products')
          .child(penjualId)
          .child(fileName);

      UploadTask uploadTask;
      if (imageFile != null) {
        // Validasi file lokal sebelum upload
        final exists = await imageFile.exists();
        if (!exists) {
          throw Exception(
            'File lokal tidak ditemukan (path: ${imageFile.path}). Pastikan izin kamera/galeri diberikan.',
          );
        }
        final fileLength = await imageFile.length();
        if (fileLength == 0) {
          throw Exception(
            'File kosong (size=0). Silakan pilih ulang foto yang valid.',
          );
        }

        // Logging sebelum upload
        // (Gunakan debugPrint untuk logging yang aman di production)
        debugPrint(
          '[Storage] Mulai upload: path=${ref.fullPath} size=$fileLength',
        );

        uploadTask = ref.putFile(
          imageFile,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        // Upload dari bytes (misal: hasil load asset / hasil capture)
        final bytes = imageBytes!;
        debugPrint('[Storage] Mulai upload bytes: path=${ref.fullPath}');
        uploadTask = ref.putData(
          bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      }

      TaskSnapshot snapshot = await uploadTask;

      if (snapshot.state != TaskState.success) {
        throw Exception('Upload gagal (state=${snapshot.state}).');
      }

      // Retry ambil URL jika object-not-found (eventual consistency / delay)
      final Reference completedRef = snapshot.ref;
      String? downloadUrl;
      int delayMs = 200;
      for (int attempt = 1; attempt <= 5; attempt++) {
        try {
          downloadUrl = await completedRef.getDownloadURL();
          break;
        } catch (e) {
          if (e is FirebaseException && e.code == 'object-not-found') {
            debugPrint(
              '[Storage] Percobaan $attempt getDownloadURL gagal (object-not-found). Retry...',
            );
            await Future.delayed(Duration(milliseconds: delayMs));
            delayMs *= 2;
            continue;
          } else {
            rethrow;
          }
        }
      }
      if (downloadUrl == null) {
        throw Exception('Tidak bisa mendapatkan URL setelah retry.');
      }
      debugPrint('[Storage] Upload sukses URL=$downloadUrl');
      return downloadUrl;
    } catch (e) {
      if (e is FirebaseException) {
        // Tangani beberapa kode error umum dengan pesan yang lebih jelas
        switch (e.code) {
          case 'object-not-found':
            throw Exception(
              'Gambar tidak tersimpan. Periksa aturan Firebase Storage atau koneksi internet. (${e.code})',
            );
          case 'unauthorized':
            throw Exception(
              'Tidak diizinkan mengunggah. Cek Firebase Storage rules. (${e.code})',
            );
          case 'cancelled':
            throw Exception('Upload dibatalkan. (${e.code})');
        }
      }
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
        final newFotoUrl = await _uploadImageToStorage(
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

  // 4. DELETE: Hapus Produk
  Future<void> hapusProduk(String id) async {
    await _produkRef.doc(id).delete();
  }
}
