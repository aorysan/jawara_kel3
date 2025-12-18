class DashboardModel {
  final int totalWarga;
  final int totalPemasukan; // Uang Masuk (Lunas)
  final int totalTunggakan; // Uang Pending
  final int totalProduk;
  final int wargaAktif; // Jumlah warga yang lunas
  final int wargaNunggak; // Jumlah warga yang pending
  final Map<String, Map<String, int>>
  monthlyData; // Data per bulan: {bulan: {lunas: x, pending: y}}

  DashboardModel({
    required this.totalWarga,
    required this.totalPemasukan,
    required this.totalTunggakan,
    required this.totalProduk,
    required this.wargaAktif,
    required this.wargaNunggak,
    required this.monthlyData,
  });

  // Default data (Nol semua) saat loading
  factory DashboardModel.empty() {
    return DashboardModel(
      totalWarga: 0,
      totalPemasukan: 0,
      totalTunggakan: 0,
      totalProduk: 0,
      wargaAktif: 0,
      wargaNunggak: 0,
      monthlyData: {},
    );
  }
}

