import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/dashboard_service.dart';
import '../services/auth_service.dart';
import '../models/dashboard_model.dart';

class DashboardViewModel extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();
  final AuthService _authService = AuthService();
  late final StreamSubscription<User?> _authSub;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  String _userName = '';
  String _userRole = '';

  String get userName => _userName;
  String get userRole => _userRole;

  DashboardViewModel() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _userName = '';
        _userRole = '';
        notifyListeners();
      } else {
        loadUserProfile();
      }
    });
    loadUserProfile();
  }

  // UBAH JADI PUBLIC (Hapus tanda underscore _)
  Future<void> loadUserProfile() async {
    try {
      _userName = '';
      _userRole = '';
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data();
          _userName = data?['nama_lengkap'] ?? user.displayName ?? 'Pengguna';
          _userRole = data?['role'] ?? 'warga';

          if (kDebugMode) {
            print("DEBUG DashboardViewModel: User Role = $_userRole");
          }

          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error: $e");
      }
    }
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  Stream<DashboardModel> get dashboardStats =>
      _dashboardService.getDashboardStats();

  Future<void> logout() async {
    await _authService.signOut();

    // --- TAMBAHAN PENTING: BERSIHKAN DATA SAAT LOGOUT ---
    _userName = '';
    _userRole = '';
    _currentIndex = 0;
    notifyListeners();
    // ----------------------------------------------------
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }
}
