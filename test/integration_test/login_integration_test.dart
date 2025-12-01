import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/app/auth/login.dart'; // Sesuaikan path
import 'package:jawara_kel3/view_models/login_viewmodel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import './mock.dart'; // Kita butuh file mock agar Firebase tidak error saat tes UI

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Setup Mock Firebase (Pura-pura ada Firebase)
  setupFirebaseAuthMocks();
  setUpAll(() async {
    await Firebase.initializeApp();
  });

  testWidgets(
    'Integration Test: Halaman Login harus punya input Email & Password',
    (WidgetTester tester) async {
      // 1. Load Halaman Login ke dalam Tester
      // Kita bungkus dengan MaterialApp karena LoginPage butuh Scaffold/Theme
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(),
          child: const MaterialApp(home: LoginPage()),
        ),
      );

      // 2. Cek apakah teks "Masuk ke Akun Anda" ada?
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);

      // 3. Cek apakah ada 2 TextField (Email & Password)?
      expect(find.byType(TextField), findsNWidgets(2));

      // 4. Cek apakah ada Tombol dengan tulisan "Masuk"?
      expect(find.text('Masuk'), findsOneWidget);

      // 5. Simulasi: User mengetik email
      await tester.enterText(find.byType(TextField).first, 'admin@jawara.com');

      // Cek apakah teks yang diketik masuk?
      expect(find.text('admin@jawara.com'), findsOneWidget);
    },
  );
}
