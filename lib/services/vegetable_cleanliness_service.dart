import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/vegetable_cleanliness_model.dart';

class VegetableCleanlinessService {
  static const String _baseUrl =
      'https://vegetable-cleanliness-api-production.up.railway.app';

  /// Melakukan prediksi kebersihan sayuran dari gambar
  ///
  /// [imageFile] - File gambar sayuran yang akan dianalisis
  ///
  /// Returns [VegetableCleanlinessModel] yang berisi hasil prediksi
  /// Throws [Exception] jika terjadi error
  Future<VegetableCleanlinessModel> predictCleanliness(File imageFile) async {
    http.Response? response;
    try {
      final uri = Uri.parse('$_baseUrl/predict');

      final request = http.MultipartRequest('POST', uri);

      // Coba field 'file' terlebih dahulu
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      response = await http.Response.fromStream(await request.send());

      if (response.statusCode != 200) {
        throw Exception(
          'Status code: ${response.statusCode}; body: ${response.body}',
        );
      }

      Map<String, dynamic> jsonData;
      try {
        jsonData = json.decode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw Exception('Gagal decode JSON: ${response.body}');
      }

      // Normalisasi struktur respons API
      Map<String, dynamic> normalized;
      if (jsonData.containsKey('status') && jsonData['status'] == 'success') {
        normalized = jsonData;
      } else if (jsonData.containsKey('label')) {
        normalized = {
          'status': 'success',
          'data': {
            'prediction': jsonData['label'],
            'confidence': jsonData['confidence'],
            'probabilities': jsonData['probabilities'],
          },
        };
      } else {
        throw Exception('Struktur respons tidak dikenali: ${response.body}');
      }

      final model = VegetableCleanlinessModel.fromJson(normalized);

      // Validasi struktur dasar
      // status sudah dinormalisasi menjadi 'success'
      if (model.data == null) {
        throw Exception('Field data null; body: ${response.body}');
      }
      if (model.data!.isUnknown()) {
        throw Exception(
          'Prediksi tidak ditemukan (prediction null/unknown); body: ${response.body}',
        );
      }

      return model;
    } catch (e) {
      // Tambahkan konteks body jika tersedia
      final bodyInfo = response == null
          ? ''
          : '\nResponse body: ${response.body}';
      throw Exception('Error saat prediksi kebersihan sayuran: $e$bodyInfo');
    }
  }

  /// Melakukan validasi apakah sayuran bersih
  ///
  /// [imageFile] - File gambar sayuran yang akan divalidasi
  ///
  /// Returns true jika sayuran bersih, false jika kotor
  Future<bool> isSayuranBersih(File imageFile) async {
    try {
      final result = await predictCleanliness(imageFile);
      final data = result.data;
      if (data == null) {
        throw Exception('Field data null in predictCleanliness result');
      }
      return data.isBersih();
    } catch (e) {
      rethrow;
    }
  }
}
