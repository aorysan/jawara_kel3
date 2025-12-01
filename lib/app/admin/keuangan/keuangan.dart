import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import '../../../view_models/keuangan_viewmodel.dart';
import '../../../models/keuangan_model.dart';
import '../../../utils/formatters.dart';

class Keuangan extends StatefulWidget {
  const Keuangan({super.key});

  @override
  State<Keuangan> createState() => _KeuanganState();
}

class _KeuanganState extends State<Keuangan> {
  // State untuk filter periode
  String _selectedPeriode = 'Semua';

  // FUNGSI 1: INPUT PEMBAYARAN MANUAL (Dialog)
  void _showInputBayarDialog() {
    final namaController = TextEditingController();
    final nominalController = TextEditingController();
    final viewModel = context.read<KeuanganViewModel>();

    showDialog(
      context: context,
      builder: (context) {
        String selectedBulan = "November 2025";

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Input Pembayaran Iuran"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(labelText: "Nama Warga"),
                  ),
                  TextField(
                    controller: nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Nominal (Rp)",
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBulan,
                    items: ["Oktober 2025", "November 2025", "Desember 2025"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedBulan = v!),
                    decoration: const InputDecoration(labelText: "Bulan Iuran"),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (namaController.text.isNotEmpty &&
                        nominalController.text.isNotEmpty) {
                      await viewModel.bayarIuran(
                        wargaId: "manual_input",
                        namaWarga: namaController.text,
                        bulan: selectedBulan,
                        nominal: int.parse(nominalController.text),
                        metode: "tunai",
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Pembayaran berhasil dicatat!"),
                        ),
                      );
                    }
                  },
                  child: const Text("Simpan"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // FUNGSI 2: FILTER PERIODE (Dialog)
  void _showFilterPeriodeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Filter Periode Transaksi"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih periode yang ingin ditampilkan:',
                style: TextStyle(fontSize: 14, color: AppTheme.textGrey),
              ),
              const SizedBox(height: 16),
              _buildFilterOption('Semua'),
              _buildFilterOption('Bulan Ini'),
              _buildFilterOption('Tahun Ini'),
              _buildFilterOption('Tahun Kemarin'),
              _buildFilterOption('Tahun Lebih Lama'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterOption(String label) {
    return ListTile(
      title: Text(label),
      leading: Icon(
        _selectedPeriode == label
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
        color: _selectedPeriode == label ? AppTheme.primaryBlue : Colors.grey,
      ),
      selected: _selectedPeriode == label,
      onTap: () {
        setState(() {
          _selectedPeriode = label;
        });
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Filter diterapkan: $label'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }

  // FUNGSI 3: FILTER DATA BERDASARKAN PERIODE
  List<KeuanganModel> _filterByPeriode(List<KeuanganModel> allData) {
    if (_selectedPeriode == 'Semua') return allData;

    final now = DateTime.now();
    final currentYear = now.year;
    final lastYear = currentYear - 1;

    return allData.where((item) {
      final tanggal = item.tanggalBayar;

      switch (_selectedPeriode) {
        case 'Bulan Ini':
          return tanggal.year == now.year && tanggal.month == now.month;

        case 'Tahun Ini':
          return tanggal.year == currentYear;

        case 'Tahun Kemarin':
          return tanggal.year == lastYear;

        case 'Tahun Lebih Lama':
          return tanggal.year < lastYear;

        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<KeuanganViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.cardWhite,
          appBar: AppTheme.buildTitleBar(title: 'Keuangan'),

          // STREAM BUILDER UTAMA
          body: StreamBuilder<List<KeuanganModel>>(
            stream: viewModel.transaksiList,
            builder: (context, snapshot) {
              // Ambil Data
              final List<KeuanganModel> allData = snapshot.data ?? [];

              // Filter berdasarkan periode terlebih dahulu
              final List<KeuanganModel> filteredByPeriode = _filterByPeriode(
                allData,
              );

              // LOGIKA TAB menggunakan ViewModel
              final List<KeuanganModel> filteredList = viewModel
                  .filterTransaksiList(filteredByPeriode);

              // HITUNG STATISTIK menggunakan ViewModel (dari data yang sudah difilter periode)
              int totalPemasukan = viewModel.calculateTotalPemasukan(
                filteredByPeriode,
              );
              int totalTunggakan = viewModel.calculateTotalTunggakan(
                filteredByPeriode,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Summary Cards (Dinamis)
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _showFilterPeriodeDialog,
                            child: AppTheme.buildStatCard(
                              'Pemasukan',
                              Formatters.formatRupiah(totalPemasukan),
                              _selectedPeriode == 'Semua'
                                  ? 'Total Lunas'
                                  : _selectedPeriode,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: _showFilterPeriodeDialog,
                            child: AppTheme.buildStatCard(
                              'Pending',
                              Formatters.formatRupiah(totalTunggakan),
                              '${filteredByPeriode.where((i) => i.status == 'pending').length} antrian',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tombol Input Manual
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: _showInputBayarDialog, // Panggil Dialog
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        label: const Text(
                          'Input Pembayaran Manual',
                          style: TextStyle(
                            color: AppTheme.backgroundColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tab Selector
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          _buildTabButton('Riwayat Transaksi', true, viewModel),
                          _buildTabButton('Perlu Verifikasi', false, viewModel),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // LIST TRANSAKSI
                    if (filteredList.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Belum ada data transaksi."),
                      )
                    else
                      ...filteredList.map(
                        (data) =>
                            _buildTransactionItem(context, viewModel, data),
                      ),
                  ],
                ),
              );
            },
          ),

          bottomNavigationBar: AppTheme.buildBottomNavigationBar(
            context: context,
            currentIndex: viewModel.currentIndex,
            onTap: (index) => AppTheme.handlePageNavigation(
              context: context,
              index: index,
              currentPageIndex: 2,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 1
                  ? const DataWargaPage()
                  : i == 3
                  ? const Market()
                  : const Riwayat(),
            ),
          ),
        );
      },
    );
  }

  // WIDGET HELPERS

  Widget _buildTabButton(
    String title,
    bool isTransaksiTab,
    KeuanganViewModel viewModel,
  ) {
    final bool isActive = viewModel.showTransaksi == isTransaksiTab;

    // Warna berdasarkan jenis tab
    final Color activeColor = isTransaksiTab
        ? AppTheme
              .primaryBlue // Biru untuk Riwayat Transaksi
        : Colors.orange; // Orange untuk Perlu Verifikasi

    return Expanded(
      child: GestureDetector(
        onTap: () => viewModel.setShowTransaksi(isTransaksiTab),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.white : AppTheme.textGrey,
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context,
    KeuanganViewModel viewModel,
    KeuanganModel data,
  ) {
    bool isLunas = data.status == 'lunas';

    return Container(
      margin: const EdgeInsets.only(bottom: 12), // Tambah margin bawah
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(2, 2),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.namaWarga,
                      style: const TextStyle(
                        color: AppTheme.textBlack,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${Formatters.formatDate(data.tanggalBayar)} • ${data.metode}",
                      style: const TextStyle(
                        color: AppTheme.accentBlue,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.formatRupiah(data.nominal),
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Badge Tipe (Bulan)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      data.bulan,
                      style: const TextStyle(
                        color: AppTheme.textBlack,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Baris Status & Action
          Row(
            children: [
              Icon(
                isLunas ? Icons.check_circle : Icons.access_time,
                size: 16,
                color: isLunas ? AppTheme.primaryBlue : Colors.orange,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isLunas ? 'Lunas Terverifikasi' : 'Menunggu Verifikasi',
                  style: TextStyle(
                    color: isLunas ? AppTheme.primaryBlue : Colors.orange,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // TOMBOL ACTION (Hanya muncul jika belum lunas)
              if (!isLunas)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 0,
                    ),
                    minimumSize: const Size(0, 30),
                  ),
                  onPressed: () async {
                    // FUNGSI KONFIRMASI menggunakan ViewModel
                    await viewModel.konfirmasiPembayaran(data.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Pembayaran ${data.namaWarga} dikonfirmasi!",
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Terima",
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
