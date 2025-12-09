import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jawara_kel3/app/data_warga/data_warga.dart';
import 'package:jawara_kel3/view_models/data_warga_viewmodel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import './mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseAuthMocks();
  
  setUpAll(() async {
    await Firebase.initializeApp();
  });

  group('Integration Test: Role-Based Access Control -', () {
    testWidgets(
      'Halaman Data Warga harus menampilkan role di AppBar untuk debugging',
      (WidgetTester tester) async {
        // Arrange: Load halaman Data Warga
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(home: DataWargaPage()),
          ),
        );

        // Act: Tunggu halaman selesai render
        await tester.pumpAndSettle();

        // Assert: Cek apakah ada AppBar dengan title Data Warga
        expect(find.text('Data Warga'), findsWidgets);
        
        // Debug info harus ada di AppBar
        expect(find.textContaining('Role:'), findsOneWidget);
        expect(find.textContaining('Edit:'), findsOneWidget);
      },
    );

    testWidgets(
      'Tab Mutasi dan Keluarga harus ada di Data Warga',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(home: DataWargaPage()),
          ),
        );

        // Act
        await tester.pumpAndSettle();

        // Assert: Cek ada 2 tab
        expect(find.text('Mutasi'), findsOneWidget);
        expect(find.text('Keluarga'), findsOneWidget);
      },
    );

    testWidgets(
      'Card statistik warga harus muncul di halaman Data Warga',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(home: DataWargaPage()),
          ),
        );

        // Act
        await tester.pumpAndSettle();

        // Assert: Cek ada card statistik
        expect(find.text('Total Warga'), findsOneWidget);
        expect(find.textContaining('Jumlah:'), findsWidgets);
      },
    );

    testWidgets(
      'Search bar harus ada untuk mencari data warga',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(home: DataWargaPage()),
          ),
        );

        // Act
        await tester.pumpAndSettle();

        // Assert: Cek ada TextField search
        expect(find.byType(TextField), findsWidgets);
        expect(find.textContaining('Cari'), findsOneWidget);
      },
    );

    testWidgets(
      'Bottom navigation harus ada untuk navigasi antar menu',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => DataWargaViewModel(),
            child: const MaterialApp(home: DataWargaPage()),
          ),
        );

        // Act
        await tester.pumpAndSettle();

        // Assert: Cek ada BottomNavigationBar
        expect(find.byType(BottomNavigationBar), findsOneWidget);
        
        // Menu items harus ada
        expect(find.text('Warga'), findsWidgets);
        expect(find.text('Keuangan'), findsWidgets);
        expect(find.text('Market'), findsWidgets);
        expect(find.text('Riwayat'), findsWidgets);
      },
    );
  });
}
