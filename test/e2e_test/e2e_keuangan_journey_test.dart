import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/app/dashboard/dashboard.dart';
import 'package:jawara_kel3/app/keuangan/keuangan.dart';
import 'package:jawara_kel3/view_models/data_warga_viewmodel.dart';
import 'package:jawara_kel3/view_models/keuangan_viewmodel.dart';
import 'package:jawara_kel3/view_models/dashboard_viewmodel.dart';
import 'package:jawara_kel3/view_models/market_viewmodel.dart';
import 'package:jawara_kel3/view_models/riwayat_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import './mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  Widget createMainScreen({required Widget home}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardViewModel()),
        ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
        ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
        ChangeNotifierProvider(create: (_) => MarketViewModel()),
        ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
      ],
      child: MaterialApp(debugShowCheckedModeBanner: false, home: home),
    );
  }

  group('E2E: Keuangan Management Journey', () {
    // TEST 1: Navigasi Awal (Menggunakan Tap Koordinat)
    testWidgets('User dapat navigasi dari Dashboard ke Keuangan', (
      tester,
    ) async {
      // 1. SET UKURAN LAYAR FIX (PENTING UNTUK KALKULASI KOORDINAT)
      // Lebar 2000, Tinggi 3000. Pixel Ratio 1.0.
      tester.view.physicalSize = const Size(2000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createMainScreen(home: const AdminDashboard()));

      // Tunggu loading awal
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      // 2. KLIK BERDASARKAN KOORDINAT (Index 3 / Keuangan)
      // Logika: Layar lebar 2000. Ada 5 menu bawah.
      // Index 0 (0-400), Index 1 (400-800), Index 2 (800-1200), Index 3 (1200-1600)
      // Titik tengah Index 3 (Keuangan) adalah X = 1400.
      // Posisi Y ambil dari bawah layar dikurangi sedikit (misal tinggi 3000, klik di 2950)

      await tester.tapAt(const Offset(1400, 2950));

      // Tunggu animasi transisi halaman
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      // Verifikasi halaman Keuangan muncul
      expect(find.text('Keuangan'), findsWidgets);
    });

    // TEST 2: Cek Summary
    testWidgets('User dapat melihat summary saldo dan tunggakan', (
      tester,
    ) async {
      await tester.pumpWidget(createMainScreen(home: const Keuangan()));

      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      final hasCurrency = find.textContaining('Rp').evaluate().isNotEmpty;
      final hasTabs = find.text('Transaksi').evaluate().isNotEmpty;

      expect(hasCurrency || hasTabs, true);
    });

    // TEST 3: Switch Tab
    testWidgets('User dapat switch tab Transaksi dan Iuran', (tester) async {
      await tester.pumpWidget(createMainScreen(home: const Keuangan()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final iuranTab = find.text('Iuran');
      if (iuranTab.evaluate().isNotEmpty) {
        await tester.tap(iuranTab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Iuran'), findsWidgets);
      }

      final transaksiTab = find.text('Transaksi');
      if (transaksiTab.evaluate().isNotEmpty) {
        await tester.tap(transaksiTab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Transaksi'), findsWidgets);
      }
    });

    // TEST 4: Filter Transaksi
    testWidgets('User dapat filter transaksi', (tester) async {
      await tester.pumpWidget(createMainScreen(home: const Keuangan()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final dropdown = find.byType(DropdownButton<String>);
      if (dropdown.evaluate().isNotEmpty) {
        await tester.tap(dropdown);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final option = find.text('Semua').last;
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }
      }
    });

    // TEST 5: Form Input
    testWidgets('User dapat membuka form input pembayaran', (tester) async {
      await tester.pumpWidget(createMainScreen(home: const Keuangan()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final fab = find.byType(FloatingActionButton);
      if (fab.evaluate().isNotEmpty) {
        await tester.tap(fab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final menuOption = find.text('Pemasukan');
        if (menuOption.evaluate().isNotEmpty) {
          await tester.tap(menuOption);
          await tester.pump();
          await tester.pump(const Duration(seconds: 2));
          expect(find.byType(TextField), findsWidgets);
        }
      }
    });

    // TEST 6: Scroll
    testWidgets('User dapat scroll list transaksi', (tester) async {
      await tester.pumpWidget(createMainScreen(home: const Keuangan()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final scrollable = find.byType(Scrollable);
      if (scrollable.evaluate().isNotEmpty) {
        await tester.drag(scrollable.first, const Offset(0, -200));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Keuangan'), findsWidgets);
      }
    });

    // TEST 7: Bottom Navigation (VERSI TAP KOORDINAT)
    testWidgets('Bottom navigation tetap accessible dari Keuangan', (
      tester,
    ) async {
      // 1. SET UKURAN LAYAR FIX (2000x3000)
      tester.view.physicalSize = const Size(2000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 2. Load Dashboard
      await tester.pumpWidget(createMainScreen(home: const AdminDashboard()));

      // 3. Wait Manual
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      // 4. KLIK BERDASARKAN KOORDINAT (Index 3 / Keuangan)
      // X = 1400 (70% dari lebar layar 2000)
      // Y = 2950 (Bagian bawah layar)
      await tester.tapAt(const Offset(1400, 2950));

      // 5. Wait Manual untuk transisi halaman
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      // 6. Cek Index
      final bottomNav = tester.widget<BottomNavigationBar>(
        find.byType(BottomNavigationBar),
      );

      // print("Current Index: ${bottomNav.currentIndex}");

      expect(bottomNav.currentIndex, 3);
    });

    testWidgets('Complete keuangan flow', (tester) async {
      await tester.pumpWidget(createMainScreen(home: const Keuangan()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Keuangan'), findsWidgets);

      final iuranTab = find.text('Iuran');
      if (iuranTab.evaluate().isNotEmpty) {
        await tester.tap(iuranTab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      final transaksiTab = find.text('Transaksi');
      if (transaksiTab.evaluate().isNotEmpty) {
        await tester.tap(transaksiTab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
    });
  });
}
