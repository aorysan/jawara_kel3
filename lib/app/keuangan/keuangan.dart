import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Opsional: Jika error, hapus import ini dan pakai format manual di bawah
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';

// IMPORT BACKEND
import '../../services/keuangan_service.dart';
import '../../models/keuangan_model.dart';

class Keuangan extends StatefulWidget {
  const Keuangan({super.key});

  @override
  State<Keuangan> createState() => _KeuanganState();
}

class _KeuanganState extends State<Keuangan> {
  bool showTransaksi = true; // true = Tab Transaksi, false = Tab Tunggakan
  int _currentIndex = 2;

  // PANGGIL SERVICE
  final KeuanganService _keuanganService = KeuanganService();

  // Helper Format Rupiah Sederhana (Tanpa library intl jika ribet install)
  String formatRupiah(int number) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  // Helper Format Tanggal
  String formatDate(DateTime date) {
    return "${date.day}-${date.month}-${date.year}";
  }

  // FUNGSI 1: INPUT PEMBAYARAN MANUAL (Dialog)
  void _showInputBayarDialog() {
    final namaController = TextEditingController();
    final nominalController = TextEditingController();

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
                      await _keuanganService.bayarIuran(
                        wargaId: "manual_input", // ID dummy sementara
                        namaWarga: namaController.text,
                        bulan: selectedBulan,
                        nominal: int.parse(nominalController.text),
                        metode:
                            "tunai", // Default tunai karena manual input admin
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppTheme.buildTitleBar(title: 'Keuangan'),

      // STREAM BUILDER UTAMA
      body: StreamBuilder<List<KeuanganModel>>(
        stream: _keuanganService.getTransaksiList(),
        builder: (context, snapshot) {
          // Handle Loading

          // Ambil Data
          final List<KeuanganModel> allData = snapshot.data ?? [];

          // LOGIKA TAB:
          // Tab Transaksi = Tampilkan Semua yang Lunas
          // Tab Tunggakan = Tampilkan yang statusnya 'pending'
          final List<KeuanganModel> filteredList = showTransaksi
              ? allData // Tampilkan semua history di tab Transaksi
              : allData
                    .where((item) => item.status == 'pending')
                    .toList(); // Hanya pending di tab Tunggakan

          // HITUNG STATISTIK (Pemasukan)
          // Hitung total nominal yang statusnya 'lunas'
          int totalPemasukan = allData
              .where((item) => item.status == 'lunas')
              .fold(0, (sum, item) => sum + item.nominal);

          // Hitung total tunggakan (pending)
          int totalTunggakan = allData
              .where((item) => item.status == 'pending')
              .fold(0, (sum, item) => sum + item.nominal);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Summary Cards (Dinamis)
                Row(
                  children: [
                    Expanded(
                      child: AppTheme.buildStatCard(
                        'Pemasukan',
                        formatRupiah(totalPemasukan), // Data Realtime
                        'Total Lunas',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTheme.buildStatCard(
                        'Pending',
                        formatRupiah(totalTunggakan), // Data Realtime
                        '${allData.where((i) => i.status == 'pending').length} antrian',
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
                    color: AppTheme.cardWhite,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _buildTabButton('Riwayat Transaksi', true),
                      _buildTabButton('Perlu Verifikasi', false),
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
                  ...filteredList.map((data) => _buildTransactionItem(data)),
              ],
            ),
          );
        },
      ),

      bottomNavigationBar: AppTheme.buildBottomNavigationBar(
        context: context,
        currentIndex: _currentIndex,
        onTap: (index) => AppTheme.handlePageNavigation(
          context: context,
          index: index,
          currentPageIndex: 2,
          setIndex: (i) => setState(() => _currentIndex = i),
          getPage: (i) => i == 1
              ? const DataWargaPage()
              : i == 3
              ? const Market()
              : const Riwayat(),
        ),
      ),
    );
  }

  // WIDGET HELPERS

  Widget _buildTabButton(String title, bool isTransaksiTab) {
    final bool isActive = showTransaksi == isTransaksiTab;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => showTransaksi = isTransaksiTab),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.cardWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: isActive
                ? Border.all(color: Colors.transparent, width: 2)
                : null,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.primaryBlue,
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionItem(KeuanganModel data) {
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
                      "${formatDate(data.tanggalBayar)} • ${data.metode}",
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
                    formatRupiah(data.nominal),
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
                    // FUNGSI KONFIRMASI (Update Status)
                    await _keuanganService.konfirmasiPembayaran(data.id);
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
