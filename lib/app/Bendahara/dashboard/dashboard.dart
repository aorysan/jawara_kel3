import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../auth_gate.dart';

class BendaharaDashboard extends StatefulWidget {
  const BendaharaDashboard({super.key});

  @override
  State<BendaharaDashboard> createState() => _BendaharaDashboardState();
}

class _BendaharaDashboardState extends State<BendaharaDashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Halaman Bendahara"),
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
            Text("Halo Bendahara!", style: TextStyle(fontSize: 24)),
            Text("Area ini khusus untuk Frontend Bendahara"),
          ],
        ),
      ),
    );
  }
}
