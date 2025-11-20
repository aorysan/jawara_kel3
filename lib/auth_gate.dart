import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app/landing_page/landing_page.dart'; // Halaman buatan temanmu
import 'test_screen.dart'; // Kita pakai TestScreen sbg pengganti Login Page sementara

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Memantau status login (Live)
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Jika sedang loading status...
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Logic Utama:
        if (snapshot.hasData) {
          // A. JIKA SUDAH LOGIN -> Masuk ke Landing Page (Halaman Utama)
          return const LandingPage();
        } else {
          // B. JIKA BELUM LOGIN -> Masuk ke Halaman Login
          // (Sementara kita arahkan ke TestScreen kamu biar bisa klik tombol Register/Login)
          return const TestScreen();
        }
      },
    );
  }
}
