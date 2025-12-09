import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jawara_kel3/app/dashboard/dashboard.dart';
import 'package:jawara_kel3/utils/auth_helper.dart';

import 'app/auth/login.dart';
import 'app/landing_page/landing_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          User? user = snapshot.data;

          return FutureBuilder<void>(
            future: _initializeUser(user!.uid),
            builder: (context, initSnapshot) {
              if (initSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // Cek apakah user ada di database
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .get(),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (userSnapshot.hasData && userSnapshot.data!.exists) {
                    // Semua role menggunakan AdminDashboard
                    // Role-based access control diterapkan di dalam dashboard
                    return const AdminDashboard();
                  }
                  return const LoginPage();
                },
              );
            },
          );
        } else {
          // Clear cache saat logout
          AuthHelper.clearCache();
          return const LandingPage();
        }
      },
    );
  }

  Future<void> _initializeUser(String uid) async {
    // Initialize permissions cache saat user login
    await AuthHelper.initializeUserPermissions();
  }
}
