import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../auth_gate.dart';

class SekretarisDashboard extends StatefulWidget {
  const SekretarisDashboard({super.key});

  @override
  State<SekretarisDashboard> createState() => _SekretarisDashboardState();
}

class _SekretarisDashboardState extends State<SekretarisDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Halaman Sekretaris"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final navigator = Navigator.of(context);

              await FirebaseAuth.instance.signOut();

              navigator.pushReplacement(
                MaterialPageRoute(builder: (context) => const AuthGate()),
              );
            },
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person, size: 64, color: Colors.green),
            SizedBox(height: 20),
            Text("Halo Sekretaris!", style: TextStyle(fontSize: 24)),
            Text("Area ini khusus untuk Frontend Sekretaris"),
          ],
        ),
      ),
    );
  }
}
