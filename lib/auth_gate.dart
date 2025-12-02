import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jawara_kel3/app/Bendahara/dashboard/dashboard.dart';
import 'package:jawara_kel3/app/admin/dashboard/dashboard.dart';
import 'package:jawara_kel3/app/rt/dashboard/dashboard.dart';
import 'package:jawara_kel3/app/rw/dashboard/dashboard.dart';
import 'package:jawara_kel3/app/sekretaris/dashboard/dashboard.dart';
import 'package:jawara_kel3/app/warga/dashboard/dashboard.dart';

import 'app/auth/login.dart';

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
                String role = userData['role'] ?? 'warga';

                // --- LOGIC PERCABANGAN ROLE ---
                switch (role) {
                  case 'admin':
                    return const AdminDashboard(); // Dashboard Admin Utama
                  case 'rt':
                    return const RtDashboard();
                  case 'rw':
                    return const RwDashboard();
                  case 'bendahara':
                    return const BendaharaDashboard();
                  case 'sekretaris':
                    return const SekretarisDashboard();
                  case 'warga':
                  default:
                    return const WargaDashboard();
                }
              }
              return const LoginPage();
            },
          );
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
