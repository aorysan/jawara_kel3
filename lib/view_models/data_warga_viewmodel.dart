import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/warga_service.dart';
import '../models/warga_model.dart';

class DataWargaViewModel extends ChangeNotifier {
  final IWargaService _wargaService;
  final FirebaseAuth _auth;
  late final StreamSubscription<User?>? _authSub;

  int _currentIndex = 1;
  int get currentIndex => _currentIndex;

  String _selectedFilter = 'Semua';
  String get selectedFilter => _selectedFilter;

  String? _expandedWargaId;
  String? get expandedWargaId => _expandedWargaId;

  String _userRole = 'warga';
  String get userRole => _userRole;

  // LOGIC AKSES (RBAC)
  // Hanya Sekretaris dan Admin yang bisa manage warga (tambah, edit, mutasi)
  // RT, RW, Bendahara hanya bisa melihat
  bool get canManageWarga => ['sekretaris', 'admin'].contains(_userRole);

  DataWargaViewModel({
    IWargaService? wargaService,
    FirebaseAuth? auth,
    bool fetchRoleOnInit = true,
  }) : _wargaService = wargaService ?? WargaService(),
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
      // In unit tests, a Fake FirebaseAuth may not implement authStateChanges
      _authSub = null;
    }

    if (fetchRoleOnInit) {
      fetchUserRole(); // Panggil saat inisialisasi
    }
  }

  // --- REFRESH ROLE ---
  Future<void> fetchUserRole() async {
    final uid = _auth.currentUser?.uid;

    // Reset ke default jika logout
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
            'DEBUG DataWargaViewModel - User Role: $_userRole, canManageWarga: $canManageWarga',
          );
        }
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetch role: $e");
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

  // LOGIC STREAM DATA WARGA (Filter by Role)
  Stream<List<WargaModel>> get wargaList {
    final userEmail = _auth.currentUser?.email;

    // 1. PENGURUS: Bisa lihat SEMUA data
    if (['admin', 'rt', 'rw', 'sekretaris', 'bendahara'].contains(_userRole)) {
      return _wargaService.getWargaList();
    }

    // 2. WARGA BIASA: Hanya bisa lihat data KELUARGANYA SENDIRI
    return _wargaService.getWargaList().map((allWarga) {
      if (userEmail == null) return <WargaModel>[];
      try {
        // Cari data diri sendiri dulu
        final myData = allWarga.firstWhere(
          (w) => w.email.toLowerCase() == userEmail.toLowerCase(),
          orElse: () => throw Exception("User not found"),
        );

        final myNoKK = myData.noKK;

        // Kalau No KK kosong, cuma lihat diri sendiri
        if (myNoKK.isEmpty) return [myData];

        // Kalau punya KK, lihat satu keluarga
        return allWarga.where((w) => w.noKK == myNoKK).toList();
      } catch (e) {
        return <WargaModel>[];
      }
    });
  }

  // --- ACTIONS (CRUD) ---

  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    String? fotoUrl,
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
      fotoUrl: fotoUrl,
    );
  }

  // PERBAIKAN: Update Warga sekarang menerima uidAkun dan role
  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    required String uidAkun, // Tambahan
    required String role, // Tambahan
    required String fotoUrl,
  }) async {
    await _wargaService.updateWarga(
      id: id,
      nama: nama,
      nik: nik,
      alamat: alamat,
      rt: rt,
      rw: rw,
      jenisKelamin: jenisKelamin,
      uidAkun: uidAkun,
      newRole: role,
      fotoUrl: fotoUrl,
    );
    notifyListeners(); // Refresh UI jika perlu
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

  // HELPER UNTUK UI FILTER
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

    // Filter RT/RW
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

    // Filter Search
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (w) =>
                w.nama.toLowerCase().contains(query) || w.nik.contains(query),
          )
          .toList();
    }
    return filtered;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
