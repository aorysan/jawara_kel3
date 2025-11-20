import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart'; // Opsional: Tapi kita pakai cara manual Dart saja biar tidak perlu install package tambahan
import 'dart:async';
import '../models/riwayat_model.dart';

class RiwayatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fungsi Sakti: Menggabungkan 3 Stream menjadi 1
  Stream<List<RiwayatModel>> getCombinedRiwayat() {
    // 1. Stream Keuangan
    final keuanganStream = _db
        .collection('keuangan_iuran')
        .orderBy('tanggal_bayar', descending: true)
        .limit(20) // Ambil 20 terakhir aja biar ringan
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RiwayatModel.fromKeuangan(doc.data()))
              .toList(),
        );

    // 2. Stream Warga
    final wargaStream = _db
        .collection('warga_data')
        .orderBy('created_at', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RiwayatModel.fromWarga(doc.data()))
              .toList(),
        );

    // 3. Stream Market
    final marketStream = _db
        .collection('marketplace_produk')
        .orderBy('created_at', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RiwayatModel.fromMarket(doc.data()))
              .toList(),
        );

    // GABUNGKAN KETIGANYA (Manual Merge tanpa rxdart agar kamu tidak repot)
    // Kita gunakan StreamController untuk membuat stream custom
    late StreamController<List<RiwayatModel>> controller;

    // Variable penampung sementara
    List<RiwayatModel> listKeuangan = [];
    List<RiwayatModel> listWarga = [];
    List<RiwayatModel> listMarket = [];

    void emitCombined() {
      // Gabung semua list
      final combined = [...listKeuangan, ...listWarga, ...listMarket];
      // Urutkan lagi berdasarkan tanggal terbaru (Descending)
      combined.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      // Kirim ke UI
      if (!controller.isClosed) controller.add(combined);
    }

    controller = StreamController<List<RiwayatModel>>(
      onListen: () {
        // Dengarkan Keuangan
        keuanganStream.listen((data) {
          listKeuangan = data;
          emitCombined();
        });
        // Dengarkan Warga
        wargaStream.listen((data) {
          listWarga = data;
          emitCombined();
        });
        // Dengarkan Market
        marketStream.listen((data) {
          listMarket = data;
          emitCombined();
        });
      },
    );

    return controller.stream;
  }
}
