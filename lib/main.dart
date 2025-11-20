import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:io';
import 'firebase_options.dart';
import 'auth_gate.dart'; // Import satpamnya

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bypass SSL certificate verification for development
  // WARNING: Remove this in production!
  HttpOverrides.global = MyHttpOverrides();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

// Custom HttpOverrides to bypass SSL verification
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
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
