import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/warga_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WargaService {
  final CollectionReference _wargaRef = FirebaseFirestore.instance.collection(
    'warga_data',
  );
  final CollectionReference _usersRef = FirebaseFirestore.instance.collection(
    'users',
  );

  // --- FUNGSI TAMBAH WARGA + BUAT AKUN LOGIN ---
  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
  }) async {
    FirebaseApp? tempApp;
    try {
      // 1. SETUP: Buat instance Firebase "Cadangan"
      // Tujuannya agar saat create user baru, Admin yang sedang login TIDAK ikut logout
      FirebaseOptions currentOptions = Firebase.app().options;
      String tempAppName = 'tempApp_${DateTime.now().millisecondsSinceEpoch}';

      tempApp = await Firebase.initializeApp(
        name: tempAppName,
        options: currentOptions,
      );

      // 2. ACTION: Buat Akun di Firebase Auth menggunakan App Cadangan
      // Password default kita set: '123456'
      UserCredential userCredential =
          await FirebaseAuth.instanceFor(
            app: tempApp,
          ).createUserWithEmailAndPassword(
            email: email,
            password: 'password', // <--- PASSWORD DEFAULT UNTUK WARGA BARU
          );

      String newUid = userCredential.user!.uid;

      // 3. SIMPAN DATA KE 2 TEMPAT (Batch Write biar aman)
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // A. Simpan ke collection 'users' (Untuk Role & Login)
      DocumentReference userDoc = _usersRef.doc(newUid);
      batch.set(userDoc, {
        'uid': newUid,
        'email': email,
        'nama_lengkap': nama,
        'role': 'warga', // Role otomatis Warga
        'status_akun': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
      });

      // B. Simpan ke collection 'warga_data' (Data Kependudukan Lengkap)
      // Kita pakai UID yang sama biar gampang dilacak, atau auto-id juga boleh
      DocumentReference wargaDoc = _wargaRef
          .doc(); // Auto ID untuk dokumen warga

      String dummyFoto = "https://ui-avatars.com/api/?name=$nama&size=200";

      batch.set(wargaDoc, {
        'uid_akun': newUid, // Link ke akun loginnya
        'nama': nama,
        'nik': nik,
        'no_kk': noKK,
        'email': email,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'jenis_kelamin': jenisKelamin,
        'foto_ktp_url': dummyFoto,
        'status': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
      });

      // Eksekusi Simpan
      await batch.commit();

      // 4. CLEANUP: Hapus app cadangan
      await tempApp.delete();
    } catch (e) {
      // Pastikan app cadangan dihapus kalau error
      if (tempApp != null) await tempApp.delete();
      throw Exception('Gagal menambah warga & akun: $e');
    }
  }

  Stream<List<WargaModel>> getWargaList() {
    return _wargaRef.orderBy('created_at', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return WargaModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
  }) async {
    try {
      String dummyFoto = "https://ui-avatars.com/api/?name=$nama&size=200";

      await _wargaRef.doc(id).update({
        'nama': nama,
        'nik': nik,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'jenis_kelamin': jenisKelamin,
        'foto_ktp_url': dummyFoto,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal memperbarui data warga: $e');
    }
  }

  Future<void> mutasiKeluar({
    required String id, // ID Dokumen Warga
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {
    try {
      // 1. Ambil data warga dulu untuk mencari 'uid_akun'
      // (Kita butuh tahu akun login mana yang harus dimatikan)
      DocumentSnapshot docSnap = await _wargaRef.doc(id).get();
      if (!docSnap.exists) throw Exception("Data warga tidak ditemukan");

      Map<String, dynamic> data = docSnap.data() as Map<String, dynamic>;
      String? uidAkun =
          data['uid_akun']; // Field ini tersimpan saat tambahWarga

      // 2. Lakukan Batch Update agar atomik (sukses semua atau gagal semua)
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // A. Update Data Warga (Jadi tidak aktif)
      batch.update(_wargaRef.doc(id), {
        'status': 'tidak aktif', // Status kependudukan
        'alasan_keluar': alasan,
        'tanggal_keluar': Timestamp.fromDate(tanggalKeluar),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // B. Update Data Akun User (Jadi nonaktif login)
      if (uidAkun != null) {
        DocumentReference userRef = FirebaseFirestore.instance
            .collection('users')
            .doc(uidAkun);
        batch.update(userRef, {
          'status_akun': 'nonaktif', // Flag untuk memblokir login
        });
      }

      // Eksekusi
      await batch.commit();
    } catch (e) {
      throw Exception('Gagal melakukan mutasi keluar: $e');
    }
  }
}
