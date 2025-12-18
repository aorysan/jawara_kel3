import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/foundation.dart';
import '../utils/cloudinary_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  late final CloudinaryPublic _cloudinary;

  // Singleton pattern
  static final CloudinaryService _instance = CloudinaryService._internal();
  factory CloudinaryService() => _instance;

  CloudinaryService._internal();

  /// Initialize Cloudinary dengan credentials
  /// Panggil di main.dart sebelum runApp()
  void initialize({
    required String cloudName,
    required String apiKey,
    // apiSecret tidak digunakan di client-side (unsigned upload)
  }) {
    _cloudinary = CloudinaryPublic(
      cloudName,
      CloudinaryConfig.uploadPreset, // Gunakan upload preset dari config
      cache: false,
    );
    debugPrint(
      '[Cloudinary] Initialized with cloud: $cloudName, preset: ${CloudinaryConfig.uploadPreset}',
    );
  }

  /// Upload gambar ke Cloudinary
  /// Returns: secure URL dari gambar yang diupload
  Future<String> uploadImage({
    required String penjualId,
    io.File? imageFile,
    Uint8List? imageBytes,
    String folder = 'marketplace_products',
  }) async {
    try {
      if (imageFile == null && imageBytes == null) {
        throw ArgumentError('Image source (file/bytes) harus diberikan.');
      }

      // Generate unique filename
      String fileName = '${penjualId}_${DateTime.now().millisecondsSinceEpoch}';

      CloudinaryResponse response;

      if (imageFile != null) {
        // Validasi file lokal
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

        debugPrint(
          '[Cloudinary] Mulai upload file: $fileName size=$fileLength',
        );

        response = await _cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            imageFile.path,
            identifier: fileName,
            resourceType: CloudinaryResourceType.Image,
            folder: '$folder/$penjualId',
            publicId: fileName,
          ),
        );
      } else {
        // Upload dari bytes
        final bytes = imageBytes!;
        debugPrint('[Cloudinary] Mulai upload bytes: $fileName');

        response = await _cloudinary.uploadFile(
          CloudinaryFile.fromBytesData(
            bytes,
            identifier: fileName,
            resourceType: CloudinaryResourceType.Image,
            folder: '$folder/$penjualId',
            publicId: fileName,
          ),
        );
      }

      final imageUrl = response.secureUrl;
      debugPrint('[Cloudinary] Upload sukses URL=$imageUrl');
      return imageUrl;
    } catch (e) {
      debugPrint('[Cloudinary] Upload error: $e');
      throw Exception('Gagal upload gambar ke Cloudinary: $e');
    }
  }

  /// Delete gambar dari Cloudinary via backend API
  ///
  /// Opsi 1: Via Backend API (Production - Recommended)
  /// Opsi 2: Via Cloud Function/Webhook
  /// Opsi 3: Soft delete (hanya hapus dari Firestore)
  Future<bool> deleteImage({
    required String imageUrl,
    String?
    backendApiUrl, // URL backend untuk delete, contoh: https://your-api.com/delete-image
  }) async {
    try {
      final publicId = extractPublicId(imageUrl);
      if (publicId == null) {
        debugPrint('[Cloudinary] Gagal extract public ID dari URL: $imageUrl');
        return false;
      }

      debugPrint('[Cloudinary] Extracted public ID: $publicId');

      // Opsi 1: Delete via backend API (jika tersedia)
      if (backendApiUrl != null && backendApiUrl.isNotEmpty) {
        debugPrint(
          '[Cloudinary] Attempting delete via backend API: $backendApiUrl',
        );

        try {
          final response = await http
              .post(
                Uri.parse(backendApiUrl),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({'public_id': publicId}),
              )
              .timeout(
                const Duration(seconds: 10),
                onTimeout: () {
                  debugPrint('[Cloudinary] Backend API timeout after 10s');
                  return http.Response(
                    '{"success": false, "error": "timeout"}',
                    408,
                  );
                },
              );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final success = data['success'] == true;

            if (success) {
              debugPrint(
                '[Cloudinary] Image successfully deleted from Cloudinary',
              );
            } else {
              debugPrint(
                '[Cloudinary] Backend returned success=false: ${data['error'] ?? 'unknown error'}',
              );
            }

            return success;
          } else {
            debugPrint(
              '[Cloudinary] Backend API error: ${response.statusCode} - ${response.body}',
            );
            return false;
          }
        } catch (e) {
          debugPrint('[Cloudinary] Backend API request failed: $e');
          return false;
        }
      }

      // Opsi 2/3: Soft delete atau manual cleanup
      debugPrint(
        '[Cloudinary] Tidak ada backend API. Gambar tetap ada di Cloudinary.\n'
        'Cleanup options:\n'
        '1. Setup backend API untuk auto-delete (see BACKEND_DELETE_API.md)\n'
        '2. Manual cleanup via dashboard: https://console.cloudinary.com/console/media_library\n'
        '3. Enable auto-cleanup di Cloudinary (Settings â†’ Upload â†’ Auto-cleanup)',
      );

      // Return true karena produk akan dihapus dari Firestore
      // Gambar di Cloudinary bisa di-cleanup manual/scheduled
      return true;
    } catch (e) {
      debugPrint('[Cloudinary] Delete error: $e');
      return false;
    }
  }

  /// Extract public ID dari Cloudinary URL (untuk keperluan delete via backend)
  String? extractPublicId(String imageUrl) {
    try {
      // Format URL Cloudinary: https://res.cloudinary.com/{cloud_name}/image/upload/v{version}/{folder}/{public_id}.{format}
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;

      // Cari index 'upload'
      final uploadIndex = pathSegments.indexOf('upload');
      if (uploadIndex == -1 || uploadIndex >= pathSegments.length - 1) {
        return null;
      }

      // Public ID ada setelah 'upload' (skip version jika ada)
      final afterUpload = pathSegments.sublist(uploadIndex + 1);
      // Skip version (format: v123456789)
      final withoutVersion = afterUpload
          .where((segment) => !segment.startsWith('v'))
          .toList();

      // Gabungkan folder/publicId dan hapus extension
      final publicIdWithExt = withoutVersion.join('/');
      final publicId = publicIdWithExt.replaceFirst(RegExp(r'\.\w+$'), '');

      return publicId;
    } catch (e) {
      debugPrint('[Cloudinary] Error extracting public ID: $e');
      return null;
    }
  }
}

