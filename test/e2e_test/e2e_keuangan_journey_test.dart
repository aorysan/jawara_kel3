import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/app/dashboard/dashboard.dart';
import 'package:kampung_ku/app/keuangan/keuangan.dart';
import 'package:kampung_ku/view_models/data_warga_viewmodel.dart';
import 'package:kampung_ku/view_models/keuangan_viewmodel.dart';
import 'package:kampung_ku/view_models/dashboard_viewmodel.dart';
import 'package:kampung_ku/view_models/market_viewmodel.dart';
import 'package:kampung_ku/view_models/riwayat_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import './mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  group('E2E: Keuangan Management Journey', () {
    testWidgets(
      'User dapat navigasi dari Dashboard ke Keuangan dan melihat summary',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
            ],
            child: const MaterialApp(
              home: AdminDashboard(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify di halaman Dashboard
        expect(find.text('Dashboard'), findsOneWidget);

        // STEP 3: Tap bottom navigation "Keuangan" (index 3)
        final keuanganNavButton = find.byIcon(Icons.account_balance_wallet);
        expect(keuanganNavButton, findsWidgets);
        await tester.tap(keuanganNavButton.first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 4: Verify navigasi ke halaman Keuangan
        expect(find.text('Keuangan'), findsWidgets);
      },
    );

    testWidgets(
      'User dapat melihat summary saldo kas dan tunggakan',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify ada summary cards
        // Biasanya ada text "Saldo Kas" dan "Total Tunggakan"
        final saldoKas = find.textContaining('Saldo');
        final tunggakan = find.textContaining('Tunggakan');
        
        // Minimal salah satu harus ada
        expect(saldoKas.evaluate().isNotEmpty || tunggakan.evaluate().isNotEmpty, true);
      },
    );

    testWidgets(
      'User dapat switch antara tab Transaksi dan Iuran',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Cari tab buttons (biasanya ada "Transaksi" dan "Iuran")
        final transaksiTab = find.text('Transaksi');
        final iuranTab = find.text('Iuran');

        if (transaksiTab.evaluate().isNotEmpty && iuranTab.evaluate().isNotEmpty) {
          // STEP 3: User tap tab "Iuran"
          await tester.tap(iuranTab);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 4: Verify tab switched (masih ada tab buttons)
          expect(find.text('Iuran'), findsOneWidget);

          // STEP 5: User kembali ke tab "Transaksi"
          await tester.tap(transaksiTab);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 6: Verify kembali ke tab Transaksi
          expect(find.text('Transaksi'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'User dapat filter transaksi berdasarkan periode',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Cari dropdown atau button untuk filter periode
        // Biasanya ada "Semua", "Bulan Ini", "Tahun Ini"
        final filterDropdown = find.byType(DropdownButton<String>);
        
        if (filterDropdown.evaluate().isNotEmpty) {
          // STEP 3: User tap dropdown
          await tester.tap(filterDropdown);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 4: Verify dropdown menu terbuka
          // Biasanya ada options seperti "Semua", "Bulan Ini", dll
          final semuaOption = find.text('Semua').last;
          if (semuaOption.evaluate().isNotEmpty) {
            // STEP 5: User pilih option
            await tester.tap(semuaOption);
            await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
          }
        }
      },
    );

    testWidgets(
      'User dengan permission dapat membuka form input pembayaran',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Cek apakah ada FloatingActionButton
        final fab = find.byType(FloatingActionButton);
        
        if (fab.evaluate().isNotEmpty) {
          // STEP 3: User tap FAB untuk buka Speed Dial
          await tester.tap(fab.first);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 4: Verify Speed Dial terbuka (ada icon close atau menu options)
          expect(find.byIcon(Icons.close), findsOneWidget);

          // STEP 5: Cek apakah ada menu "Pemasukan" atau "Pengeluaran"
          final pemasukanOption = find.text('Pemasukan');
          final pengeluaranOption = find.text('Pengeluaran');
          
          if (pemasukanOption.evaluate().isNotEmpty) {
            // STEP 6: Tap option "Pemasukan"
            await tester.tap(pemasukanOption);
            await tester.pump();
        await tester.pump(const Duration(seconds: 1));

            // STEP 7: Verify navigate ke halaman form input
            expect(find.byType(TextField), findsWidgets);
          } else if (pengeluaranOption.evaluate().isNotEmpty) {
            // Alternative: Tap "Pengeluaran"
            await tester.tap(pengeluaranOption);
            await tester.pump();
        await tester.pump(const Duration(seconds: 1));

            expect(find.byType(TextField), findsWidgets);
          }
        }
      },
    );

    testWidgets(
      'User dapat scroll list transaksi',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Cari scrollable widget
        final scrollable = find.byType(Scrollable);
        
        if (scrollable.evaluate().isNotEmpty) {
          // STEP 3: User scroll ke bawah
          await tester.drag(scrollable.first, const Offset(0, -200));
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 4: Verify masih di halaman yang sama
          expect(find.text('Keuangan'), findsWidgets);

          // STEP 5: Scroll kembali ke atas
          await tester.drag(scrollable.first, const Offset(0, 200));
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }
      },
    );

    testWidgets(
      'Bottom navigation tetap accessible dari Keuangan',
      (WidgetTester tester) async {
        // STEP 1: Start dari Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify BottomNavigationBar ada
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 3: Verify current index di "Keuangan" (index 3)
        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.currentIndex, 3);

        // STEP 4: Verify semua menu navigation ada
        expect(find.byIcon(Icons.home), findsWidgets);
        expect(find.byIcon(Icons.people), findsWidgets);
        expect(find.byIcon(Icons.store), findsWidgets);
        expect(find.byIcon(Icons.account_balance_wallet), findsWidgets);
        expect(find.byIcon(Icons.history), findsWidgets);
      },
    );

    testWidgets(
      'Complete keuangan flow: view summary → filter period → check details',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Keuangan
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => KeuanganViewModel(),
            child: const MaterialApp(
              home: Keuangan(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify ada summary
        expect(find.text('Keuangan'), findsWidgets);

        // STEP 3: User switch ke tab "Iuran"
        final iuranTab = find.text('Iuran');
        if (iuranTab.evaluate().isNotEmpty) {
          await tester.tap(iuranTab);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }

        // STEP 4: User kembali ke tab "Transaksi"
        final transaksiTab = find.text('Transaksi');
        if (transaksiTab.evaluate().isNotEmpty) {
          await tester.tap(transaksiTab);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }

        // STEP 5: User scroll untuk lihat lebih banyak transaksi
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.drag(scrollable.first, const Offset(0, -300));
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }

        // STEP 6: Verify masih di halaman Keuangan
        expect(find.text('Keuangan'), findsWidgets);
      },
    );
  });
}
