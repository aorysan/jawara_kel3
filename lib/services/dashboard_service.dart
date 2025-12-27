import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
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
      Map<String, Map<String, int>> monthlyData = {};

      // Inisialisasi 12 bulan
      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      for (var month in months) {
        monthlyData[month] = {'lunas': 0, 'pending': 0, 'pengeluaran': 0};
      }

      for (var doc in listKeuangan) {
        final data = doc.data() as Map<String, dynamic>;
        final nominal = (data['nominal'] ?? 0) as int;
        final status = (data['status'] ?? 'pending').toString().toLowerCase();
        final jenis = (data['jenis'] ?? 'pemasukan').toString().toLowerCase();
        final rawBulan = (data['bulan'] ?? '').toString();

        // Normalisasi nama bulan: ambil kata pertama sebelum spasi (hilangkan tahun), kapitalisasi awal
        String bulan = rawBulan.trim();
        if (bulan.contains(' ')) {
          bulan = bulan.split(' ').first;
        }
        bulan = bulan.isNotEmpty
            ? bulan[0].toUpperCase() + bulan.substring(1).toLowerCase()
            : '';

        // Debug: print data
        debugPrint(
          'Data keuangan: bulan=$bulan (raw=$rawBulan), status=$status, nominal=$nominal',
        );

        if (jenis == 'pengeluaran') {
          // total pengeluaran tidak ditampilkan di header; cukup per-bulan
        } else {
          if (status == 'lunas') {
            pemasukan += nominal;
            orangLunas++;
          } else {
            tunggakan += nominal;
            orangNunggak++;
          }
        }

        // Hitung data per bulan (abaikan jika bulan tidak terdaftar)
        if (bulan.isNotEmpty && monthlyData.containsKey(bulan)) {
          if (jenis == 'pengeluaran') {
            monthlyData[bulan]!['pengeluaran'] =
                monthlyData[bulan]!['pengeluaran']! + nominal;
          } else {
            if (status == 'lunas') {
              monthlyData[bulan]!['lunas'] =
                  monthlyData[bulan]!['lunas']! + nominal;
            } else {
              monthlyData[bulan]!['pending'] =
                  monthlyData[bulan]!['pending']! + nominal;
            }
          }
        }
      }

      // Debug: print monthlyData sebelum dikirim
      debugPrint('Mengirim monthlyData: $monthlyData');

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
            monthlyData: monthlyData,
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
