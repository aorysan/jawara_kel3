import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/keuangan_service.dart';
import '../services/warga_service.dart';
import '../models/keuangan_model.dart';

class KeuanganViewModel extends ChangeNotifier {
  final KeuanganService _keuanganService = KeuanganService();
  final WargaService _wargaService = WargaService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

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

  Stream<List<KeuanganModel>> get transaksiList {
    final userEmail = _auth.currentUser?.email;

    return _wargaService
        .getWargaList()
        .asyncMap((wargaList) async {
          List<String> familyNames = [];

          if (userEmail != null) {
            try {
              final myData = wargaList.firstWhere(
                (w) => w.email.toLowerCase() == userEmail.toLowerCase(),
              );

              if (myData.noKK.isNotEmpty) {
                familyNames = wargaList
                    .where((w) => w.noKK == myData.noKK)
                    .map((w) => w.nama.toLowerCase())
                    .toList();
              } else {
                familyNames = [myData.nama.toLowerCase()];
              }
            } catch (_) {}
          }
          return familyNames;
        })
        .asyncExpand((familyNames) {
          return _keuanganService.getTransaksiList().map((transaksiList) {
            if (familyNames.isEmpty) return transaksiList;

            return transaksiList.where((transaksi) {
              return familyNames.contains(transaksi.namaWarga.toLowerCase());
            }).toList();
          });
        });
  }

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
      return allData;
    } else {
      return allData.where((item) => item.status == 'pending').toList();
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
