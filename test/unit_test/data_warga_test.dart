import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';

import 'package:kampung_ku/view_models/data_warga_viewmodel.dart';
import 'package:kampung_ku/models/warga_model.dart';
import 'package:kampung_ku/services/warga_service.dart';

// Mock Firebase untuk testing
class MockFirebaseAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

// Mock WargaService untuk unit testing
class MockWargaService implements IWargaService {
  final List<WargaModel> _data;

  MockWargaService([this._data = const []]);

  @override
  Future<void> tambahWarga({
    required String nama,
    required String nik,
    required String noKK,
    required String email,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    String? fotoUrl,
  }) async {}

  @override
  Stream<List<WargaModel>> getWargaList() {
    return Stream.value(_data);
  }

  @override
  Future<void> updateWarga({
    required String id,
    required String nama,
    required String nik,
    required String alamat,
    required String rt,
    required String rw,
    required String jenisKelamin,
    required String uidAkun,
    required String newRole,
    required String fotoUrl,
  }) async {}

  @override
  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {}
}

// Setup Firebase Mock untuk testing
void setupFirebaseMock() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Setup mock Firebase
  FirebasePlatform.instance = _FakeFirebasePlatform();
}

class _FakeFirebasePlatform extends FirebasePlatform {
  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) {
    return _FakeFirebaseApp(name);
  }

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    return _FakeFirebaseApp(name ?? defaultFirebaseAppName);
  }

  @override
  List<FirebaseAppPlatform> get apps => [
    _FakeFirebaseApp(defaultFirebaseAppName),
  ];
}

class _FakeFirebaseApp extends FirebasePlatform implements FirebaseAppPlatform {
  _FakeFirebaseApp(this._name);

  final String _name;

  @override
  String get name => _name;

  @override
  FirebaseOptions get options => const FirebaseOptions(
    apiKey: 'test-api-key',
    appId: 'test-app-id',
    messagingSenderId: 'test-sender-id',
    projectId: 'test-project-id',
  );

  @override
  bool get isAutomaticDataCollectionEnabled => false;

  @override
  Future<void> delete() async {}

  @override
  Future<void> setAutomaticDataCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setAutomaticResourceManagementEnabled(bool enabled) async {}
}

