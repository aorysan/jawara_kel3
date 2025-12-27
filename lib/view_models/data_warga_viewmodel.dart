import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/warga_service.dart';
import '../models/warga_model.dart';

class DataWargaViewModel extends ChangeNotifier {
  final WargaService _wargaService = WargaService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int _currentIndex = 1;
  int get currentIndex => _currentIndex;

  String _selectedFilter = 'Semua';
  String get selectedFilter => _selectedFilter;

  String? _expandedWargaId;
  String? get expandedWargaId => _expandedWargaId;

  String _userRole = 'warga';
  String get userRole => _userRole;

  // Hanya Sekretaris dan Admin yang bisa manage warga (tambah, edit, mutasi)
  // RT, RW, Bendahara hanya bisa melihat
  bool get canManageWarga => ['sekretaris', 'admin'].contains(_userRole);

  DataWargaViewModel() {
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        _userRole = doc.data()?['role'] ?? 'warga';
        // ignore: avoid_print
        print(
          'DEBUG DataWargaViewModel - User Role: $_userRole, canManageWarga: $canManageWarga',
        );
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

  void toggleExpandedWarga(String? wargaId) {
    _expandedWargaId = (_expandedWargaId == wargaId) ? null : wargaId;
    notifyListeners();
  }

  Stream<List<WargaModel>> get wargaList {
    final userEmail = _auth.currentUser?.email;

    // Admin, RT, RW, Sekretaris, Bendahara dapat melihat semua data warga
    if (['admin', 'rt', 'rw', 'sekretaris', 'bendahara'].contains(_userRole)) {
      return _wargaService.getWargaList();
    }

    return _wargaService.getWargaList().map((allWarga) {
      if (userEmail == null) return allWarga;
      try {
        final myData = allWarga.firstWhere(
          (w) => w.email.toLowerCase() == userEmail.toLowerCase(),
          orElse: () => throw Exception("User not found"),
        );
        final myNoKK = myData.noKK;
        if (myNoKK.isEmpty) return [myData];
        return allWarga.where((w) => w.noKK == myNoKK).toList();
      } catch (e) {
        return allWarga;
      }
    });
  }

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
    await _wargaService.tambahWarga(
      nama: nama,
      nik: nik,
      noKK: noKK,
      email: email,
      alamat: alamat,
      rt: rt,
      rw: rw,
      jenisKelamin: jenisKelamin,
    );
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
    await _wargaService.updateWarga(
      id: id,
      nama: nama,
      nik: nik,
      alamat: alamat,
      rt: rt,
      rw: rw,
      jenisKelamin: jenisKelamin,
    );
  }

  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {
    await _wargaService.mutasiKeluar(
      id: id,
      alasan: alasan,
      tanggalKeluar: tanggalKeluar,
    );
  }

  List<String> getUniqueRT(List<WargaModel> wargaList) {
    final rtSet = <String>{};
    for (var warga in wargaList) {
      if (warga.rt.isNotEmpty) rtSet.add(warga.rt);
    }
    return rtSet.toList()..sort();
  }

  List<String> getUniqueRW(List<WargaModel> wargaList) {
    final rwSet = <String>{};
    for (var warga in wargaList) {
      if (warga.rw.isNotEmpty) rwSet.add(warga.rw);
    }
    return rwSet.toList()..sort();
  }

  List<WargaModel> filterWargaList(
    List<WargaModel> wargaList,
    String searchQuery,
  ) {
    List<WargaModel> filtered = wargaList;
    if (_selectedFilter != 'Semua') {
      filtered = filtered.where((w) {
        if (_selectedFilter.startsWith('RT ')) {
          return w.rt == _selectedFilter.replaceFirst('RT ', '');
        }
        if (_selectedFilter.startsWith('RW ')) {
          return w.rw == _selectedFilter.replaceFirst('RW ', '');
        }
        return true;
      }).toList();
    }
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (w) =>
                w.nama.toLowerCase().contains(searchQuery.toLowerCase()) ||
                w.nik.contains(searchQuery),
          )
          .toList();
    }
    return filtered;
  }
}
