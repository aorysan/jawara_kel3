import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../auth_gate.dart'; // Import satpamnya

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jawara Mobile',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // PENTING: Home-nya adalah AuthGate, bukan LandingPage langsung
      home: const AuthGate(),
    );
  }
}
