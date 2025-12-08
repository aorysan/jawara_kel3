import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/riwayat_service.dart';
import '../services/warga_service.dart';
import '../models/riwayat_model.dart';

class RiwayatViewModel extends ChangeNotifier {
  final RiwayatService _riwayatService = RiwayatService();
  final WargaService _wargaService = WargaService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int _currentIndex = 4;
  int get currentIndex => _currentIndex;

  String _selectedFilter = 'Semua';
  String get selectedFilter => _selectedFilter;

  String _userRole = 'warga';
  String get userRole => _userRole;
  
  // Sekretaris, RT, RW, dan Admin dapat manage riwayat (menghapus log aktivitas)
  // Bendahara hanya bisa melihat
  bool get canManageRiwayat => ['sekretaris', 'rt', 'rw', 'admin'].contains(_userRole);

  final List<String> categories = ['Semua', 'Keuangan', 'Warga', 'Market'];

  RiwayatViewModel() {
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        _userRole = doc.data()?['role'] ?? 'warga';
        notifyListeners();
      }
    }
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void setSelectedFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Stream<List<RiwayatModel>> get riwayatList {
    if (['rt', 'rw', 'sekretaris', 'bendahara', 'admin'].contains(_userRole)) {
      return _riwayatService.getCombinedRiwayat();
    }

    final userEmail = _auth.currentUser?.email;

    return _wargaService.getWargaList().asyncMap((wargaList) async {
      List<String> familyNames = [];
      if (userEmail != null) {
        try {
          final myData = wargaList.firstWhere((w) => w.email.toLowerCase() == userEmail.toLowerCase());
          if (myData.noKK.isNotEmpty) {
            familyNames = wargaList.where((w) => w.noKK == myData.noKK).map((w) => w.nama.toLowerCase()).toList();
          } else {
            familyNames = [myData.nama.toLowerCase()];
          }
        } catch (_) {}
      }
      return familyNames;
    }).asyncExpand((familyNames) {
      return _riwayatService.getCombinedRiwayat().map((allRiwayat) {
        if (familyNames.isEmpty) return allRiwayat;

        return allRiwayat.where((item) {
          String detailLower = item.detail.toLowerCase();
          
          for (String name in familyNames) {
            if (detailLower.contains(name)) return true;
          }
          
          if (item.kategori == 'Market') return true; 

          return false;
        }).toList();
      });
    });
  }

  List<RiwayatModel> filterRiwayatList(List<RiwayatModel> riwayatList) {
    if (_selectedFilter == 'Semua') {
      return riwayatList;
    }
    return riwayatList.where((item) => item.kategori == _selectedFilter).toList();
  }

  Map<String, dynamic> getStyle(String kategori, String judul) {
    if (kategori == 'Keuangan') {
      if (judul.contains('Menunggu')) {
        return {'icon': Icons.warning, 'color': Colors.orange};
      }
      return {'icon': Icons.payment, 'color': const Color(0xFF4169E1)};
    } else if (kategori == 'Warga') {
      return {'icon': Icons.person_add, 'color': Colors.green};
    } else {
      return {'icon': Icons.shopping_cart, 'color': Colors.purple};
    }
  }
}