import 'package:cloud_firestore/cloud_firestore.dart';

class RiwayatModel {
  final String judul;
  final String detail;
  final DateTime tanggal;
  final String kategori; // 'Keuangan', 'Warga', 'Market'

  RiwayatModel({
    required this.judul,
    required this.detail,
    required this.tanggal,
    required this.kategori,
  });

  // Converter dari Data Keuangan
  factory RiwayatModel.fromKeuangan(Map<String, dynamic> data) {
    final date =
        (data['tanggal_bayar'] as Timestamp?)?.toDate() ?? DateTime.now();
    final nominal = data['nominal'] ?? 0;
    final nama = data['nama_pembayar'] ?? 'Warga';
    final status = data['status'] ?? 'pending';

    return RiwayatModel(
      judul: status == 'lunas' ? 'Pembayaran Diterima' : 'Pembayaran Menunggu',
      detail: '$nama - Rp $nominal (${data['bulan']})',
      tanggal: date,
      kategori: 'Keuangan',
    );
  }

  // Converter dari Data Warga
  factory RiwayatModel.fromWarga(Map<String, dynamic> data) {
    final date = (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now();
    return RiwayatModel(
      judul: 'Warga Baru Ditambahkan',
      detail: '${data['nama']} bergabung menjadi warga',
      tanggal: date,
      kategori: 'Warga',
    );
  }

  // Converter dari Data Market
  factory RiwayatModel.fromMarket(Map<String, dynamic> data) {
    final date = (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now();
    return RiwayatModel(
      judul: 'Produk Baru Dijual',
      detail: '${data['nama_produk']} - Rp ${data['harga']}',
      tanggal: date,
      kategori: 'Market',
    );
  }
}

