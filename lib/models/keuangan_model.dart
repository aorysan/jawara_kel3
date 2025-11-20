import 'package:cloud_firestore/cloud_firestore.dart';

class KeuanganModel {
  final String id;
  final String wargaId;
  final String namaWarga; // Kita simpan namanya biar gampang nampilin
  final String bulan; // Contoh: "Oktober 2025"
  final int nominal;
  final String status; // "pending", "lunas", "ditolak"
  final String metode; // "tunai", "transfer"
  final DateTime tanggalBayar;

  KeuanganModel({
    required this.id,
    required this.wargaId,
    required this.namaWarga,
    required this.bulan,
    required this.nominal,
    required this.status,
    required this.metode,
    required this.tanggalBayar,
  });

  factory KeuanganModel.fromMap(Map<String, dynamic> data, String id) {
    return KeuanganModel(
      id: id,
      wargaId: data['warga_id'] ?? '',
      namaWarga: data['nama_pembayar'] ?? 'Tanpa Nama',
      bulan: data['bulan'] ?? '',
      nominal: data['nominal'] ?? 0,
      status: data['status'] ?? 'pending',
      metode: data['metode_bayar'] ?? 'tunai',
      // Convert Firestore Timestamp to Dart DateTime
      tanggalBayar: (data['tanggal_bayar'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'warga_id': wargaId,
      'nama_pembayar': namaWarga,
      'bulan': bulan,
      'nominal': nominal,
      'status': status,
      'metode_bayar': metode,
      'tanggal_bayar': Timestamp.fromDate(tanggalBayar),
    };
  }
}
