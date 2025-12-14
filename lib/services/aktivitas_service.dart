import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/aktivitas_model.dart';
import 'push_notification_service.dart';

class AktivitasService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PushNotificationService _notificationService =
      PushNotificationService();

  // Tambah aktivitas dengan push notification
  Future<void> tambahAktivitas(AktivitasModel aktivitas) async {
    try {
      final docRef = await _db
          .collection('aktivitas_riwayat')
          .add(aktivitas.toMap());

      // Get current user info
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        final userDoc = await _db
            .collection('users')
            .doc(currentUser.uid)
            .get();
        final userName = userDoc.data()?['nama'] ?? 'Unknown User';
        final userRole = userDoc.data()?['role'] ?? 'warga';

        // Determine notification type based on aktivitas category
        String notificationTitle = '';
        String notificationBody = '';

        switch (aktivitas.kategori) {
          case 'Keuangan':
            notificationTitle = 'Aktivitas Keuangan Baru';
            notificationBody = '${aktivitas.judul}: ${aktivitas.deskripsi}';
            break;
          case 'Warga':
            notificationTitle = 'Aktivitas Data Warga';
            notificationBody = '${aktivitas.judul}: ${aktivitas.deskripsi}';
            break;
          case 'Market':
            notificationTitle = 'Aktivitas Marketplace';
            notificationBody = '${aktivitas.judul}: ${aktivitas.deskripsi}';
            break;
          default:
            notificationTitle = 'Aktivitas Baru';
            notificationBody = '${aktivitas.judul}: ${aktivitas.deskripsi}';
        }

        // Send notifications based on user role
        if (['admin', 'rt', 'rw', 'sekretaris'].contains(userRole)) {
          // Send to RT/RW for important activities
          if (['Keuangan', 'Warga'].contains(aktivitas.kategori)) {
            await _notificationService.sendToRtRwNotification(
              title: notificationTitle,
              body: notificationBody,
              aktivitasId: docRef.id,
              priority: 'high',
              senderName: userName,
            );
          }

          // Send broadcast for important updates
          if (['Keuangan', 'Warga'].contains(aktivitas.kategori)) {
            await _notificationService.sendBroadcastNotification(
              title: notificationTitle,
              body: notificationBody,
              aktivitasId: docRef.id,
              senderName: userName,
            );
          }
        } else {
          // For regular warga, send notifications about activities they should know
          if (['Keuangan', 'Warga', 'Market'].contains(aktivitas.kategori)) {
            await _notificationService.sendBroadcastNotification(
              title: notificationTitle,
              body: notificationBody,
              aktivitasId: docRef.id,
              senderName: userName,
            );
          }
        }
      }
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

      // Get current user info
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        final userDoc = await _db
            .collection('users')
            .doc(currentUser.uid)
            .get();
        final userName = userDoc.data()?['nama'] ?? 'Unknown User';

        // Send notification about update
        if (['Keuangan', 'Warga'].contains(aktivitas.kategori)) {
          await _notificationService.sendBroadcastNotification(
            title: 'Aktivitas Diperbarui',
            body: 'Aktivitas "${aktivitas.deskripsi}" telah diperbarui',
            aktivitasId: id,
            senderName: userName,
          );
        }
      }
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
