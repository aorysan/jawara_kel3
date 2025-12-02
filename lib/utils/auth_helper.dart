import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthHelper {
  /// Mendapatkan role dari user yang sedang login
  static Future<String> getUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'warga';

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        return doc.data()?['role'] ?? 'warga';
      }
    } catch (e) {
      debugPrint('Error getting user role: $e');
    }

    return 'warga';
  }

  /// Cek apakah user adalah admin
  static Future<bool> isAdmin() async {
    final role = await getUserRole();
    return role == 'admin';
  }

  /// Cek apakah user bisa akses fitur admin (tambah data, dll)
  static Future<bool> canAccessAdminFeatures() async {
    final role = await getUserRole();
    return role != 'warga';
  }

  /// Cek apakah user bisa tambah data warga
  static Future<bool> canAddWarga() async {
    final role = await getUserRole();
    // Hanya admin, rt, rw yang bisa tambah data warga
    return role == 'admin' || role == 'rt' || role == 'rw';
  }

  /// Cek apakah user bisa input pembayaran
  static Future<bool> canInputPembayaran() async {
    final role = await getUserRole();
    // Hanya admin dan bendahara yang bisa input pembayaran
    return role == 'admin' || role == 'bendahara';
  }

  /// Mendapatkan UID user yang sedang login
  static String? getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  /// Mendapatkan email user yang sedang login
  static String? getCurrentUserEmail() {
    return FirebaseAuth.instance.currentUser?.email;
  }

  /// Mendapatkan No KK dari user yang sedang login
  static Future<String?> getCurrentUserNoKK() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    try {
      // Cari data warga berdasarkan email
      final wargaSnapshot = await FirebaseFirestore.instance
          .collection('warga')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();

      if (wargaSnapshot.docs.isNotEmpty) {
        return wargaSnapshot.docs.first.data()['no_kk'];
      }
    } catch (e) {
      debugPrint('Error getting user NoKK: $e');
    }

    return null;
  }
}
