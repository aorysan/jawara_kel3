import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../auth_gate.dart';

class RtDashboard extends StatefulWidget {
  const RtDashboard({super.key});

  @override
  State<RtDashboard> createState() => _RtDashboardState();
}

class _RtDashboardState extends State<RtDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Halaman Rt"),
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
            Text("Halo Rt!", style: TextStyle(fontSize: 24)),
            Text("Area ini khusus untuk Frontend Rt"),
          ],
        ),
      ),
    );
  }
}
