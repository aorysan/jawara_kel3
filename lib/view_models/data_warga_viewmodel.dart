import 'package:flutter/foundation.dart';
import '../services/warga_service.dart';
import '../models/warga_model.dart';

class DataWargaViewModel extends ChangeNotifier {
  final WargaService _wargaService = WargaService();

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

  Stream<List<WargaModel>> get wargaList => _wargaService.getWargaList();

  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
  }) async {
    await _wargaService.tambahWarga(
      nama: nama,
      nik: nik,
      alamat: alamat,
      rt: rt,
      rw: rw,
    );
  }

  Future<void> hapusWarga(String docId) async {
    await _wargaService.hapusWarga(docId);
  }

  List<WargaModel> filterWargaList(
    List<WargaModel> wargaList,
    String searchQuery,
  ) {
    List<WargaModel> filtered = wargaList;

    // Filter berdasarkan kategori
    if (_selectedFilter != 'Semua') {
      filtered = filtered.where((w) {
        if (_selectedFilter == 'RT 01') return w.rt == '01';
        if (_selectedFilter == 'RT 02') return w.rt == '02';
        if (_selectedFilter == 'RW 05') return w.rw == '05';
        return true;
      }).toList();
    }

    // Filter berdasarkan pencarian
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
