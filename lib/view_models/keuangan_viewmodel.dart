import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/keuangan_service.dart';
import '../services/warga_service.dart';
import '../models/keuangan_model.dart';

class KeuanganViewModel extends ChangeNotifier {
  final IKeuanganService _keuanganService;
  final IWargaService _wargaService;
  final FirebaseAuth _auth;
  StreamSubscription<User?>? _authSub;

  bool _showTransaksi = true;
  bool get showTransaksi => _showTransaksi;

  int _currentIndex = 2;
  int get currentIndex => _currentIndex;

  String? _expandedKeuanganId;
  String? get expandedKeuanganId => _expandedKeuanganId;

  String _userRole = 'warga';
  String get userRole => _userRole;

  // LOGIC AKSES (RBAC)
  // RT, RW, Bendahara, Admin -> Boleh Manage (Tambah/Verifikasi)
  // Sekretaris -> HANYA LIHAT (Read Only)
  bool get canManageKeuangan =>
      ['rt', 'rw', 'bendahara', 'admin'].contains(_userRole);

  KeuanganViewModel({
    IKeuanganService? keuanganService,
    IWargaService? wargaService,
    FirebaseAuth? auth,
    bool fetchRoleOnInit = true,
  }) : _keuanganService = keuanganService ?? KeuanganService(),
       _wargaService = wargaService ?? WargaService(),
       _auth = auth ?? FirebaseAuth.instance {
    try {
      _authSub = _auth.authStateChanges().listen((user) {
        if (user == null) {
          _userRole = 'warga';
          notifyListeners();
        } else {
          fetchUserRole();
        }
      });
    } catch (_) {
      _authSub = null;
    }

    if (fetchRoleOnInit) {
      fetchUserRole();
    }
  }

  // --- REFRESH ROLE (PUBLIC) ---
  Future<void> fetchUserRole() async {
    final uid = _auth.currentUser?.uid;

    // Reset jika logout
    if (uid == null) {
      _userRole = 'warga';
      notifyListeners();
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        _userRole = doc.data()?['role'] ?? 'warga';
        if (kDebugMode) {
          print(
            'DEBUG KeuanganViewModel - User Role: $_userRole, canManageKeuangan: $canManageKeuangan',
          );
        }
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print("Error fetch role keuangan: $e");
    }
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void setShowTransaksi(bool value) {
    _showTransaksi = value;
    notifyListeners();
  }

  void toggleExpandedKeuangan(String? keuanganId) {
    _expandedKeuanganId = (_expandedKeuanganId == keuanganId)
        ? null
        : keuanganId;
    notifyListeners();
  }

  // LOGIC STREAM TRANSAKSI (Filter by Role/Family)
  Stream<List<KeuanganModel>> get transaksiList {
    // 1. PENGURUS: Lihat Semua Data
    if (['rt', 'rw', 'sekretaris', 'bendahara', 'admin'].contains(_userRole)) {
      return _keuanganService.getTransaksiList();
    }

    // 2. WARGA BIASA: Lihat data Keluarga Sendiri (Sesuai No KK)
    final userEmail = _auth.currentUser?.email;

    return _wargaService
        .getWargaList()
        .asyncMap((wargaList) async {
          List<String> familyNames = [];
          if (userEmail != null) {
            try {
              // Cari data diri sendiri
              final myData = wargaList.firstWhere(
                (w) => w.email.toLowerCase() == userEmail.toLowerCase(),
              );
              // Cari anggota keluarga lain (No KK sama)
              if (myData.noKK.isNotEmpty) {
                familyNames = wargaList
                    .where((w) => w.noKK == myData.noKK)
                    .map((w) => w.nama.toLowerCase())
                    .toList();
              } else {
                familyNames = [myData.nama.toLowerCase()];
              }
            } catch (_) {
              // Kalau user tidak ketemu di data warga
            }
          }
          return familyNames;
        })
        .asyncExpand((familyNames) {
          return _keuanganService.getTransaksiList().map((transaksiList) {
            if (familyNames.isEmpty) {
              return <KeuanganModel>[]; // Return kosong jika user tidak valid
            }

            // Filter transaksi berdasarkan nama anggota keluarga
            return transaksiList.where((transaksi) {
              return familyNames.contains(transaksi.namaWarga.toLowerCase());
            }).toList();
          });
        });
  }

  // --- ACTIONS ---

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

  Future<void> catatTransaksi({
    required String judul,
    required String jenis,
    required int nominal,
    required String kategori,
  }) async {
    await _keuanganService.catatTransaksi(
      judul: judul,
      jenis: jenis,
      nominal: nominal,
      kategori: kategori,
    );
  }

  Future<void> konfirmasiPembayaran(String docId) async {
    await _keuanganService.konfirmasiPembayaran(docId);
  }

  Future<void> updateKeuangan({
    required String id,
    required String judul,
    required String jenis,
    required String kategori,
    required int nominal,
    required String bulan,
    required String metode,
    required String status,
    required DateTime tanggalBayar,
    String? wargaId,
    String? namaWarga,
  }) async {
    await _keuanganService.updateKeuangan(
      id: id,
      judul: judul,
      jenis: jenis,
      kategori: kategori,
      nominal: nominal,
      bulan: bulan,
      metode: metode,
      status: status,
      tanggalBayar: tanggalBayar,
      wargaId: wargaId,
      namaWarga: namaWarga,
    );
  }

  // HELPER PERHITUNGAN

  List<KeuanganModel> filterTransaksiList(List<KeuanganModel> allData) {
    if (_showTransaksi) {
      return allData; // Tampilkan Semua (Lunas & Pending)
    } else {
      return allData.where((item) => item.status == 'pending').toList();
    }
  }

  // Hitung Pemasukan (Status Lunas & Jenis Pemasukan)
  int calculateTotalPemasukan(List<KeuanganModel> allData) {
    return allData
        .where((item) => item.status == 'lunas' && item.jenis == 'pemasukan')
        .fold(0, (jumlah, item) => jumlah + item.nominal);
  }

  // Hitung Pengeluaran
  int calculateTotalPengeluaran(List<KeuanganModel> allData) {
    return allData
        .where((item) => item.jenis == 'pengeluaran')
        .fold(0, (jumlah, item) => jumlah + item.nominal);
  }

  // Hitung Saldo Kas (Pemasukan Lunas - Pengeluaran)
  int calculateSaldoKas(List<KeuanganModel> allData) {
    final pemasukan = calculateTotalPemasukan(allData);
    final pengeluaran = calculateTotalPengeluaran(allData);
    return pemasukan - pengeluaran;
  }

  // Hitung Tunggakan (Status Pending)
  int calculateTotalTunggakan(List<KeuanganModel> allData) {
    return allData
        .where((item) => item.status == 'pending')
        .fold(0, (jumlah, item) => jumlah + item.nominal);
  }

  int countPendingTransactions(List<KeuanganModel> allData) {
    return allData.where((item) => item.status == 'pending').length;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
