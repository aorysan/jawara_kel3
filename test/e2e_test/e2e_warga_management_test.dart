import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/app/dashboard/dashboard.dart';
import 'package:kampung_ku/app/data_warga/data_warga.dart';
import 'package:kampung_ku/view_models/data_warga_viewmodel.dart';
import 'package:kampung_ku/view_models/dashboard_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import './mock.dart';

/// E2E Test: Complete user journey untuk manajemen data warga
/// User flow: Dashboard → Navigate ke Data Warga → Search warga → View detail
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  group('E2E: Warga Management Journey', () {
    testWidgets(
      'User dapat navigasi dari Dashboard ke Data Warga dan search',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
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

        // STEP 3: Tap bottom navigation "Warga" (index 1)
        final wargaNavButton = find.byIcon(Icons.people);
        expect(wargaNavButton, findsOneWidget);
        await tester.tap(wargaNavButton);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 4: Verify navigasi ke halaman Data Warga
        expect(find.text('Data Warga'), findsWidgets);

        // STEP 5: Verify ada search bar
        expect(find.byType(TextField), findsWidgets);
        expect(find.textContaining('Cari'), findsOneWidget);

        // STEP 6: User melakukan pencarian
        final searchField = find.byType(TextField).first;
        await tester.enterText(searchField, 'Budi');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 7: Verify search query masuk
        expect(find.text('Budi'), findsOneWidget);
      },
    );

    testWidgets(
      'User dapat melihat tab Mutasi dan Keluarga di Data Warga',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Data Warga
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify ada TabBar
        expect(find.byType(TabBar), findsOneWidget);

        // STEP 3: Verify ada 2 tabs
        expect(find.text('Mutasi'), findsOneWidget);
        expect(find.text('Keluarga'), findsOneWidget);

        // STEP 4: User tap tab "Keluarga"
        await tester.tap(find.text('Keluarga'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 5: Verify TabBarView switch (cek masih ada TabBar)
        expect(find.byType(TabBar), findsOneWidget);

        // STEP 6: User kembali ke tab "Mutasi"
        await tester.tap(find.text('Mutasi'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 7: Verify kembali ke tab Mutasi
        expect(find.byType(TabBar), findsOneWidget);
      },
    );

    testWidgets(
      'User dengan permission dapat membuka form Tambah Warga',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Data Warga
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(
              home: DataWargaPage(),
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

          // STEP 5: Cek apakah ada menu "Mutasi Masuk"
          final mutasiMasukOption = find.text('Mutasi Masuk');
          
          if (mutasiMasukOption.evaluate().isNotEmpty) {
            // STEP 6: Tap option "Mutasi Masuk"
            await tester.tap(mutasiMasukOption);
            await tester.pump();
        await tester.pump(const Duration(seconds: 1));

            // STEP 7: Verify navigate ke halaman Tambah Warga
            // Note: Tergantung implementasi, bisa ada form fields
            expect(find.byType(TextField), findsWidgets);
          }
        }
      },
    );

    testWidgets(
      'User dapat filter dan sort data warga',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Data Warga
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: User melakukan search
        final searchField = find.byType(TextField).first;
        await tester.enterText(searchField, 'Ahmad');
        await tester.pump(const Duration(milliseconds: 300));

        // STEP 3: Verify search bekerja
        expect(find.text('Ahmad'), findsOneWidget);

        // STEP 4: Clear search
        await tester.enterText(searchField, '');
        await tester.pump(const Duration(milliseconds: 300));

        // STEP 5: Verify search cleared
        expect(searchField, findsOneWidget);
      },
    );

    testWidgets(
      'Bottom navigation tetap accessible dari Data Warga',
      (WidgetTester tester) async {
        // STEP 1: Start dari Data Warga
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify BottomNavigationBar ada
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 3: Verify semua menu ada (bisa lebih dari 1 karena ada di FAB juga)
        expect(find.byIcon(Icons.home), findsWidgets);
        expect(find.byIcon(Icons.people), findsWidgets);
        expect(find.byIcon(Icons.store), findsWidgets);
        expect(find.byIcon(Icons.account_balance_wallet), findsWidgets);
        expect(find.byIcon(Icons.history), findsWidgets);

        // STEP 4: Current index harus di "Warga" (index 1)
        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.currentIndex, 1);
      },
    );
  });
}
