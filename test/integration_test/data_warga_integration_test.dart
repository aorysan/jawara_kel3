import 'package:flutter_test/flutter_test.dart';
import 'package:kampung_ku/models/warga_model.dart';

/// Integration test untuk data_warga module
/// Coverage: WargaModel serialization dan filtering logic
void main() {
  group('WargaModel - Serialization', () {
    test('fromMap creates valid WargaModel with all fields', () {
      final data = {
        'uid_akun': 'firebase_uid_123',
        'nama': 'Ahmad Hidayat',
        'nik': '3201234567890123',
        'no_kk': '3201111111111111',
        'email': 'ahmad@example.com',
        'alamat': 'Jl. Merdeka No. 45',
        'rt': '005',
        'rw': '003',
        'foto_ktp_url': 'https://example.com/photo.jpg',
        'status': 'aktif',
        'jenis_kelamin': 'Laki-laki',
      };

      final warga = WargaModel.fromMap(data, 'warga123');

      expect(warga.id, 'warga123');
      expect(warga.uidAkun, 'firebase_uid_123');
      expect(warga.nama, 'Ahmad Hidayat');
      expect(warga.nik, '3201234567890123');
      expect(warga.email, 'ahmad@example.com');
      expect(warga.rt, '005');
      expect(warga.rw, '003');
      expect(warga.status, 'aktif');
    });

    test('toMap converts WargaModel to correct map structure', () {
      final warga = WargaModel(
        id: 'test_001',
        uidAkun: 'uid_test',
        nama: 'Siti Nurhaliza',
        nik: '3202987654321098',
        noKK: '3202222222222222',
        email: 'siti@example.com',
        alamat: 'Jl. Kenanga No. 12',
        rt: '003',
        rw: '001',
        fotoUrl: '',
        status: 'aktif',
        jenisKelamin: 'Perempuan',
      );

      final map = warga.toMap();

      expect(map['uid_akun'], 'uid_test');
      expect(map['nama'], 'Siti Nurhaliza');
      expect(map['nik'], '3202987654321098');
      expect(map['no_kk'], '3202222222222222');
      expect(map['email'], 'siti@example.com');
      expect(map['rt'], '003');
      expect(map['status'], 'aktif');
      expect(map['jenis_kelamin'], 'Perempuan');
    });

    test('fromMap handles missing optional fields with defaults', () {
      final data = {
        'nama': 'Budi Santoso',
        'nik': '3203123456789012',
        'no_kk': '3203333333333333',
        'email': 'budi@example.com',
        'alamat': 'Jl. Raya No. 99',
        'rt': '001',
        'rw': '001',
      };

      final warga = WargaModel.fromMap(data, 'warga456');

      expect(warga.id, 'warga456');
      expect(warga.uidAkun, ''); // Default empty string
      expect(warga.status, 'aktif'); // Default
      expect(warga.jenisKelamin, 'Laki-laki'); // Default
      expect(warga.fotoUrl, contains('ui-avatars.com')); // Generated avatar
    });

    test('Model creates default avatar URL when foto_ktp_url is missing', () {
      final data = {
        'nama': 'Dewi Lestari',
        'nik': '3204444444444444',
        'no_kk': '3204444444444444',
        'email': 'dewi@example.com',
        'alamat': 'Jl. Anggrek',
        'rt': '002',
        'rw': '002',
      };

      final warga = WargaModel.fromMap(data, 'test123');

      expect(warga.fotoUrl, contains('ui-avatars.com'));
      expect(warga.fotoUrl, contains('Dewi')); // Name in URL
    });
  });

  group('WargaModel - Filtering Logic', () {
    late List<WargaModel> testData;

    setUp(() {
      testData = [
        WargaModel(
          id: '1',
          uidAkun: 'uid1',
          nama: 'Ahmad Rizki Fauzi',
          nik: '3201111111111111',
          noKK: 'KK_001',
          email: 'ahmad.rizki@mail.com',
          alamat: 'Jl. Mawar No. 1',
          rt: '001',
          rw: '001',
          fotoUrl: '',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
        WargaModel(
          id: '2',
          uidAkun: 'uid2',
          nama: 'Siti Aminah',
          nik: '3201222222222222',
          noKK: 'KK_001',
          email: 'siti.aminah@mail.com',
          alamat: 'Jl. Mawar No. 1',
          rt: '001',
          rw: '001',
          fotoUrl: '',
          status: 'aktif',
          jenisKelamin: 'Perempuan',
        ),
        WargaModel(
          id: '3',
          uidAkun: 'uid3',
          nama: 'Budi Santoso',
          nik: '3201333333333333',
          noKK: 'KK_002',
          email: 'budi.santoso@mail.com',
          alamat: 'Jl. Melati No. 5',
          rt: '002',
          rw: '001',
          fotoUrl: '',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
        WargaModel(
          id: '4',
          uidAkun: 'uid4',
          nama: 'Dewi Lestari',
          nik: '3201444444444444',
          noKK: 'KK_003',
          email: 'dewi.lestari@mail.com',
          alamat: 'Jl. Anggrek No. 10',
          rt: '003',
          rw: '002',
          fotoUrl: '',
          status: 'keluar',
          jenisKelamin: 'Perempuan',
        ),
        WargaModel(
          id: '5',
          uidAkun: 'uid5',
          nama: 'Eko Prasetyo',
          nik: '3201555555555555',
          noKK: 'KK_004',
          email: 'eko.prasetyo@mail.com',
          alamat: 'Jl. Kenanga No. 7',
          rt: '001',
          rw: '002',
          fotoUrl: '',
          status: 'aktif',
          jenisKelamin: 'Laki-laki',
        ),
      ];
    });

    test('Filter by RT returns correct warga count', () {
      final filteredRT1 = testData.where((w) => w.rt == '001').toList();
      final filteredRT2 = testData.where((w) => w.rt == '002').toList();
      final filteredRT3 = testData.where((w) => w.rt == '003').toList();

      expect(filteredRT1.length, 3);
      expect(filteredRT2.length, 1);
      expect(filteredRT3.length, 1);
      expect(filteredRT1.every((w) => w.rt == '001'), true);
    });

    test('Filter by RW returns correct warga count', () {
      final filteredRW1 = testData.where((w) => w.rw == '001').toList();
      final filteredRW2 = testData.where((w) => w.rw == '002').toList();

      expect(filteredRW1.length, 3);
      expect(filteredRW2.length, 2);
      expect(filteredRW1.every((w) => w.rw == '001'), true);
    });

    test('Search by nama (case insensitive) works correctly', () {
      final searchAhmad = testData
          .where((w) => w.nama.toLowerCase().contains('ahmad'))
          .toList();
      final searchSiti = testData
          .where((w) => w.nama.toLowerCase().contains('siti'))
          .toList();

      expect(searchAhmad.length, 1);
      expect(searchAhmad.first.nama, 'Ahmad Rizki Fauzi');
      expect(searchSiti.length, 1);
      expect(searchSiti.first.nama, 'Siti Aminah');
    });

    test('Search by NIK partial match works', () {
      final searchNIK = testData.where((w) => w.nik.contains('333')).toList();

      expect(searchNIK.length, 1);
      expect(searchNIK.first.nama, 'Budi Santoso');
    });

    test('Family grouping by noKK works correctly', () {
      final family001 = testData.where((w) => w.noKK == 'KK_001').toList();

      expect(family001.length, 2);
      expect(
        family001.map((w) => w.nama).toList(),
        containsAll(['Ahmad Rizki Fauzi', 'Siti Aminah']),
      );
      // Verify they have same address (family members)
      expect(family001.every((w) => w.alamat == 'Jl. Mawar No. 1'), true);
    });

    test('Filter by status returns active and non-active warga', () {
      final aktif = testData.where((w) => w.status == 'aktif').toList();
      final keluar = testData.where((w) => w.status == 'keluar').toList();

      expect(aktif.length, 4);
      expect(keluar.length, 1);
      expect(keluar.first.nama, 'Dewi Lestari');
    });

    test('Combined filters (RT + search) work together', () {
      const searchQuery = 'ahmad';
      final filtered = testData
          .where((w) => w.rt == '001')
          .where((w) => w.nama.toLowerCase().contains(searchQuery))
          .toList();

      expect(filtered.length, 1);
      expect(filtered.first.nama, 'Ahmad Rizki Fauzi');
      expect(filtered.first.rt, '001');
    });

    test('Combined filters (RW + status) work together', () {
      final filtered = testData
          .where((w) => w.rw == '002')
          .where((w) => w.status == 'aktif')
          .toList();

      expect(filtered.length, 1);
      expect(filtered.first.nama, 'Eko Prasetyo');
    });

    test('Get unique RT list from data', () {
      final rtSet = <String>{};
      for (var warga in testData) {
        if (warga.rt.isNotEmpty) rtSet.add(warga.rt);
      }
      final uniqueRT = rtSet.toList()..sort();

      expect(uniqueRT.length, 3);
      expect(uniqueRT, ['001', '002', '003']);
    });

    test('Get unique RW list from data', () {
      final rwSet = <String>{};
      for (var warga in testData) {
        if (warga.rw.isNotEmpty) rwSet.add(warga.rw);
      }
      final uniqueRW = rwSet.toList()..sort();

      expect(uniqueRW.length, 2);
      expect(uniqueRW, ['001', '002']);
    });

    test('Empty search query returns no matches', () {
      final noMatch = testData
          .where((w) => w.nama.toLowerCase().contains('xyz123'))
          .toList();

      expect(noMatch.length, 0);
      expect(noMatch, isEmpty);
    });

    test('Filter by jenisKelamin returns correct counts', () {
      final lakiLaki = testData
          .where((w) => w.jenisKelamin == 'Laki-laki')
          .toList();
      final perempuan = testData
          .where((w) => w.jenisKelamin == 'Perempuan')
          .toList();

      expect(lakiLaki.length, 3);
      expect(perempuan.length, 2);
    });

    test('Combined filter (RT + RW + Status) works correctly', () {
      final filtered = testData
          .where((w) => w.rt == '001')
          .where((w) => w.rw == '001')
          .where((w) => w.status == 'aktif')
          .toList();

      expect(filtered.length, 2);
      expect(
        filtered.every(
          (w) => w.rt == '001' && w.rw == '001' && w.status == 'aktif',
        ),
        true,
      );
    });
  });

  group('WargaModel - Edge Cases', () {
    test('Empty noKK does not break family grouping', () {
      final warga = WargaModel(
        id: 'test',
        uidAkun: 'uid',
        nama: 'Test User',
        nik: '123',
        noKK: '',
        email: 'test@test.com',
        alamat: 'Test',
        rt: '001',
        rw: '001',
        fotoUrl: '',
        status: 'aktif',
        jenisKelamin: 'Laki-laki',
      );

      expect(warga.noKK, '');
      expect(warga.noKK.isEmpty, true);
    });

    test('Email field is stored correctly', () {
      final warga1 = WargaModel(
        id: '1',
        uidAkun: 'uid1',
        nama: 'User 1',
        nik: '111',
        noKK: 'KK1',
        email: 'user1@example.com',
        alamat: 'Alamat 1',
        rt: '001',
        rw: '001',
        fotoUrl: '',
        status: 'aktif',
        jenisKelamin: 'Laki-laki',
      );

      final warga2 = WargaModel(
        id: '2',
        uidAkun: 'uid2',
        nama: 'User 2',
        nik: '222',
        noKK: 'KK2',
        email: 'user2@example.com',
        alamat: 'Alamat 2',
        rt: '001',
        rw: '001',
        fotoUrl: '',
        status: 'aktif',
        jenisKelamin: 'Perempuan',
      );

      final dataList = [warga1, warga2];
      final foundUser = dataList.firstWhere(
        (w) => w.email == 'user1@example.com',
      );

      expect(foundUser.nama, 'User 1');
    });
  });
}

