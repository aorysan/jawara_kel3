import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../models/dashboard_model.dart';

class DashboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream Gabungan untuk Dashboard
  Stream<DashboardModel> getDashboardStats() {
    late StreamController<DashboardModel> controller;

    // Variable Penampung
    int countWarga = 0;
    int countProduk = 0;
    List<DocumentSnapshot> listKeuangan = [];

    // Fungsi Hitung Ulang
    void recalculate() {
      int pemasukan = 0;
      int tunggakan = 0;
      int orangLunas = 0;
      int orangNunggak = 0;

      for (var doc in listKeuangan) {
        final data = doc.data() as Map<String, dynamic>;
        final nominal = data['nominal'] ?? 0;
        final status = data['status'] ?? 'pending';

        if (status == 'lunas') {
          pemasukan += nominal as int;
          orangLunas++;
        } else {
          tunggakan += nominal as int;
          orangNunggak++;
        }
      }

      // Kirim data baru ke UI
      if (!controller.isClosed) {
        controller.add(
          DashboardModel(
            totalWarga: countWarga,
            totalProduk: countProduk,
            totalPemasukan: pemasukan,
            totalTunggakan: tunggakan,
            wargaAktif: orangLunas,
            wargaNunggak: orangNunggak,
          ),
        );
      }
    }

    controller = StreamController<DashboardModel>(
      onListen: () {
        // 1. Dengar Data Warga
        _db.collection('warga_data').snapshots().listen((snap) {
          countWarga = snap.docs.length;
          recalculate();
        });

        // 2. Dengar Data Produk
        _db.collection('marketplace_produk').snapshots().listen((snap) {
          countProduk = snap.docs.length;
          recalculate();
        });

        // 3. Dengar Data Keuangan
        _db.collection('keuangan_iuran').snapshots().listen((snap) {
          listKeuangan = snap.docs;
          recalculate();
        });
      },
    );

    return controller.stream;
  }
}
