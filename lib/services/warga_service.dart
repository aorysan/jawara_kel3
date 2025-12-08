import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/warga_model.dart';

class WargaService {
  final CollectionReference _wargaRef = FirebaseFirestore.instance.collection(
    'warga_data',
  );

  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
  }) async {
    try {
      String dummyFoto = "https://ui-avatars.com/api/?name=$nama&size=200";

      await _wargaRef.add({
        'nama': nama,
        'nik': nik,
        'no_kk': noKK,
        'email': email,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'jenis_kelamin': jenisKelamin,
        'foto_ktp_url': dummyFoto,
        'status': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal menambah warga: $e');
    }
  }

  Stream<List<WargaModel>> getWargaList() {
    return _wargaRef.orderBy('created_at', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return WargaModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
  }) async {
    try {
      String dummyFoto = "https://ui-avatars.com/api/?name=$nama&size=200";

      await _wargaRef.doc(id).update({
        'nama': nama,
        'nik': nik,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'jenis_kelamin': jenisKelamin,
        'foto_ktp_url': dummyFoto,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal memperbarui data warga: $e');
    }
  }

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
