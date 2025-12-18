class MarketplaceModel {
  final String id;
  final String penjualId;
  final String namaPenjual; // Biar tahu siapa yang jual
  final String namaProduk;
  final String deskripsi;
  final int harga;
  final String kategori; // Penting buat ML: "Makanan", "Kerajinan", "Jasa"
  final String fotoUrl; // Link gambar dummy
  final double rating; // 0.0 - 5.0

  MarketplaceModel({
    required this.id,
    required this.penjualId,
    required this.namaPenjual,
    required this.namaProduk,
    required this.deskripsi,
    required this.harga,
    required this.kategori,
    required this.fotoUrl,
    required this.rating,
  });

  factory MarketplaceModel.fromMap(Map<String, dynamic> data, String id) {
    return MarketplaceModel(
      id: id,
      penjualId: data['penjual_id'] ?? '',
      namaPenjual: data['nama_penjual'] ?? 'Warga',
      namaProduk: data['nama_produk'] ?? 'Produk Tanpa Nama',
      deskripsi: data['deskripsi'] ?? '',
      harga: data['harga'] ?? 0,
      kategori: data['kategori'] ?? 'Umum',
      fotoUrl:
          data['foto_url'] ?? 'https://ui-avatars.com/api/?name=Item&size=150',
      rating: (data['rating'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'penjual_id': penjualId,
      'nama_penjual': namaPenjual,
      'nama_produk': namaProduk,
      'deskripsi': deskripsi,
      'harga': harga,
      'kategori': kategori,
      'foto_url': fotoUrl,
      'rating': rating,
    };
  }
}

