class WargaModel {
  final String id;
  final String nama;
  final String nik;
  final String alamat;
  final String rt;
  final String rw;
  final String fotoUrl; // Kita isi link dummy nanti
  final String status; // aktif / tidak aktif

  WargaModel({
    required this.id,
    required this.nama,
    required this.nik,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.fotoUrl,
    this.status = 'aktif',
  });

  factory WargaModel.fromMap(Map<String, dynamic> data, String id) {
    return WargaModel(
      id: id,
      nama: data['nama'] ?? '',
      nik: data['nik'] ?? '',
      alamat: data['alamat'] ?? '',
      rt: data['rt'] ?? '',
      rw: data['rw'] ?? '',
      // Jika tidak ada foto, pakai avatar generator berdasarkan nama
      fotoUrl:
          data['foto_ktp_url'] ??
          'https://ui-avatars.com/api/?name=${data['nama']}&background=random',
      status: data['status'] ?? 'aktif',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'nik': nik,
      'alamat': alamat,
      'rt': rt,
      'rw': rw,
      'foto_ktp_url': fotoUrl,
      'status': status,
    };
  }
}
