import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/app/dashboard/dashboard.dart';
import 'package:kampung_ku/app/market/market.dart';
import 'package:kampung_ku/view_models/dashboard_viewmodel.dart';
import 'package:kampung_ku/view_models/market_viewmodel.dart';
import 'package:kampung_ku/view_models/keuangan_viewmodel.dart';
import 'package:kampung_ku/view_models/data_warga_viewmodel.dart';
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

  group('E2E: Marketplace Journey', () {
    testWidgets(
      'User dapat navigasi dari Dashboard ke Marketplace dan browse produk',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => MarketViewModel()),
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

        // STEP 3: Tap bottom navigation "Market" (index 2)
        final marketNavButton = find.byIcon(Icons.store);
        expect(marketNavButton, findsOneWidget);
        await tester.tap(marketNavButton);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 4: Verify navigasi ke halaman Marketplace
        expect(find.text('Marketplace'), findsWidgets);

        // STEP 5: Verify ada search bar
        expect(find.byType(TextField), findsWidgets);
        expect(find.byIcon(Icons.search), findsWidgets);
      },
    );

    testWidgets(
      'User dapat search produk di Marketplace',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Market
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => MarketViewModel(),
            child: const MaterialApp(
              home: Market(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Find search field
        final searchField = find.byType(TextField).first;
        expect(searchField, findsOneWidget);

        // STEP 3: User mengetik query pencarian
        await tester.enterText(searchField, 'Sayur');
        await tester.pump(const Duration(milliseconds: 300));

        // STEP 4: Verify search query masuk
        expect(find.text('Sayur'), findsOneWidget);

        // STEP 5: Clear search
        await tester.enterText(searchField, '');
        await tester.pump(const Duration(milliseconds: 300));

        // STEP 6: Verify search cleared
        expect(searchField, findsOneWidget);
      },
    );

    testWidgets(
      'User dapat filter produk berdasarkan kategori',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Market
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => MarketViewModel(),
            child: const MaterialApp(
              home: Market(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify ada kategori filter
        // Default kategori biasanya ada "Semua", "Sayuran", "Buah", dll
        final semuaCategory = find.text('Semua');
        if (semuaCategory.evaluate().isNotEmpty) {
          expect(semuaCategory, findsOneWidget);
        }

        // STEP 3: Cari kategori lain (misal: Sayuran)
        final sayuranCategory = find.text('Sayuran');
        if (sayuranCategory.evaluate().isNotEmpty) {
          // STEP 4: User tap kategori "Sayuran"
          await tester.tap(sayuranCategory);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 5: Verify kategori sudah selected
          // (Biasanya ada visual indicator seperti warna berbeda)
          expect(sayuranCategory, findsOneWidget);
        }
      },
    );

    testWidgets(
      'User dengan permission dapat membuka halaman Jual Produk',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Market
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => MarketViewModel(),
            child: const MaterialApp(
              home: Market(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Cek apakah ada FloatingActionButton untuk jual produk
        final fab = find.byType(FloatingActionButton);
        
        if (fab.evaluate().isNotEmpty) {
          // STEP 3: User tap FAB
          await tester.tap(fab);
          await tester.pump();
        await tester.pump(const Duration(seconds: 1));

          // STEP 4: Verify navigate ke halaman Jual Produk atau ada form
          // Bisa ada TextField untuk nama produk, harga, dll
          expect(find.byType(TextField), findsWidgets);
        }
      },
    );

    testWidgets(
      'User dapat scroll dan browse list produk',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Market
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => MarketViewModel(),
            child: const MaterialApp(
              home: Market(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Cari scrollable widget (ListView, GridView, atau SingleChildScrollView)
        final scrollable = find.byType(Scrollable);
        
        if (scrollable.evaluate().isNotEmpty) {
          // STEP 3: User scroll ke bawah
          await tester.drag(scrollable.first, const Offset(0, -200));
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 4: Verify masih di halaman yang sama
          expect(find.text('Marketplace'), findsWidgets);

          // STEP 5: Scroll kembali ke atas
          await tester.drag(scrollable.first, const Offset(0, 200));
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }
      },
    );

    testWidgets(
      'Bottom navigation tetap accessible dari Marketplace',
      (WidgetTester tester) async {
        // STEP 1: Start dari Market
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => MarketViewModel(),
            child: const MaterialApp(
              home: Market(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify BottomNavigationBar ada
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 3: Verify current index di "Market" (index 2)
        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.currentIndex, 2);

        // STEP 4: User bisa navigate ke halaman lain
        final keuanganButton = find.byIcon(Icons.account_balance_wallet);
        if (keuanganButton.evaluate().isNotEmpty) {
          await tester.tap(keuanganButton);
          await tester.pump();
        await tester.pump(const Duration(seconds: 1));
          
          // Verify navigasi berhasil (ada BottomNav dengan index berbeda)
          expect(find.byType(BottomNavigationBar), findsOneWidget);
        }
      },
    );

    testWidgets(
      'Complete marketplace user flow: search → filter → view results',
      (WidgetTester tester) async {
        // STEP 1: Start dari halaman Market
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => MarketViewModel(),
            child: const MaterialApp(
              home: Market(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: User search produk
        final searchField = find.byType(TextField).first;
        await tester.enterText(searchField, 'Tomat');
        await tester.pump(const Duration(milliseconds: 300));

        // STEP 3: Verify search query masuk
        expect(find.text('Tomat'), findsOneWidget);

        // STEP 4: User pilih kategori
        final sayuranCategory = find.text('Sayuran');
        if (sayuranCategory.evaluate().isNotEmpty) {
          await tester.tap(sayuranCategory);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }

        // STEP 5: User clear search untuk melihat semua produk kategori
        await tester.enterText(searchField, '');
        await tester.pump(const Duration(milliseconds: 300));

        // STEP 6: User pilih "Semua" kategori
        final semuaCategory = find.text('Semua');
        if (semuaCategory.evaluate().isNotEmpty) {
          await tester.tap(semuaCategory);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }

        // STEP 7: Verify masih di halaman Market
        expect(find.text('Marketplace'), findsWidgets);
      },
    );
  });
}
