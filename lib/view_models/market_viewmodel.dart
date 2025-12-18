import 'package:flutter/foundation.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import '../services/marketplace_service.dart';
import '../models/marketplace_model.dart';

class MarketViewModel extends ChangeNotifier {
  final MarketplaceService _marketService;

  MarketViewModel({MarketplaceService? marketService})
    : _marketService = marketService ?? MarketplaceService();

  int _currentIndex = 3;
  int get currentIndex => _currentIndex;

  String _selectedCategory = 'Semua';
  String get selectedCategory => _selectedCategory;

  final List<String> categories = [
    'Semua',
    'Makanan',
    'Minuman',
    'Jasa',
    'Kebutuhan',
  ];

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Stream<List<MarketplaceModel>> get produkList =>
      _marketService.getProdukList();

  Future<void> tambahProduk({
    required String namaProduk,
    required String deskripsi,
    required int harga,
    required String kategori,
    required String penjualId,
    required String namaPenjual,
    required io.File imageFile, // WAJIB
  }) async {
    await _marketService.tambahProduk(
      penjualId: penjualId,
      namaPenjual: namaPenjual,
      namaProduk: namaProduk,
      deskripsi: deskripsi,
      harga: harga,
      kategori: kategori,
      imageFile: imageFile,
    );
  }

  Future<void> hapusProduk(String docId) async {
    await _marketService.hapusProduk(docId);
  }

  List<MarketplaceModel> filterProdukList(
    List<MarketplaceModel> produkList,
    String searchQuery,
  ) {
    List<MarketplaceModel> filtered = produkList;

    // Filter berdasarkan kategori
    if (_selectedCategory != 'Semua') {
      filtered = filtered
          .where(
            (p) => p.kategori.toLowerCase() == _selectedCategory.toLowerCase(),
          )
          .toList();
    }

    // Filter berdasarkan pencarian
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (p) =>
                p.namaProduk.toLowerCase().contains(
                  searchQuery.toLowerCase(),
                ) ||
                p.namaPenjual.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }

    return filtered;
  }

  String mapKategoriToEnglish(String kategori) {
    const Map<String, String> kategoriMap = {
      'Makanan': 'food',
      'Minuman': 'drink',
      'Jasa': 'service',
      'Kebutuhan': 'needs',
    };
    return kategoriMap[kategori] ?? 'food';
  }
}

