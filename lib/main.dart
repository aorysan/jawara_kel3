import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'firebase_options.dart';
import 'auth_gate.dart';
import 'view_models/login_viewmodel.dart';
import 'view_models/dashboard_viewmodel.dart';
import 'view_models/data_warga_viewmodel.dart';
import 'view_models/keuangan_viewmodel.dart';
import 'view_models/market_viewmodel.dart';
import 'view_models/riwayat_viewmodel.dart';
import 'services/cloudinary_service.dart';
import 'utils/cloudinary_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bypass SSL certificate verification for development
  // WARNING: Remove this in production!
  HttpOverrides.global = MyHttpOverrides();

  await initializeDateFormatting('id_ID', null);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Cloudinary
  CloudinaryService().initialize(
    cloudName: CloudinaryConfig.cloudName,
    apiKey: CloudinaryConfig.apiKey,
  );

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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => DashboardViewModel()),
        ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
        ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
        ChangeNotifierProvider(create: (_) => MarketViewModel()),
        ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
      ],
      child: MaterialApp(
        title: 'KampungKu',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 23, 63, 123),
          ),
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}
