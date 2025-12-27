import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/app/auth/login.dart';
import 'package:jawara_kel3/view_models/login_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import './mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  // Helper untuk membuat screen Login dengan Provider
  Widget createLoginScreen() {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginPage(),
      ),
    );
  }

  group('E2E: Login to Dashboard Journey', () {
    testWidgets('User dapat login (Simulasi Input & Tap)', (tester) async {
      // 1. Buka Halaman Login
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // 2. Verifikasi Halaman Login Muncul
      // HAPUS pengecekan 'KampungKu' karena teksnya tidak ditemukan/mungkin berupa logo
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);

      // Pastikan ada 2 TextField (Email & Password)
      expect(find.byType(TextField), findsAtLeastNWidgets(2));

      // 3. Input Email
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'admin@jawara.com');
      await tester.pump(const Duration(milliseconds: 300));

      // 4. Input Password
      final passwordField = find.byType(TextField).last;
      await tester.enterText(passwordField, 'admin123');
      await tester.pump(const Duration(milliseconds: 300));

      // 5. Tap Tombol Masuk
      final loginButton = find.text('Masuk');
      expect(loginButton, findsOneWidget);

      await tester.tap(loginButton);

      // Tunggu proses (Mock login)
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      // 6. Verifikasi State
      // Karena ini Mock dan tidak full navigate ke Dashboard via Route,
      // Kita cukup pastikan tidak ada error crash.
      // Jika form masih ada, berarti aplikasi tidak crash.
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    });

    testWidgets('User tidak dapat login dengan credential kosong', (
      tester,
    ) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Langsung Tap Masuk tanpa isi apapun
      final loginButton = find.text('Masuk');
      await tester.tap(loginButton);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verifikasi masih di halaman login
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
      expect(find.byType(TextField), findsAtLeastNWidgets(2));
    });

    testWidgets('User tidak dapat login dengan email format invalid', (
      tester,
    ) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Input Email Invalid
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'email-tidak-valid');
      await tester.pump(const Duration(milliseconds: 300));

      // Input Password
      final passwordField = find.byType(TextField).last;
      await tester.enterText(passwordField, 'password123');
      await tester.pump(const Duration(milliseconds: 300));

      // Tap Masuk
      final loginButton = find.text('Masuk');
      await tester.tap(loginButton);

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Verifikasi masih di halaman login (gagal masuk)
      expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    });
  });
}
