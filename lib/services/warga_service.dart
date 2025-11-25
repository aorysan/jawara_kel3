import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/warga_model.dart';

class WargaService {
  final CollectionReference _wargaRef = FirebaseFirestore.instance.collection(
    'warga_data',
  );

  // 1. CREATE: Tambah Warga Baru (Manual tanpa OCR)
  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
  }) async {
    try {
      // Generate URL gambar dummy (karena Storage mati)
      String dummyFoto = "https://ui-avatars.com/api/?name=$nama&size=200";

      await _wargaRef.add({
        'nama': nama,
        'nik': nik,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'foto_ktp_url': dummyFoto,
        'status': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal menambah warga: $e');
    }
  }

  // 2. READ: Ambil semua data warga (Realtime Stream)
  // Dipakai temanmu untuk menampilkan List di layar
  Stream<List<WargaModel>> getWargaList() {
    return _wargaRef.orderBy('nama').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return WargaModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // 3. UPDATE: Edit Data Warga
  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
  }) async {
    try {
      // Generate URL gambar dummy baru
      String dummyFoto = "https://ui-avatars.com/api/?name=$nama&size=200";

      await _wargaRef.doc(id).update({
        'nama': nama,
        'nik': nik,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'foto_ktp_url': dummyFoto,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal memperbarui data warga: $e');
    }
  }

  // 4. MUTASI KELUAR: Ubah Status Warga Menjadi Tidak Aktif
  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {
    try {
      await _wargaRef.doc(id).update({
        'status': 'tidak aktif',
        'alasan_keluar': alasan,
        'tanggal_keluar': Timestamp.fromDate(tanggalKeluar),
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal melakukan mutasi keluar: $e');
    }
  }
}