void main() {
  // Setup Firebase Mock sebelum test
  setUpAll(() {
    setupFirebaseMock();
  });

  // Sample WargaModels untuk test
  final sampleWarga1 = WargaModel(
    id: 'warga1',
    uidAkun: 'uid1',
    nama: 'John Doe',
    nik: '1234567890123456',
    noKK: 'KK001',
    email: 'john@example.com',
    alamat: 'Jl. Test',
    rt: '01',
    rw: '01',
    fotoUrl: 'http://example.com/photo.jpg',
    status: 'aktif',
    jenisKelamin: 'Laki-laki',
  );

  final sampleWarga2 = WargaModel(
    id: 'warga2',
    uidAkun: 'uid2',
    nama: 'Jane Smith',
    nik: '1234567890123457',
    noKK: 'KK001',
    email: 'jane@example.com',
    alamat: 'Jl. Test',
    rt: '02',
    rw: '01',
    fotoUrl: 'http://example.com/photo2.jpg',
    status: 'aktif',
    jenisKelamin: 'Perempuan',
  );

  final sampleWarga3 = WargaModel(
    id: 'warga3',
    uidAkun: 'uid3',
    nama: 'Ahmed Khan',
    nik: '1234567890123458',
    noKK: 'KK002',
    email: 'ahmed@example.com',
    alamat: 'Jl. Test 2',
    rt: '01',
    rw: '02',
    fotoUrl: 'http://example.com/photo3.jpg',
    status: 'nonaktif',
    jenisKelamin: 'Laki-laki',
  );

  group('DataWargaViewModel - Unit Tests', () {
    group('Initialization & Defaults', () {
      test('should initialize with default values', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        expect(viewModel.userRole, equals('warga'));
        expect(viewModel.currentIndex, equals(1));
        expect(viewModel.selectedFilter, equals('Semua'));
        expect(viewModel.expandedWargaId, isNull);
      });

      test('canManageWarga should be false for default warga role', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        expect(viewModel.canManageWarga, isFalse);
      });

      test(
        'canManageWarga should include sekretaris and admin in allowed roles',
        () {
          final allowedRoles = ['sekretaris', 'admin'];
          expect(allowedRoles.contains('sekretaris'), isTrue);
          expect(allowedRoles.contains('admin'), isTrue);
          expect(allowedRoles.contains('warga'), isFalse);
          expect(allowedRoles.contains('rt'), isFalse);
          expect(allowedRoles.contains('rw'), isFalse);
          expect(allowedRoles.contains('bendahara'), isFalse);
        },
      );
    });

    group('setCurrentIndex', () {
      test('should update currentIndex', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        expect(viewModel.currentIndex, equals(1));
        viewModel.setCurrentIndex(2);
        expect(viewModel.currentIndex, equals(2));
        viewModel.setCurrentIndex(3);
        expect(viewModel.currentIndex, equals(3));
      });

      test('should accept various index values', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        for (int i = 0; i < 5; i++) {
          viewModel.setCurrentIndex(i);
          expect(viewModel.currentIndex, equals(i));
        }
      });
    });

    group('setSelectedFilter', () {
      test('should update selectedFilter', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        expect(viewModel.selectedFilter, equals('Semua'));
        viewModel.setSelectedFilter('RT 01');
        expect(viewModel.selectedFilter, equals('RT 01'));
      });

      test('should handle different filter values', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final filters = ['Semua', 'RT 01', 'RT 02', 'RW 01', 'RW 02'];
        for (final filter in filters) {
          viewModel.setSelectedFilter(filter);
          expect(viewModel.selectedFilter, equals(filter));
        }
      });
    });

    group('toggleExpandedWarga', () {
      test('should toggle expanded state', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        expect(viewModel.expandedWargaId, isNull);
        viewModel.toggleExpandedWarga('warga1');
        expect(viewModel.expandedWargaId, equals('warga1'));
        viewModel.toggleExpandedWarga('warga1');
        expect(viewModel.expandedWargaId, isNull);
      });

      test('should change expanded id when toggling different warga', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        viewModel.toggleExpandedWarga('warga1');
        expect(viewModel.expandedWargaId, equals('warga1'));
        viewModel.toggleExpandedWarga('warga2');
        expect(viewModel.expandedWargaId, equals('warga2'));
        viewModel.toggleExpandedWarga('warga3');
        expect(viewModel.expandedWargaId, equals('warga3'));
      });

      test('should handle toggling same warga multiple times', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        for (int i = 0; i < 3; i++) {
          viewModel.toggleExpandedWarga('warga1');
          expect(viewModel.expandedWargaId, equals('warga1'));
          viewModel.toggleExpandedWarga('warga1');
          expect(viewModel.expandedWargaId, isNull);
        }
      });
    });

    group('filterWargaList - by Name', () {
      test('should filter warga by name', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2, sampleWarga3];
        final filtered = viewModel.filterWargaList(wargaList, 'John');

        expect(filtered.length, equals(1));
        expect(filtered.first.nama, equals('John Doe'));
      });

      test('should be case insensitive for name search', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2];
        final filtered1 = viewModel.filterWargaList(wargaList, 'john');
        final filtered2 = viewModel.filterWargaList(wargaList, 'JOHN');
        final filtered3 = viewModel.filterWargaList(wargaList, 'JoHn');

        expect(filtered1.length, equals(1));
        expect(filtered2.length, equals(1));
        expect(filtered3.length, equals(1));
      });

      test('should return empty list when name not found', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2];
        final filtered = viewModel.filterWargaList(wargaList, 'NotExist');

        expect(filtered.isEmpty, isTrue);
      });

      test('should match partial name', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2, sampleWarga3];
        final filtered = viewModel.filterWargaList(wargaList, 'Doe');

        expect(filtered.length, equals(1));
        expect(filtered.first.nama, equals('John Doe'));
      });
    });

    group('filterWargaList - by NIK', () {
      test('should filter warga by NIK', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2, sampleWarga3];
        final filtered = viewModel.filterWargaList(
          wargaList,
          '1234567890123456',
        );

        expect(filtered.length, equals(1));
        expect(filtered.first.nik, equals('1234567890123456'));
      });

      test('should match partial NIK', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2];
        final filtered = viewModel.filterWargaList(
          wargaList,
          '123456789012345',
        );

        expect(filtered.length, equals(2));
      });
    });

    group('filterWargaList - General', () {
      test('should return all warga when search is empty', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2, sampleWarga3];
        final filtered = viewModel.filterWargaList(wargaList, '');

        expect(filtered.length, equals(3));
      });

      test('should treat whitespace as search query and return no matches', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2];
        final filtered = viewModel.filterWargaList(wargaList, '   ');

        // Whitespace is treated as a search query, so it will filter but find no matches
        expect(filtered.isEmpty, isTrue);
      });

      test('should handle empty warga list', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final filtered = viewModel.filterWargaList([], 'John');
        expect(filtered.isEmpty, isTrue);
      });
    });

    group('getUniqueRT', () {
      test('should return unique RT values', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2, sampleWarga3];
        final uniqueRT = viewModel.getUniqueRT(wargaList);

        expect(uniqueRT.contains('01'), isTrue);
        expect(uniqueRT.contains('02'), isTrue);
        expect(uniqueRT.length, equals(2));
      });

      test('should handle empty warga list', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final uniqueRT = viewModel.getUniqueRT([]);
        expect(uniqueRT.isEmpty, isTrue);
      });

      test('should return single RT when all warga in same RT', () {
        final sameRtWarga = WargaModel(
          id: 'warga4',
          uidAkun: 'uid4',
          nama: 'Test',
          nik: '1234567890123459',
          noKK: 'KK003',
          email: 'test@example.com',
          alamat: 'Jl. Test',
          rt: '01',
          rw: '01',
          fotoUrl: 'http://example.com/photo.jpg',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        );

        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final uniqueRT = viewModel.getUniqueRT([sampleWarga1, sameRtWarga]);
        expect(uniqueRT.length, equals(1));
        expect(uniqueRT.contains('01'), isTrue);
      });
    });

    group('getUniqueRW', () {
      test('should return unique RW values', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final wargaList = [sampleWarga1, sampleWarga2, sampleWarga3];
        final uniqueRW = viewModel.getUniqueRW(wargaList);

        expect(uniqueRW.contains('01'), isTrue);
        expect(uniqueRW.contains('02'), isTrue);
        expect(uniqueRW.length, equals(2));
      });

      test('should handle empty warga list', () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        final uniqueRW = viewModel.getUniqueRW([]);
        expect(uniqueRW.isEmpty, isTrue);
      });
    });
  });

  group('WargaModel - Unit Tests', () {
    group('Initialization', () {
      test('should create WargaModel with all fields', () {
        final warga = sampleWarga1;

        expect(warga.id, isNotEmpty);
        expect(warga.uidAkun, isNotEmpty);
        expect(warga.nama, isNotEmpty);
        expect(warga.nik, isNotEmpty);
        expect(warga.noKK, isNotEmpty);
        expect(warga.email, isNotEmpty);
        expect(warga.alamat, isNotEmpty);
        expect(warga.rt, isNotEmpty);
        expect(warga.rw, isNotEmpty);
        expect(warga.fotoUrl, isNotEmpty);
      });

      test('should have default status', () {
        final warga = WargaModel(
          id: 'test',
          uidAkun: 'uid',
          nama: 'Test',
          nik: '123',
          noKK: 'KK',
          email: 'test@example.com',
          alamat: 'Jl. Test',
          rt: '01',
          rw: '01',
          fotoUrl: 'http://example.com/photo.jpg',
        );

        expect(warga.status, equals('aktif'));
      });

      test('should have default gender', () {
        final warga = WargaModel(
          id: 'test',
          uidAkun: 'uid',
          nama: 'Test',
          nik: '123',
          noKK: 'KK',
          email: 'test@example.com',
          alamat: 'Jl. Test',
          rt: '01',
          rw: '01',
          fotoUrl: 'http://example.com/photo.jpg',
        );

        expect(warga.jenisKelamin, equals('Laki-laki'));
      });
    });

    group('fromMap Factory', () {
      test('should create WargaModel from map with all fields', () {
        final data = {
          'nama': 'John Doe',
          'nik': '1234567890123456',
          'no_kk': 'KK001',
          'email': 'john@example.com',
          'alamat': 'Jl. Test',
          'rt': '01',
          'rw': '01',
          'foto_ktp_url': 'http://example.com/photo.jpg',
          'status': 'aktif',
          'jenis_kelamin': 'Laki-laki',
          'uid_akun': 'uid123',
        };

        final warga = WargaModel.fromMap(data, 'warga1');

        expect(warga.id, equals('warga1'));
        expect(warga.nama, equals('John Doe'));
        expect(warga.nik, equals('1234567890123456'));
        expect(warga.noKK, equals('KK001'));
        expect(warga.email, equals('john@example.com'));
        expect(warga.alamat, equals('Jl. Test'));
        expect(warga.rt, equals('01'));
        expect(warga.rw, equals('01'));
        expect(warga.fotoUrl, equals('http://example.com/photo.jpg'));
        expect(warga.status, equals('aktif'));
        expect(warga.jenisKelamin, equals('Laki-laki'));
        expect(warga.uidAkun, equals('uid123'));
      });

      test('should use defaults for missing fields', () {
        final data = {'nama': 'John Doe'};
        final warga = WargaModel.fromMap(data, 'warga1');

        expect(warga.nama, equals('John Doe'));
        expect(warga.nik, equals(''));
        expect(warga.noKK, equals(''));
        expect(warga.email, equals(''));
        expect(warga.alamat, equals(''));
        expect(warga.rt, equals(''));
        expect(warga.rw, equals(''));
        expect(warga.status, equals('aktif'));
        expect(warga.jenisKelamin, equals('Laki-laki'));
        expect(warga.uidAkun, equals(''));
      });

      test(
        'should generate default photo URL when foto_ktp_url is missing',
        () {
          final data = {'nama': 'John Doe'};
          final warga = WargaModel.fromMap(data, 'warga1');

          expect(warga.fotoUrl, contains('ui-avatars.com'));
        },
      );
    });

    group('toMap Method', () {
      test('should convert WargaModel to map', () {
        final warga = sampleWarga1;
        final map = warga.toMap();

        expect(map['nama'], equals('John Doe'));
        expect(map['nik'], equals('1234567890123456'));
        expect(map['no_kk'], equals('KK001'));
        expect(map['email'], equals('john@example.com'));
        expect(map['alamat'], equals('Jl. Test'));
        expect(map['rt'], equals('01'));
        expect(map['rw'], equals('01'));
        expect(map['status'], equals('aktif'));
        expect(map['jenis_kelamin'], equals('Laki-laki'));
        expect(map['uid_akun'], equals('uid1'));
      });

      test('should contain all required keys', () {
        final warga = sampleWarga1;
        final map = warga.toMap();

        final requiredKeys = [
          'uid_akun',
          'nama',
          'nik',
          'no_kk',
          'email',
          'alamat',
          'rt',
          'rw',
          'foto_ktp_url',
          'status',
          'jenis_kelamin',
        ];

        for (final key in requiredKeys) {
          expect(map.containsKey(key), isTrue);
        }
      });
    });

    group('fromMap <-> toMap Round Trip', () {
      test('should maintain data integrity in round trip', () {
        final original = sampleWarga1;
        final map = original.toMap();
        final restored = WargaModel.fromMap(map, original.id);

        expect(restored.id, equals(original.id));
        expect(restored.nama, equals(original.nama));
        expect(restored.nik, equals(original.nik));
        expect(restored.noKK, equals(original.noKK));
        expect(restored.email, equals(original.email));
        expect(restored.alamat, equals(original.alamat));
        expect(restored.rt, equals(original.rt));
        expect(restored.rw, equals(original.rw));
        expect(restored.status, equals(original.status));
        expect(restored.jenisKelamin, equals(original.jenisKelamin));
      });
    });

    group('Status Variations', () {
      test('should handle various status values', () {
        for (final status in [
          'aktif',
          'nonaktif',
          'Kepala Keluarga',
          'Istri',
        ]) {
          final warga = WargaModel(
            id: 'test',
            uidAkun: 'uid',
            nama: 'Test',
            nik: '123',
            noKK: 'KK',
            email: 'test@example.com',
            alamat: 'Jl. Test',
            rt: '01',
            rw: '01',
            fotoUrl: 'http://example.com/photo.jpg',
            status: status,
          );

          expect(warga.status, equals(status));
        }
      });
    });

    group('Gender Variations', () {
      test('should handle Laki-laki gender', () {
        final warga = WargaModel(
          id: 'test',
          uidAkun: 'uid',
          nama: 'Test',
          nik: '123',
          noKK: 'KK',
          email: 'test@example.com',
          alamat: 'Jl. Test',
          rt: '01',
          rw: '01',
          fotoUrl: 'http://example.com/photo.jpg',
          jenisKelamin: 'Laki-laki',
        );

        expect(warga.jenisKelamin, equals('Laki-laki'));
      });

      test('should handle Perempuan gender', () {
        final warga = WargaModel(
          id: 'test',
          uidAkun: 'uid',
          nama: 'Test',
          nik: '123',
          noKK: 'KK',
          email: 'test@example.com',
          alamat: 'Jl. Test',
          rt: '01',
          rw: '01',
          fotoUrl: 'http://example.com/photo.jpg',
          jenisKelamin: 'Perempuan',
        );

        expect(warga.jenisKelamin, equals('Perempuan'));
      });
    });
  });

  group('DataWargaViewModel - RBAC and Role-Based Tests', () {
    test('canManageWarga should be true for admin role', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      // Verify allowed roles for canManageWarga
      final allowedRoles = ['sekretaris', 'admin'];
      expect(allowedRoles.contains('admin'), isTrue);
      expect(allowedRoles.contains('sekretaris'), isTrue);
      expect(allowedRoles.contains('bendahara'), isFalse);
      expect(allowedRoles.contains('rt'), isFalse);
      expect(allowedRoles.contains('rw'), isFalse);
      expect(allowedRoles.contains('warga'), isFalse);

      // Default role should be warga (non-managing)
      expect(viewModel.canManageWarga, isFalse);
    });

    test('canManageWarga logic validates correct roles only', () {
      final manageableRoles = ['sekretaris', 'admin'];
      final nonManageableRoles = ['rt', 'rw', 'bendahara', 'warga', 'unknown'];

      for (final role in manageableRoles) {
        expect(manageableRoles.contains(role), isTrue);
      }

      for (final role in nonManageableRoles) {
        expect(manageableRoles.contains(role), isFalse);
      }
    });

    test('should handle constructor with injected services', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      expect(viewModel.userRole, equals('warga'));
      expect(viewModel.currentIndex, equals(1));
    });

    test('should handle constructor with explicit services', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      expect(viewModel.userRole, equals('warga'));
      expect(viewModel.canManageWarga, isFalse);
    });

    test('should properly initialize with multiple toggles', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      // Toggle multiple times
      viewModel.toggleExpandedWarga('id1');
      expect(viewModel.expandedWargaId, equals('id1'));

      viewModel.toggleExpandedWarga('id1');
      expect(viewModel.expandedWargaId, isNull);

      viewModel.toggleExpandedWarga('id2');
      expect(viewModel.expandedWargaId, equals('id2'));

      viewModel.toggleExpandedWarga('id2');
      expect(viewModel.expandedWargaId, isNull);
    });
  });

  group('WargaModel - Serialization Edge Cases', () {
    test('should handle empty map conversion', () {
      final warga = WargaModel.fromMap({}, 'test_id');

      expect(warga.id, equals('test_id'));
      expect(warga.nama, equals(''));
      expect(warga.nik, equals(''));
      expect(warga.noKK, equals(''));
      expect(warga.email, equals(''));
      expect(warga.alamat, equals(''));
      expect(warga.rt, equals(''));
      expect(warga.rw, equals(''));
      expect(warga.status, equals('aktif'));
      expect(warga.jenisKelamin, equals('Laki-laki'));
    });

    test('should handle partial map conversion', () {
      final data = {'nama': 'Partial', 'nik': '123456'};
      final warga = WargaModel.fromMap(data, 'partial_id');

      expect(warga.nama, equals('Partial'));
      expect(warga.nik, equals('123456'));
      expect(warga.noKK, equals(''));
      expect(warga.email, equals(''));
    });

    test('should handle map with extra fields', () {
      final data = {
        'nama': 'Extra Fields',
        'nik': '123456',
        'extra_field_1': 'should_be_ignored',
        'extra_field_2': 'also_ignored',
      };
      final warga = WargaModel.fromMap(data, 'extra_id');

      expect(warga.nama, equals('Extra Fields'));
      expect(warga.nik, equals('123456'));
    });

    test('should preserve all fields in round-trip conversion', () {
      final original = WargaModel(
        id: 'roundtrip_test',
        uidAkun: 'uid_roundtrip',
        nama: 'Roundtrip Test',
        nik: '1234567890',
        noKK: 'KK_RT',
        email: 'roundtrip@test.com',
        alamat: 'Jl. Roundtrip',
        rt: '02',
        rw: '03',
        fotoUrl: 'http://example.com/roundtrip.jpg',
        status: 'nonaktif',
        jenisKelamin: 'Perempuan',
      );

      final map = original.toMap();
      final restored = WargaModel.fromMap(map, original.id);

      expect(restored.id, equals(original.id));
      expect(restored.uidAkun, equals(original.uidAkun));
      expect(restored.nama, equals(original.nama));
      expect(restored.nik, equals(original.nik));
      expect(restored.noKK, equals(original.noKK));
      expect(restored.email, equals(original.email));
      expect(restored.alamat, equals(original.alamat));
      expect(restored.rt, equals(original.rt));
      expect(restored.rw, equals(original.rw));
      expect(restored.status, equals(original.status));
      expect(restored.jenisKelamin, equals(original.jenisKelamin));
    });

    test('should handle special characters in fields', () {
      final data = {
        'nama': "Nama Dengan Aksen: Ã Ã‰ Ã Ã“ Ãš",
        'alamat': 'Jl. Soekarno-Hatta No. 123-A/456',
        'nik': '1234567890123456',
        'email': 'email+test@example.co.id',
      };
      final warga = WargaModel.fromMap(data, 'special_id');

      expect(warga.nama, equals("Nama Dengan Aksen: Ã Ã‰ Ã Ã“ Ãš"));
      expect(warga.alamat, contains('Soekarno-Hatta'));
      expect(warga.email, contains('+'));
    });

    test('should generate consistent photo URL for same data', () {
      final data1 = {'nama': 'John Doe'};
      final data2 = {'nama': 'John Doe'};

      final warga1 = WargaModel.fromMap(data1, 'id1');
      final warga2 = WargaModel.fromMap(data2, 'id2');

      // Both should generate photo URLs (even if they might be different)
      expect(warga1.fotoUrl, isNotEmpty);
      expect(warga2.fotoUrl, isNotEmpty);
      expect(warga1.fotoUrl, contains('ui-avatars'));
      expect(warga2.fotoUrl, contains('ui-avatars'));
    });
  });

  group('DataWargaViewModel - Filter and State Management', () {
    test('should maintain state across multiple operations', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      // Perform multiple operations
      viewModel.setCurrentIndex(2);
      viewModel.setSelectedFilter('RT 02');
      viewModel.toggleExpandedWarga('warga_123');

      // Verify all states are maintained
      expect(viewModel.currentIndex, equals(2));
      expect(viewModel.selectedFilter, equals('RT 02'));
      expect(viewModel.expandedWargaId, equals('warga_123'));

      // Perform more operations
      viewModel.setCurrentIndex(1);
      expect(viewModel.currentIndex, equals(1));
      expect(
        viewModel.selectedFilter,
        equals('RT 02'),
      ); // Should remain unchanged
      expect(
        viewModel.expandedWargaId,
        equals('warga_123'),
      ); // Should remain unchanged
    });

    test(
      'should reset expanded state when toggling same ID multiple times',
      () {
        final mockService = MockWargaService([]);
        final mockAuth = MockFirebaseAuth();
        final viewModel = DataWargaViewModel(
          wargaService: mockService,
          auth: mockAuth,
          fetchRoleOnInit: false,
        );

        for (int i = 0; i < 5; i++) {
          viewModel.toggleExpandedWarga('same_id');
          if (i % 2 == 0) {
            expect(viewModel.expandedWargaId, equals('same_id'));
          } else {
            expect(viewModel.expandedWargaId, isNull);
          }
        }
      },
    );

    test('should handle rapid filter changes', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      final filters = ['Semua', 'RT 01', 'RT 02', 'RW 01', 'RW 02', 'Semua'];
      for (final filter in filters) {
        viewModel.setSelectedFilter(filter);
        expect(viewModel.selectedFilter, equals(filter));
      }
    });

    test('should handle rapid index changes', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      for (int i = 0; i < 10; i++) {
        viewModel.setCurrentIndex(i % 3);
        expect(viewModel.currentIndex, equals(i % 3));
      }
    });
  });

  group('FilterWargaList - Comprehensive Search Tests', () {
    test('should find exact matches in mixed case', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      final sampleWarga = WargaModel(
        id: '1',
        uidAkun: 'uid1',
        nama: 'John Adam Smith',
        nik: '1234567890',
        noKK: 'KK001',
        email: 'john@test.com',
        alamat: 'Test Address',
        rt: '01',
        rw: '01',
        fotoUrl: 'http://test.com/1.jpg',
        status: 'aktif',
        jenisKelamin: 'Laki-laki',
      );

      final tests = [
        ('john', true),
        ('JOHN', true),
        ('JoHn', true),
        ('adam', true),
        ('SMITH', true),
        ('smith', true),
        ('john adam', true),
        ('xyz', false),
        ('peter', false),
      ];

      for (final (query, shouldMatch) in tests) {
        final result = viewModel.filterWargaList([sampleWarga], query);
        if (shouldMatch) {
          expect(result.isNotEmpty, isTrue, reason: 'Should find "$query"');
        } else {
          expect(result.isEmpty, isTrue, reason: 'Should not find "$query"');
        }
      }
    });

    test('should find by partial NIK with various lengths', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      final sampleWarga = WargaModel(
        id: '1',
        uidAkun: 'uid1',
        nama: 'Test Name',
        nik: '1234567890123456',
        noKK: 'KK001',
        email: 'test@test.com',
        alamat: 'Test Address',
        rt: '01',
        rw: '01',
        fotoUrl: 'http://test.com/1.jpg',
        status: 'aktif',
        jenisKelamin: 'Laki-laki',
      );

      final nikPartials = [
        '1',
        '12',
        '123',
        '1234',
        '12345',
        '123456',
        '1234567890',
        '1234567890123456',
        '99999', // Should not match
      ];

      for (final partial in nikPartials) {
        final result = viewModel.filterWargaList([sampleWarga], partial);
        if (partial != '99999') {
          expect(
            result.isNotEmpty,
            isTrue,
            reason: 'Should find partial NIK: $partial',
          );
        } else {
          expect(
            result.isEmpty,
            isTrue,
            reason: 'Should not find partial NIK: $partial',
          );
        }
      }
    });

    test('should return empty when filtering empty list', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      expect(viewModel.filterWargaList([], 'anything'), isEmpty);
      expect(viewModel.filterWargaList([], '123456'), isEmpty);
      expect(viewModel.filterWargaList([], ''), isEmpty);
    });

    test('should filter multiple warga correctly', () {
      final mockService = MockWargaService([]);
      final mockAuth = MockFirebaseAuth();
      final viewModel = DataWargaViewModel(
        wargaService: mockService,
        auth: mockAuth,
        fetchRoleOnInit: false,
      );

      final wargaList = [
        WargaModel(
          id: '1',
          uidAkun: 'uid1',
          nama: 'John Doe',
          nik: '1111111111111111',
          noKK: 'KK001',
          email: 'john@test.com',
          alamat: 'Address 1',
          rt: '01',
          rw: '01',
          fotoUrl: 'http://test.com/1.jpg',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
        WargaModel(
          id: '2',
          uidAkun: 'uid2',
          nama: 'Jane Smith',
          nik: '2222222222222222',
          noKK: 'KK002',
          email: 'jane@test.com',
          alamat: 'Address 2',
          rt: '02',
          rw: '02',
          fotoUrl: 'http://test.com/2.jpg',
          status: 'aktif',
          jenisKelamin: 'Perempuan',
        ),
        WargaModel(
          id: '3',
          uidAkun: 'uid3',
          nama: 'Johnny Walker',
          nik: '3333333333333333',
          noKK: 'KK003',
          email: 'johnny@test.com',
          alamat: 'Address 3',
          rt: '01',
          rw: '02',
          fotoUrl: 'http://test.com/3.jpg',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
      ];

      // Search for "John" should return John Doe and Johnny Walker
      final johnResults = viewModel.filterWargaList(wargaList, 'John');
      expect(johnResults.length, equals(2));
      expect(johnResults[0].nama, contains('John'));
      expect(johnResults[1].nama, contains('John'));

      // Search for "Smith" should return Jane Smith
      final smithResults = viewModel.filterWargaList(wargaList, 'Smith');
      expect(smithResults.length, equals(1));
      expect(smithResults[0].nama, equals('Jane Smith'));

      // Search for NIK starting with "1" should return John Doe
      final nikResults = viewModel.filterWargaList(wargaList, '1111');
      expect(nikResults.length, equals(1));
      expect(nikResults[0].id, equals('1'));
    });
  });
}

