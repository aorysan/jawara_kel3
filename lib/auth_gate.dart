import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Pastikan import path ini benar sesuai struktur folder barumu
import 'app/auth/login.dart';
import 'package:jawara_kel3/app/admin/dashboard/dashboard.dart'; // import Dashboard admin
import 'package:jawara_kel3/app/warga/dashboard/dashboard.dart'; // import Dashboard warga

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Loading Cek Login
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Jika User Login
        if (snapshot.hasData) {
          User? user = snapshot.data;

          // --- LOGIC CEK ROLE (RBAC) ---
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(user!.uid)
                .get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                var userData =
                    userSnapshot.data!.data() as Map<String, dynamic>;
                String role =
                    userData['role'] ?? 'warga'; // Default ke warga jika null

                if (role == 'admin') {
                  return const AdminDashboard();
                } else if (role == 'warga') {
                  return const WargaDashboard();
                } else {
                  // Jika role aneh (bukan admin/warga), default kemana?
                  return const WargaDashboard();
                }
              }
              return const LoginPage();
            },
          );
        }
        // 3. Jika Belum Login
        else {
          return const LoginPage();
        }
      },
    );
  }
}
