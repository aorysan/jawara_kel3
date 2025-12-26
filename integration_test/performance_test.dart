// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  group('Pengujian Kinerja KampungKu (Firebase)', () {
    // === TEST 1: LOAD TESTING (Simulasi Rapat RT) ===
    testWidgets('Load Test: 50 User Input Data (Normal Load)', (
      WidgetTester tester,
    ) async {
      print('--- MULAI LOAD TEST (50 User) ---');

      int jumlahUser = 50;
      List<Future> antrian = [];
      String batchId = "LoadTest_${DateTime.now().millisecondsSinceEpoch}";
      DateTime start = DateTime.now();

      for (int i = 1; i <= jumlahUser; i++) {
        antrian.add(
          FirebaseFirestore.instance.collection('testing_logs').add({
            'user': 'Warga Load $i',
            'type': 'Load Test',
            'timestamp': FieldValue.serverTimestamp(),
            'batch': batchId,
          }),
        );
      }

      await Future.wait(antrian); // Eksekusi

      int durasi = DateTime.now().difference(start).inMilliseconds;
      print('Load Test Selesai: ${durasi}ms');

      expect(durasi, lessThan(20000));
    });

    // === TEST 2: STRESS TESTING (Simulasi Satu Kampung) ===
    testWidgets('Stress Test: 300 User Input Data (Peak Load)', (
      WidgetTester tester,
    ) async {
      print('--- MULAI STRESS TEST (300 User) ---');

      int jumlahUser = 300;
      List<Future> antrian = [];
      String batchId = "StressTest_${DateTime.now().millisecondsSinceEpoch}";
      DateTime start = DateTime.now();

      for (int i = 1; i <= jumlahUser; i++) {
        antrian.add(
          FirebaseFirestore.instance.collection('testing_logs').add({
            'user': 'Warga Stress $i',
            'type': 'Stress Test',
            'timestamp': FieldValue.serverTimestamp(),
            'batch': batchId,
          }),
        );
      }

      await Future.wait(antrian); // Eksekusi

      int durasi = DateTime.now().difference(start).inMilliseconds;
      print('Stress Test Selesai: ${durasi}ms');

      expect(durasi, lessThan(70000));
    });
  });
}
