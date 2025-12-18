import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/warga_model.dart';

/// Interface layanan warga agar bisa di-mock pada pengujian
abstract class IWargaService {
  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    String? fotoUrl,
  });

  Stream<List<WargaModel>> getWargaList();

  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    required String uidAkun,
    required String newRole,
    required String fotoUrl,
  });

  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  });
}

class WargaService implements IWargaService {
  final CollectionReference _wargaRef = FirebaseFirestore.instance.collection(
    'warga_data',
  );
  final CollectionReference _usersRef = FirebaseFirestore.instance.collection(
    'users',
  );

  // --- FUNGSI TAMBAH WARGA + BUAT AKUN LOGIN ---
  @override
  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    String? fotoUrl,
  }) async {
    FirebaseApp? tempApp;
    try {
      // 1. SETUP: Buat instance Firebase "Cadangan"
      FirebaseOptions currentOptions = Firebase.app().options;
      String tempAppName = 'tempApp_${DateTime.now().millisecondsSinceEpoch}';

      tempApp = await Firebase.initializeApp(
        name: tempAppName,
        options: currentOptions,
      );

      // 2. ACTION: Buat Akun di Firebase Auth menggunakan App Cadangan
      UserCredential userCredential =
          await FirebaseAuth.instanceFor(
            app: tempApp,
          ).createUserWithEmailAndPassword(
            email: email,
            password: 'password', // Password default
          );

      String newUid = userCredential.user!.uid;

      // 3. SIMPAN DATA KE 2 TEMPAT (Batch Write)
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // A. Simpan ke collection 'users'
      DocumentReference userDoc = _usersRef.doc(newUid);
      batch.set(userDoc, {
        'uid': newUid,
        'email': email,
        'nama_lengkap': nama,
        'role': 'warga',
        'status_akun': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
      });

      // B. Simpan ke collection 'warga_data'
      DocumentReference wargaDoc = _wargaRef.doc();
      batch.set(wargaDoc, {
        'uid_akun': newUid, // Link ke akun login
        'nama': nama,
        'nik': nik,
        'no_kk': noKK,
        'email': email,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'jenis_kelamin': jenisKelamin,
        'foto_ktp_url':
            fotoUrl ?? "https://ui-avatars.com/api/?name=$nama&size=200",
        'status': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      await tempApp.delete();
    } catch (e) {
      if (tempApp != null) await tempApp.delete();
      throw Exception('Gagal menambah warga & akun: $e');
    }
  }

  @override
  Stream<List<WargaModel>> getWargaList() {
    return _wargaRef.orderBy('created_at', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return WargaModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // --- UPDATE WARGA (PROFIL & JABATAN) ---
  @override
  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    // Parameter Wajib untuk update Role
    required String uidAkun,
    required String newRole,
    required String fotoUrl,
  }) async {
    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();

      // 1. Update Profil Warga
      batch.update(_wargaRef.doc(id), {
        'nama': nama,
        'nik': nik,
        'alamat': alamat,
        'rt': rt,
        'rw': rw,
        'jenis_kelamin': jenisKelamin,
        'foto_ktp_url': fotoUrl,
        'updated_at': FieldValue.serverTimestamp(),
      });

      // 2. Update Role User (Jika UID ada)
      if (uidAkun.isNotEmpty) {
        DocumentReference userRef = _usersRef.doc(uidAkun);
        batch.update(userRef, {
          'role': newRole,
          'nama_lengkap': nama, // Update nama di akun juga biar sinkron
        });
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Gagal memperbarui data warga: $e');
    }
  }

  // --- MUTASI KELUAR (NONAKTIFKAN WARGA & AKUN) ---
  @override
  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {
    try {
      // 1. Cari UID Akun dulu
      DocumentSnapshot docSnap = await _wargaRef.doc(id).get();
      if (!docSnap.exists) throw Exception("Data warga tidak ditemukan");

      Map<String, dynamic> data = docSnap.data() as Map<String, dynamic>;
      String? uidAkun = data['uid_akun'];

      WriteBatch batch = FirebaseFirestore.instance.batch();

      // A. Update Status Warga
      batch.update(_wargaRef.doc(id), {
        'status': 'tidak aktif',
        'alasan_keluar': alasan,
        'tanggal_keluar': Timestamp.fromDate(tanggalKeluar),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // B. Matikan Akses Login
      if (uidAkun != null && uidAkun.isNotEmpty) {
        batch.update(_usersRef.doc(uidAkun), {'status_akun': 'nonaktif'});
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Gagal melakukan mutasi keluar: $e');
    }
  }
}

