class WargaModel {
  final String id;
  final String uidAkun; // TAMBAHAN: ID Akun Login Firebase
  final String nama;
  final String nik;
  final String noKK;
  final String email;
  final String alamat;
  final String rt;
  final String rw;
  final String fotoUrl;
  final String status;
  final String jenisKelamin;

  WargaModel({
    required this.id,
    required this.uidAkun, // Wajib diisi (bisa string kosong jika belum ada akun)
    required this.nama,
    required this.nik,
    required this.noKK,
    required this.email,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.fotoUrl,
    this.status = 'aktif',
    this.jenisKelamin = 'Laki-laki',
  });

  factory WargaModel.fromMap(Map<String, dynamic> data, String id) {
    return WargaModel(
      id: id,
      // Ambil uid_akun, jika tidak ada (data lama) kasih string kosong
      uidAkun: data['uid_akun'] ?? '',
      nama: data['nama'] ?? '',
      nik: data['nik'] ?? '',
      noKK: data['no_kk'] ?? '',
      email: data['email'] ?? '',
      alamat: data['alamat'] ?? '',
      rt: data['rt'] ?? '',
      rw: data['rw'] ?? '',
      fotoUrl:
          data['foto_ktp_url'] ??
          'https://ui-avatars.com/api/?name=${data['nama']}&background=random',
      status: data['status'] ?? 'aktif',
      jenisKelamin: data['jenis_kelamin'] ?? 'Laki-laki',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid_akun': uidAkun, // Simpan ke database
      'nama': nama,
      'nik': nik,
      'no_kk': noKK,
      'email': email,
      'alamat': alamat,
      'rt': rt,
      'rw': rw,
      'foto_ktp_url': fotoUrl,
      'status': status,
      'jenis_kelamin': jenisKelamin,
    };
  }
}

