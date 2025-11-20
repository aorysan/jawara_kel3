import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// IMPORT FILE FRONTEND & DASHBOARD KAMU
// Pastikan path-nya sesuai dengan struktur folder kamu ya
import 'app/landing_page/landing_page.dart'; // Halaman Login (Frontend Temanmu)
import 'app/dashboard/dashboard.dart'; // Halaman Dashboard (Backend Gabungan)

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Memantau status login (Live dari Firebase)
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Jika sedang loading (menunggu respon Firebase)...
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Logic Utama:
        if (snapshot.hasData) {
          // A. JIKA SUDAH LOGIN -> Masuk ke Dashboard Utama
          return const Dashboard();
        } else {
          // B. JIKA BELUM LOGIN -> Masuk ke Halaman Login UI Asli
          return const LandingPage();
        }
      },
    );
  }
}
