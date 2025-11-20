import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/keuangan_model.dart';

class KeuanganService {
  final CollectionReference _keuanganRef = FirebaseFirestore.instance
      .collection('keuangan_iuran');

  // 1. CREATE: Input Pembayaran Baru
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
        'bulan': bulan,
        'nominal': nominal,
        'metode_bayar': metode,
        'status': 'pending', // Default pending, nunggu admin confirm
        'tanggal_bayar': FieldValue.serverTimestamp(), // Waktu server
      });
    } catch (e) {
      throw Exception('Gagal input pembayaran: $e');
    }
  }

  // 2. READ: Ambil semua history transaksi (Diurutkan dari yg terbaru)
  Stream<List<KeuanganModel>> getTransaksiList() {
    return _keuanganRef
        .orderBy('tanggal_bayar', descending: true) // Yang baru di atas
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

  // 3. UPDATE: Konfirmasi Pembayaran (Fitur Admin)
  Future<void> konfirmasiPembayaran(String docId) async {
    await _keuanganRef.doc(docId).update({'status': 'lunas'});
  }
}
