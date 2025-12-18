import 'package:cloud_firestore/cloud_firestore.dart';

class AktivitasModel {
  final String? id;
  final String judul;
  final String deskripsi;
  final DateTime tanggal;
  final String kategori; // 'Keuangan', 'Warga', 'Market', 'Lainnya'
  final DateTime createdAt;

  AktivitasModel({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.tanggal,
    required this.kategori,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Dari Firestore
  factory AktivitasModel.fromMap(Map<String, dynamic> data, String id) {
    return AktivitasModel(
      id: id,
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      kategori: data['kategori'] ?? 'Lainnya',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal': Timestamp.fromDate(tanggal),
      'kategori': kategori,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  // Untuk membandingkan tanggal (tanpa waktu)
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

