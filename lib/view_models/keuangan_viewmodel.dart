import 'package:flutter/foundation.dart';
import '../services/keuangan_service.dart';
import '../models/keuangan_model.dart';

class KeuanganViewModel extends ChangeNotifier {
  final KeuanganService _keuanganService = KeuanganService();

  bool _showTransaksi = true;
  bool get showTransaksi => _showTransaksi;

  int _currentIndex = 2;
  int get currentIndex => _currentIndex;

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void setShowTransaksi(bool value) {
    _showTransaksi = value;
    notifyListeners();
  }

  Stream<List<KeuanganModel>> get transaksiList =>
      _keuanganService.getTransaksiList();

  Future<void> bayarIuran({
    required String wargaId,
    required String namaWarga,
    required String bulan,
    required int nominal,
    required String metode,
  }) async {
    await _keuanganService.bayarIuran(
      wargaId: wargaId,
      namaWarga: namaWarga,
      bulan: bulan,
      nominal: nominal,
      metode: metode,
    );
  }

  Future<void> konfirmasiPembayaran(String docId) async {
    await _keuanganService.konfirmasiPembayaran(docId);
  }

  List<KeuanganModel> filterTransaksiList(List<KeuanganModel> allData) {
    if (_showTransaksi) {
      return allData; // Tampilkan semua history di tab Transaksi
    } else {
      return allData
          .where((item) => item.status == 'pending')
          .toList(); // Hanya pending di tab Tunggakan
    }
  }

  int calculateTotalPemasukan(List<KeuanganModel> allData) {
    return allData
        .where((item) => item.status == 'lunas')
        .fold(0, (sum, item) => sum + item.nominal);
  }

  int calculateTotalTunggakan(List<KeuanganModel> allData) {
    return allData
        .where((item) => item.status == 'pending')
        .fold(0, (sum, item) => sum + item.nominal);
  }

  int countPendingTransactions(List<KeuanganModel> allData) {
    return allData.where((item) => item.status == 'pending').length;
  }
}
