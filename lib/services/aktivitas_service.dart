import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aktivitas_model.dart';

class AktivitasService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Tambah aktivitas
  Future<void> tambahAktivitas(AktivitasModel aktivitas) async {
    await _db.collection('aktivitas_riwayat').add(aktivitas.toMap());
  }

  // Get stream aktivitas
  Stream<List<AktivitasModel>> getAktivitasList() {
    return _db
        .collection('aktivitas_riwayat')
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AktivitasModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Update aktivitas
  Future<void> updateAktivitas(String id, AktivitasModel aktivitas) async {
    await _db.collection('aktivitas_riwayat').doc(id).update(aktivitas.toMap());
  }

  // Hapus aktivitas
  Future<void> hapusAktivitas(String id) async {
    await _db.collection('aktivitas_riwayat').doc(id).delete();
  }
}
