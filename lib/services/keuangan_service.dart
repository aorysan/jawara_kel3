import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/keuangan_model.dart';

/// Interface layanan keuangan agar bisa di-mock pada pengujian.
abstract class IKeuanganService {
  Future<void> bayarIuran({
    required String wargaId,
    required String namaWarga,
    required String bulan,
    required int nominal,
    required String metode,
  });

  Future<void> catatTransaksi({
    required String judul,
    required String jenis,
    required int nominal,
    required String kategori,
  });

  Stream<List<KeuanganModel>> getTransaksiList();

  Future<void> konfirmasiPembayaran(String docId);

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
  });
}

class KeuanganService implements IKeuanganService {
  final CollectionReference _keuanganRef = FirebaseFirestore.instance
      .collection('keuangan_iuran');

  // 1. CREATE: Input Pembayaran Iuran (Spesifik Warga)
  @override
  Future<void> bayarIuran({
    required String wargaId,
    required String namaWarga,
    required String bulan,
    required int nominal,
    required String metode, // 'transfer' atau 'tunai'
  }) async {
    try {
      await _keuanganRef.add({
        'warga_id': wargaId,
        'nama_pembayar': namaWarga,
        'judul': namaWarga, // Judul disamakan dengan nama untuk iuran
        'jenis': 'pemasukan', // Default pemasukan
        'kategori': 'iuran', // Default kategori
        'bulan': bulan,
        'nominal': nominal,
        'metode_bayar': metode,
        'status': 'pending', // Default pending, nunggu admin confirm
        'tanggal_bayar': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal input pembayaran: $e');
    }
  }

  // 2. CREATE: Catat Transaksi Umum (Bisa Pengeluaran/Pemasukan Manual)
  // Ini method yang dipanggil oleh KeuanganViewModel tadi
  @override
  Future<void> catatTransaksi({
    required String judul,
    required String jenis, // 'pemasukan' atau 'pengeluaran'
    required int nominal,
    required String kategori,
  }) async {
    try {
      await _keuanganRef.add({
        'judul': judul,
        'nama_pembayar':
            judul, // Isi nama_pembayar dengan judul agar tidak null di Model
        'jenis': jenis,
        'kategori': kategori,
        'nominal': nominal,
        'status': 'lunas', // Admin input biasanya langsung lunas
        'metode_bayar': 'tunai',
        'bulan': '-',
        'tanggal_bayar': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal mencatat transaksi: $e');
    }
  }

  // 3. READ: Ambil semua history transaksi
  @override
  Stream<List<KeuanganModel>> getTransaksiList() {
    return _keuanganRef
        .orderBy('tanggal_bayar', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return KeuanganModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }).toList();
        });
  }

  // 4. UPDATE: Konfirmasi Pembayaran
  @override
  Future<void> konfirmasiPembayaran(String docId) async {
    await _keuanganRef.doc(docId).update({'status': 'lunas'});
  }

  // 5. UPDATE: Edit Transaksi Keuangan
  @override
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
    try {
      await _keuanganRef.doc(id).update({
        'judul': judul,
        'nama_pembayar': namaWarga ?? judul,
        'jenis': jenis,
        'kategori': kategori,
        'nominal': nominal,
        'bulan': bulan,
        'metode_bayar': metode,
        'status': status,
        'tanggal_bayar': Timestamp.fromDate(tanggalBayar),
        'warga_id':
            wargaId ?? '', // Set empty string jika tidak ada warga_id spesifik
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal memperbarui transaksi: $e');
    }
  }
}
