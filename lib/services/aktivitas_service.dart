import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aktivitas_model.dart';

class AktivitasService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Tambah aktivitas dengan push notification
  Future<void> tambahAktivitas(AktivitasModel aktivitas) async {
    try {
      await _db.collection('aktivitas_riwayat').add(aktivitas.toMap());
    } catch (e) {
      debugPrint('Error adding aktivitas: $e');
      rethrow;
    }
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

  // Update aktivitas dengan notifikasi
  Future<void> updateAktivitas(String id, AktivitasModel aktivitas) async {
    try {
      await _db
          .collection('aktivitas_riwayat')
          .doc(id)
          .update(aktivitas.toMap());

      // Notifications removed
    } catch (e) {
      debugPrint('Error updating aktivitas: $e');
      rethrow;
    }
  }

  // Hapus aktivitas
  Future<void> hapusAktivitas(String id) async {
    try {
      await _db.collection('aktivitas_riwayat').doc(id).delete();
    } catch (e) {
      debugPrint('Error deleting aktivitas: $e');
      rethrow;
    }
  }

  // Get aktivitas by ID
  Future<AktivitasModel?> getAktivitasById(String id) async {
    try {
      final doc = await _db.collection('aktivitas_riwayat').doc(id).get();
      if (doc.exists) {
        return AktivitasModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting aktivitas: $e');
      return null;
    }
  }

  // Get aktivitas by type
  Stream<List<AktivitasModel>> getAktivitasByType(String type) {
    return _db
        .collection('aktivitas_riwayat')
        .where('tipe', isEqualTo: type)
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AktivitasModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Get aktivitas in date range
  Stream<List<AktivitasModel>> getAktivitasByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    return _db
        .collection('aktivitas_riwayat')
        .where(
          'tanggal',
          isGreaterThanOrEqualTo: startDate,
          isLessThanOrEqualTo: endDate,
        )
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AktivitasModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}

