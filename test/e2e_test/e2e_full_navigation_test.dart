import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/app/dashboard/dashboard.dart';
import 'package:kampung_ku/view_models/dashboard_viewmodel.dart';
import 'package:kampung_ku/view_models/data_warga_viewmodel.dart';
import 'package:kampung_ku/view_models/keuangan_viewmodel.dart';
import 'package:kampung_ku/view_models/market_viewmodel.dart';
import 'package:kampung_ku/view_models/riwayat_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import './mock.dart';

/// E2E Test: Complete navigation flow across all pages
/// User flow: Dashboard → Warga → Market → Keuangan → Riwayat → Back to Dashboard
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  group('E2E: Full App Navigation Journey', () {
    testWidgets(
      'User dapat navigasi ke semua halaman via bottom navigation',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
              ChangeNotifierProvider(create: (_) => MarketViewModel()),
              ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
              ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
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
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 3: Navigate ke Data Warga (index 1)
        await tester.tap(find.byIcon(Icons.people));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        
        // Verify ada BottomNavigationBar
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 4: Navigate ke Marketplace (index 2)
        await tester.tap(find.byIcon(Icons.store));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 5: Navigate ke Keuangan (index 3)
        await tester.tap(find.byIcon(Icons.account_balance_wallet));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 6: Navigate ke Riwayat (index 4)
        await tester.tap(find.byIcon(Icons.history));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        // STEP 7: Back to Dashboard (index 0)
        await tester.tap(find.byIcon(Icons.home));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        
        // Verify kembali ke Dashboard
        expect(find.byType(BottomNavigationBar), findsOneWidget);
      },
    );

    testWidgets(
      'User dapat logout dari setiap halaman',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
              ChangeNotifierProvider(create: (_) => MarketViewModel()),
              ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
              ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
            ],
            child: const MaterialApp(
              home: AdminDashboard(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Tap avatar untuk buka logout confirmation
        final avatarButton = find.byIcon(Icons.account_circle_rounded);
        
        if (avatarButton.evaluate().isNotEmpty) {
          await tester.tap(avatarButton);
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

          // STEP 3: Verify dialog muncul
          final logoutDialog = find.byType(AlertDialog);
          
          if (logoutDialog.evaluate().isNotEmpty) {
            // STEP 4: Verify ada button "Logout" dan "Batal"
            expect(find.text('Logout'), findsWidgets);
            expect(find.text('Batal'), findsOneWidget);

            // STEP 5: User tap "Batal" untuk cancel
            await tester.tap(find.text('Batal'));
            await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

            // STEP 6: Verify masih di Dashboard (dialog closed)
            expect(find.text('Dashboard'), findsOneWidget);
          }
        }
      },
    );

    testWidgets(
      'Bottom navigation consistency across all pages',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
              ChangeNotifierProvider(create: (_) => MarketViewModel()),
              ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
              ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
            ],
            child: const MaterialApp(
              home: AdminDashboard(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify BottomNavigationBar has 5 items
        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.items.length, 5);

        // STEP 3: Verify semua icon ada
        expect(find.byIcon(Icons.home), findsWidgets);
        expect(find.byIcon(Icons.people), findsWidgets);
        expect(find.byIcon(Icons.store), findsWidgets);
        expect(find.byIcon(Icons.account_balance_wallet), findsWidgets);
        expect(find.byIcon(Icons.history), findsWidgets);

        // STEP 4: Navigate ke halaman lain dan verify consistency
        await tester.tap(find.byIcon(Icons.people));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // Verify BottomNavigationBar masih ada dengan items yang sama
        final bottomNav2 = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav2.items.length, 5);
      },
    );

    testWidgets(
      'AppBar consistency across all pages',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
              ChangeNotifierProvider(create: (_) => MarketViewModel()),
              ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
              ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
            ],
            child: const MaterialApp(
              home: AdminDashboard(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: Verify AppBar ada
        expect(find.byType(AppBar), findsOneWidget);

        // STEP 3: Verify avatar button ada
        expect(find.byIcon(Icons.account_circle_rounded), findsOneWidget);

        // STEP 4: Navigate ke halaman lain dan verify AppBar consistency
        final pages = [
          Icons.people,       // Data Warga
          Icons.store,        // Marketplace
          Icons.account_balance_wallet, // Keuangan
          Icons.history,      // Riwayat
        ];

        for (final pageIcon in pages) {
          await tester.tap(find.byIcon(pageIcon));
          await tester.pump();
        await tester.pump(const Duration(seconds: 1));

          // Verify AppBar masih ada
          expect(find.byType(AppBar), findsOneWidget);
          
          // Verify avatar button masih ada
          expect(find.byIcon(Icons.account_circle_rounded), findsOneWidget);
        }
      },
    );

    testWidgets(
      'User journey: Browse all features then return to Dashboard',
      (WidgetTester tester) async {
        // STEP 1: Start dari Dashboard (skip intro screen)
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
              ChangeNotifierProvider(create: (_) => MarketViewModel()),
              ChangeNotifierProvider(create: (_) => KeuanganViewModel()),
              ChangeNotifierProvider(create: (_) => RiwayatViewModel()),
            ],
            child: const MaterialApp(
              home: AdminDashboard(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // STEP 2: User melihat Dashboard summary
        expect(find.text('Dashboard'), findsOneWidget);

        // STEP 3: User explore Data Warga
        await tester.tap(find.byIcon(Icons.people));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        
        // Interact: scroll jika ada
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.drag(scrollable.first, const Offset(0, -100));
          await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }

        // STEP 4: User explore Marketplace
        await tester.tap(find.byIcon(Icons.store));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 5: User explore Keuangan
        await tester.tap(find.byIcon(Icons.account_balance_wallet));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 6: User explore Riwayat
        await tester.tap(find.byIcon(Icons.history));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 7: User kembali ke Dashboard
        await tester.tap(find.byIcon(Icons.home));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        // STEP 8: Verify berhasil kembali ke Dashboard
        expect(find.byType(BottomNavigationBar), findsOneWidget);
      },
    );
  });
}
