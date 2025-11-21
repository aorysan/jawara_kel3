import 'package:flutter/material.dart';
import '../services/riwayat_service.dart';
import '../models/riwayat_model.dart';

class RiwayatViewModel extends ChangeNotifier {
  final RiwayatService _riwayatService = RiwayatService();

  int _currentIndex = 4;
  int get currentIndex => _currentIndex;

  String _selectedFilter = 'Semua';
  String get selectedFilter => _selectedFilter;

  final List<String> categories = ['Semua', 'Keuangan', 'Warga', 'Market'];

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void setSelectedFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Stream<List<RiwayatModel>> get riwayatList =>
      _riwayatService.getCombinedRiwayat();

  List<RiwayatModel> filterRiwayatList(List<RiwayatModel> riwayatList) {
    if (_selectedFilter == 'Semua') {
      return riwayatList;
    }
    return riwayatList
        .where((item) => item.kategori == _selectedFilter)
        .toList();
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
