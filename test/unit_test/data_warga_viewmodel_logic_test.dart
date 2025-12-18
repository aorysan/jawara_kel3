import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:kampung_ku/view_models/data_warga_viewmodel.dart';
import 'package:kampung_ku/models/warga_model.dart';
import 'package:kampung_ku/services/warga_service.dart';

// Stub service tanpa koneksi Firebase untuk pengujian logic murni
class FakeWargaService implements IWargaService {
  @override
  Stream<List<WargaModel>> getWargaList() => const Stream.empty();

  @override
  Future<void> mutasiKeluar({
    required String id,
    required String alasan,
    required DateTime tanggalKeluar,
  }) async {}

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
}

/// Unit tests untuk DataWargaViewModel (logic only, tanpa Firebase)
void main() {
  group('DataWargaViewModel - State & RBAC', () {
    late DataWargaViewModel viewModel;

    setUp(() {
      viewModel = DataWargaViewModel(
        wargaService: FakeWargaService(),
        auth: MockFirebaseAuth(),
        fetchRoleOnInit: false,
      );
    });

    test('Default state', () {
      expect(viewModel.currentIndex, 1);
      expect(viewModel.selectedFilter, 'Semua');
      expect(viewModel.expandedWargaId, isNull);
      expect(viewModel.userRole, 'warga');
      expect(viewModel.canManageWarga, isFalse);
    });

    test('setCurrentIndex triggers notifyListeners', () {
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.setCurrentIndex(2);

      expect(viewModel.currentIndex, 2);
      expect(notified, isTrue);
    });

    test('setSelectedFilter updates filter and notifies', () {
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.setSelectedFilter('RT 002');

      expect(viewModel.selectedFilter, 'RT 002');
      expect(notified, isTrue);
    });

    test('toggleExpandedWarga expands and collapses correctly', () {
      viewModel.toggleExpandedWarga('w1');
      expect(viewModel.expandedWargaId, 'w1');

      viewModel.toggleExpandedWarga('w1');
      expect(viewModel.expandedWargaId, isNull);

      viewModel.toggleExpandedWarga('w2');
      expect(viewModel.expandedWargaId, 'w2');
    });
  });

  group('DataWargaViewModel - Filtering helpers', () {
    late DataWargaViewModel viewModel;
    late List<WargaModel> data;

    setUp(() {
      viewModel = DataWargaViewModel(
        wargaService: FakeWargaService(),
        auth: MockFirebaseAuth(),
        fetchRoleOnInit: false,
      );
      data = [
        WargaModel(
          id: '1',
          uidAkun: 'u1',
          nama: 'Andi',
          nik: '111',
          noKK: 'KK1',
          email: 'andi@test.com',
          alamat: 'Jl. A',
          rt: '001',
          rw: '001',
          fotoUrl: '',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
        WargaModel(
          id: '2',
          uidAkun: 'u2',
          nama: 'Budi',
          nik: '222',
          noKK: 'KK1',
          email: 'budi@test.com',
          alamat: 'Jl. A',
          rt: '002',
          rw: '001',
          fotoUrl: '',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
        WargaModel(
          id: '3',
          uidAkun: 'u3',
          nama: 'Citra',
          nik: '333',
          noKK: 'KK2',
          email: 'citra@test.com',
          alamat: 'Jl. B',
          rt: '001',
          rw: '002',
          fotoUrl: '',
          status: 'keluar',
          jenisKelamin: 'Perempuan',
        ),
      ];
    });

    test('getUniqueRT returns sorted unique RT values', () {
      final uniqueRT = viewModel.getUniqueRT(data);
      expect(uniqueRT, ['001', '002']);
    });

    test('getUniqueRW returns sorted unique RW values', () {
      final uniqueRW = viewModel.getUniqueRW(data);
      expect(uniqueRW, ['001', '002']);
    });

    test('filterWargaList returns all when filter Semua and empty search', () {
      viewModel.setSelectedFilter('Semua');
      final filtered = viewModel.filterWargaList(data, '');
      expect(filtered.length, 3);
    });

    test('filterWargaList filters by RT', () {
      viewModel.setSelectedFilter('RT 001');
      final filtered = viewModel.filterWargaList(data, '');
      expect(filtered.length, 2);
      expect(filtered.every((w) => w.rt == '001'), isTrue);
    });

    test('filterWargaList filters by RW', () {
      viewModel.setSelectedFilter('RW 002');
      final filtered = viewModel.filterWargaList(data, '');
      expect(filtered.length, 1);
      expect(filtered.first.rw, '002');
    });

    test('filterWargaList searches by name (case-insensitive)', () {
      viewModel.setSelectedFilter('Semua');
      final filtered = viewModel.filterWargaList(data, 'citra');
      expect(filtered.length, 1);
      expect(filtered.first.nama, 'Citra');
    });

    test('filterWargaList searches by NIK', () {
      viewModel.setSelectedFilter('Semua');
      final filtered = viewModel.filterWargaList(data, '222');
      expect(filtered.length, 1);
      expect(filtered.first.nik, '222');
    });

    test('filterWargaList combines filter and search', () {
      viewModel.setSelectedFilter('RT 001');
      final filtered = viewModel.filterWargaList(data, 'andi');
      expect(filtered.length, 1);
      expect(filtered.first.nama, 'Andi');
    });
  });
}

