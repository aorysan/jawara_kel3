import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  // Instance Firebase Auth & Firestore
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Cek user yang sedang login sekarang
  User? get currentUser => _auth.currentUser;

  // Stream perubahan status auth (Login/Logout)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // FUNGSI 1: Login dengan Email & Password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Proses login ke Firebase Auth (Cek Email & Pass)
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. CEK STATUS AKUN (Satpam Tambahan)
      // Kita ambil data user dari Firestore
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(result.user!.uid)
          .get();

      if (userDoc.exists) {
        Map<String, dynamic>? data = userDoc.data() as Map<String, dynamic>?;

        // Cek apakah ada flag 'status_akun' bernilai 'nonaktif'
        if (data != null && data['status_akun'] == 'nonaktif') {
          // JIKA NONAKTIF:
          await _auth.signOut(); // Tendang keluar (Logout paksa)
          throw Exception("Akun ini telah dinonaktifkan (Mutasi Keluar).");
        }
      }

      return result;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      // Tangkap error kustom kita tadi
      throw Exception(e.toString().replaceAll("Exception: ", ""));
    }
  }

  // FUNGSI 2: Register User Baru
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String nama,
    required String role, // 'admin', 'warga', 'rt'
  }) async {
    try {
      // 1. Buat Akun Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Simpan Data Tambahan ke Firestore (Database)
      // Kita simpan di collection 'users' dengan ID yang sama dengan Auth
      await _firestore.collection('users').doc(result.user!.uid).set({
        'uid': result.user!.uid,
        'email': email,
        'nama_lengkap': nama,
        'role': role,
        'created_at': FieldValue.serverTimestamp(),
      });

      return result;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message);
    }
  }

  // FUNGSI 3: Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

