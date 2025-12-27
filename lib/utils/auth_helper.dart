import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthHelper {
  // Cache untuk menyimpan role user
  static String? _cachedRole;
  static String? _cachedUserId;

  /// Initialize dan cache role user saat login
  static Future<void> initializeUserPermissions() async {
    final user = FirebaseAuth.instance.currentUser;
    debugPrint('DEBUG initializeUserPermissions: user = ${user?.email}');

    if (user == null) {
      debugPrint('DEBUG initializeUserPermissions: user is null');
      _cachedRole = null;
      _cachedUserId = null;
      return;
    }

    _cachedUserId = user.uid;

    try {
      debugPrint(
        'DEBUG initializeUserPermissions: fetching from Firestore for uid=${user.uid}',
      );
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      debugPrint('DEBUG initializeUserPermissions: doc.exists=${doc.exists}');

      if (doc.exists) {
        final roleFromFirestore = doc.data()?['role'] ?? 'warga';
        _cachedRole = roleFromFirestore;
        debugPrint(
          'User permissions initialized: $_cachedRole (from Firestore: $roleFromFirestore)',
        );
      } else {
        _cachedRole = 'warga';
        debugPrint(
          'User permissions initialized: $_cachedRole (doc not exists, default to warga)',
        );
      }
    } catch (e) {
      debugPrint('Error initializing user permissions: $e');
      _cachedRole = 'warga';
    }
  }

  /// Clear cache saat logout
  static void clearCache() {
    debugPrint('DEBUG AuthHelper: Cache cleared');
    _cachedRole = null;
    _cachedUserId = null;
  }

  /// Mendapatkan role dari user yang sedang login (dari cache jika tersedia)
  static Future<String> getUserRole() async {
    // Jika sudah ada di cache dan user sama, return cache
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null &&
        _cachedRole != null &&
        _cachedUserId == currentUser.uid) {
      return _cachedRole!;
    }

    // Jika tidak ada cache atau user berubah, fetch dari Firebase
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'warga';

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        _cachedRole = doc.data()?['role'] ?? 'warga';
        _cachedUserId = user.uid;
        return _cachedRole!;
      }
    } catch (e) {
      debugPrint('Error getting user role: $e');
    }

    return 'warga';
  }

  /// Get role synchronously dari cache (return null jika belum di-cache)
  static String? getCachedRole() {
    return _cachedRole;
  }

  /// Cek apakah user adalah admin
  static bool isAdminSync() {
    final role = _cachedRole ?? 'warga';
    return role == 'admin';
  }

  static Future<bool> isAdmin() async {
    final role = await getUserRole();
    return role == 'admin';
  }

  /// Cek apakah user bisa akses fitur admin (tambah data, dll)
  static bool canAccessAdminFeaturesSync() {
    final role = _cachedRole ?? 'warga';
    return role != 'warga';
  }

  static Future<bool> canAccessAdminFeatures() async {
    final role = await getUserRole();
    return role != 'warga';
  }

  /// Cek apakah user bisa tambah data warga
  static bool canAddWargaSync() {
    final role = _cachedRole ?? 'warga';
    return role == 'admin' || role == 'rt' || role == 'rw';
  }

  static Future<bool> canAddWarga() async {
    final role = await getUserRole();
    // Hanya admin, rt, rw yang bisa tambah data warga
    return role == 'admin' || role == 'rt' || role == 'rw';
  }

  /// Cek apakah user bisa input pembayaran
  static bool canInputPembayaranSync() {
    final role = _cachedRole ?? 'warga';
    return role == 'admin' || role == 'bendahara';
  }

  static Future<bool> canInputPembayaran() async {
    final role = await getUserRole();
    // Hanya admin dan bendahara yang bisa input pembayaran
    return role == 'admin' || role == 'bendahara';
  }

  /// Akses penuh untuk Log Aktivitas (tambah/ubah/hapus)
  /// Ijinkan: admin, rt, rw
  static bool canManageAktivitasSync() {
    final role = _cachedRole ?? 'warga';
    return role == 'admin' ||
        role == 'rt' ||
        role == 'rw' ||
        role == 'sekretaris';
  }

  static Future<bool> canManageAktivitas() async {
    final role = await getUserRole();
    return role == 'admin' ||
        role == 'rt' ||
        role == 'rw' ||
        role == 'sekretaris';
  }

  /// Cek apakah user bisa lihat semua transaksi keuangan
  /// (admin, bendahara, rt, rw, sekretaris)
  static bool canViewAllTransactionsSync() {
    final role = _cachedRole ?? 'warga';
    return ['admin', 'bendahara', 'rt', 'rw', 'sekretaris'].contains(role);
  }

  static Future<bool> canViewAllTransactions() async {
    final role = await getUserRole();
    return ['admin', 'bendahara', 'rt', 'rw', 'sekretaris'].contains(role);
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
