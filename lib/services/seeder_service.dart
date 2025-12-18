import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SeederService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fungsi ini dipanggil sekali saja lewat tombol rahasia/tombol debug
  Future<void> seedDatabase() async {
    debugPrint("Mulai seeding data...");

    // 1. Buat Data Warga Dummy
    // Kita pakai batch write agar masuk semua atau gagal semua
    WriteBatch batch = _firestore.batch();

    List<Map<String, dynamic>> dummyWarga = [
      {
        'nama': 'Budi Santoso',
        'nik': '3573010101900001',
        'alamat': 'Jl. Merak No. 10',
        'rt': '01',
        'rw': '05',
        'status_pernikahan': 'Menikah',
        'pekerjaan': 'PNS',
        'foto_ktp_url':
            'https://ui-avatars.com/api/?name=Produk&size=400', // Gambar placeholder sementara
      },
      {
        'nama': 'Siti Aminah',
        'nik': '3573010101950002',
        'alamat': 'Jl. Merak No. 12',
        'rt': '01',
        'rw': '05',
        'status_pernikahan': 'Belum Menikah',
        'pekerjaan': 'Mahasiswa',
        'foto_ktp_url': 'https://ui-avatars.com/api/?name=Warga+1&size=400',
      },
      {
        'nama': 'Joko Anwar',
        'nik': '3573010101880003',
        'alamat': 'Jl. Kutilang No. 5',
        'rt': '02',
        'rw': '05',
        'status_pernikahan': 'Cerai Hidup',
        'pekerjaan': 'Wiraswasta',
        'foto_ktp_url': 'https://ui-avatars.com/api/?name=Warga+2&size=400',
      },
    ];

    // Masukkan ke collection 'warga_data'
    for (var data in dummyWarga) {
      // Kita bikin ID dokumennya otomatis generate
      DocumentReference docRef = _firestore.collection('warga_data').doc();
      batch.set(docRef, data);
    }

    // 2. Buat Data Iuran Dummy (Agar Modul Keuangan ada isinya)
    List<Map<String, dynamic>> dummyIuran = [
      {
        'bulan': 'Oktober 2025',
        'nominal': 50000,
        'status': 'lunas',
        'tanggal_bayar': Timestamp.now(),
        'nama_pembayar':
            'Budi Santoso', // Nanti idealnya pakai ID, tapi ini utk display dulu
      },
      {
        'bulan': 'Oktober 2025',
        'nominal': 50000,
        'status': 'pending',
        'tanggal_bayar': Timestamp.now(),
        'nama_pembayar': 'Siti Aminah',
      },
    ];

    for (var data in dummyIuran) {
      DocumentReference docRef = _firestore.collection('keuangan_iuran').doc();
      batch.set(docRef, data);
    }

    // Commit (Eksekusi) upload data
    await batch.commit();
    debugPrint("Seeding selesai! Database sudah terisi.");
  }
}

