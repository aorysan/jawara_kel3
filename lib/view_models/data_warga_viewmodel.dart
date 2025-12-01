import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  }) async {
    await _wargaService.tambahWarga(
      nama: nama,
      nik: nik,
      noKK: noKK,
      email: email,
      alamat: alamat,
      rt: rt,
      rw: rw,
    );
  }

  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
  }) async {
    await _wargaService.updateWarga(
      id: id,
      nama: nama,
      nik: nik,
      alamat: alamat,
      rt: rt,
      rw: rw,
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

    // Filter berdasarkan kategori
    if (_selectedFilter != 'Semua') {
      filtered = filtered.where((w) {
        if (_selectedFilter.startsWith('RT ')) {
          final rtValue = _selectedFilter.replaceFirst('RT ', '');
          return w.rt == rtValue;
        }
        if (_selectedFilter.startsWith('RW ')) {
          final rwValue = _selectedFilter.replaceFirst('RW ', '');
          return w.rw == rwValue;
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
