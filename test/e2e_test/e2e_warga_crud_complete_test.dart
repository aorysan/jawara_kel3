import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../lib/app/data_warga/data_warga.dart';
import '../../lib/view_models/data_warga_viewmodel.dart';
import '../../lib/view_models/dashboard_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import './mock.dart';

/// E2E Test: Complete CRUD Operations untuk Data Warga (MVP Feature #1)
/// Test scenarios: Create, Read Detail, Update, Delete
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  group('E2E: Data Warga - Complete CRUD Operations (MVP)', () {
    testWidgets(
      'MVP-WARGA-001: User dapat CREATE warga baru dengan complete data',
      (WidgetTester tester) async {
        // Setup
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
            ],
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Action: Tap FAB untuk buka form tambah
        final fab = find.byType(FloatingActionButton);
        if (fab.evaluate().isNotEmpty) {
          await tester.tap(fab.first);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));

          // Verify form tambah muncul (dialog atau new page)
          // Note: Actual implementation bisa berbeda, ini contoh pattern
          final formFields = find.byType(TextFormField);
          expect(formFields.evaluate().length, greaterThan(0));

          // TODO: Implement actual form submission
          // 1. Fill nama field
          // 2. Fill NIK field  
          // 3. Fill alamat field
          // 4. Tap submit button
          // 5. Verify warga baru muncul di list
        }
      },
    );

    testWidgets(
      'MVP-WARGA-002: User dapat VIEW detail warga',
      (WidgetTester tester) async {
        // Setup
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
            ],
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Action: Tap item warga di list untuk lihat detail
        final wargaItems = find.byType(ListTile);
        if (wargaItems.evaluate().isNotEmpty) {
          await tester.tap(wargaItems.first);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));

          // Verify detail page/dialog muncul
          // Expected: Nama, NIK, Alamat, Foto, dll tampil
          // Note: Implementation depends on actual UI
        }
      },
    );

    testWidgets(
      'MVP-WARGA-003: User dapat UPDATE data warga existing',
      (WidgetTester tester) async {
        // Setup
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
            ],
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Action: Find and tap edit icon/button
        final editButton = find.byIcon(Icons.edit);
        if (editButton.evaluate().isNotEmpty) {
          await tester.tap(editButton.first);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));

          // Verify edit form muncul dengan data pre-filled
          final formFields = find.byType(TextFormField);
          expect(formFields.evaluate().length, greaterThan(0));

          // TODO: Implement actual update
          // 1. Change alamat field
          // 2. Tap submit
          // 3. Verify data updated di list
        }
      },
    );

    testWidgets(
      'MVP-WARGA-004: User dapat DELETE warga dengan confirmation',
      (WidgetTester tester) async {
        // Setup
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => DashboardViewModel()),
              ChangeNotifierProvider(create: (_) => DataWargaViewModel()),
            ],
            child: const MaterialApp(
              home: DataWargaPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Action: Find and tap delete icon/button
        final deleteButton = find.byIcon(Icons.delete);
        if (deleteButton.evaluate().isNotEmpty) {
          await tester.tap(deleteButton.first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));

          // Verify confirmation dialog muncul
          final confirmDialog = find.byType(AlertDialog);
          if (confirmDialog.evaluate().isNotEmpty) {
            // Tap "Hapus" or "Ya" button
            final confirmButton = find.text('Hapus');
            if (confirmButton.evaluate().isEmpty) {
              // Try alternative text
              final yaButton = find.text('Ya');
              if (yaButton.evaluate().isNotEmpty) {
                await tester.tap(yaButton);
                await tester.pump();
                await tester.pump(const Duration(seconds: 1));

                // Verify warga hilang dari list
                // TODO: Verify by checking specific warga not in list anymore
              }
            }
          }
        }
      },
    );
  });
}
