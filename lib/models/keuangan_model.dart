import 'package:cloud_firestore/cloud_firestore.dart';

class KeuanganModel {
  final String id;
  final String wargaId;
  final String namaWarga; // Digunakan untuk UI nama pembayar
  final String
  judul; // Field baru: Judul transaksi (bisa nama orang atau nama barang belanja)
  final String jenis; // Field baru: 'pemasukan' atau 'pengeluaran'
  final String kategori; // Field baru: 'iuran', 'belanja', 'donasi'
  final String bulan;
  final int nominal;
  final String status; // "pending", "lunas", "ditolak"
  final String metode; // "tunai", "transfer"
  final DateTime tanggalBayar;

  KeuanganModel({
    required this.id,
    required this.wargaId,
    required this.namaWarga,
    required this.judul,
    required this.jenis,
    required this.kategori,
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
      // Fallback: Jika data lama tidak ada 'judul', pakai 'nama_pembayar'
      namaWarga: data['nama_pembayar'] ?? data['judul'] ?? 'Tanpa Nama',
      judul: data['judul'] ?? data['nama_pembayar'] ?? 'Transaksi',
      // Default ke 'pemasukan' untuk data lama
      jenis: data['jenis'] ?? 'pemasukan',
      kategori: data['kategori'] ?? 'iuran',
      bulan: data['bulan'] ?? '-',
      nominal: data['nominal'] ?? 0,
      status: data['status'] ?? 'pending',
      metode: data['metode_bayar'] ?? 'tunai',
      tanggalBayar:
          (data['tanggal_bayar'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'warga_id': wargaId,
      'nama_pembayar': namaWarga,
      'judul': judul,
      'jenis': jenis,
      'kategori': kategori,
      'bulan': bulan,
      'nominal': nominal,
      'status': status,
      'metode_bayar': metode,
      'tanggal_bayar': Timestamp.fromDate(tanggalBayar),
    };
  }
}

