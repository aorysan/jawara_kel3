import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// 1. Kita buat Class "Firebase Palsu" (Mock)
// Ini akan menggantikan fungsi asli Firebase, jadi tidak perlu lewat Channel/Pigeon
class MockFirebasePlatform extends FirebasePlatform {
  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) {
    return FirebaseAppPlatform(
      name,
      const FirebaseOptions(
        apiKey: 'dummy_api_key',
        appId: 'dummy_app_id',
        messagingSenderId: 'dummy_sender_id',
        projectId: 'dummy_project_id',
      ),
    );
  }

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    // Saat tes minta init, kita langsung jawab "SUKSES" tanpa nanya ke native
    return FirebaseAppPlatform(
      name ?? defaultFirebaseAppName,
      options ??
          const FirebaseOptions(
            apiKey: 'dummy_api_key',
            appId: 'dummy_app_id',
            messagingSenderId: 'dummy_sender_id',
            projectId: 'dummy_project_id',
          ),
    );
  }
}

// 2. Fungsi Setup Utama
void setupFirebaseAuthMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // KUNCI PERBAIKAN:
  // Kita paksa Flutter memakai "Firebase Palsu" kita, bukan yang asli.
  // Dengan ini, error "dev.flutter.pigeon..." TIDAK AKAN MUNCUL lagi.
  FirebasePlatform.instance = MockFirebasePlatform();

  // Mocking tambahan khusus Auth (karena Auth kadang masih pakai channel lama)
  const MethodChannel channel = MethodChannel(
    'plugins.flutter.io/firebase_auth',
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return null;
      });
}

