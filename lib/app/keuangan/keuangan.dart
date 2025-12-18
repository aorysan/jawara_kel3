import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import '../../auth_gate.dart';
import 'input_pembayaran.dart';
import 'detail_keuangan.dart';
import 'edit_keuangan.dart';
import '../../view_models/keuangan_viewmodel.dart';
import '../../models/keuangan_model.dart';
import '../../utils/formatters.dart';
import '../../utils/auth_helper.dart';

class Keuangan extends StatefulWidget {
  const Keuangan({super.key});

  @override
  State<Keuangan> createState() => _KeuanganState();
}

class _KeuanganState extends State<Keuangan> {
  String _selectedPeriode = 'Semua';
  late bool _canInputPembayaran;
  bool _isSpeedDialOpen = false;

  @override
  void initState() {
    super.initState();
    // Langsung ambil dari cache (sudah di-load saat login)
    _canInputPembayaran = AuthHelper.canInputPembayaranSync();
  }

  Future<void> _handleLogout() async {
    AuthHelper.clearCache();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _navigateToPemasukan() async {
    setState(() => _isSpeedDialOpen = false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const InputPembayaranPage(jenisPembayaran: 'pemasukan'),
      ),
    );
  }

  Future<void> _navigateToPengeluaran() async {
    setState(() => _isSpeedDialOpen = false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const InputPembayaranPage(jenisPembayaran: 'pengeluaran'),
      ),
    );
  }

  // FUNGSI FILTER PERIODE (Dialog)
  void _showFilterPeriodeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
      ),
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
        setState(() => _selectedPeriode = label);
        Navigator.pop(context);
      },
    );
  }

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
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(
            title: 'Keuangan',
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),

          // STREAM BUILDER UTAMA
          body: StreamBuilder<List<KeuanganModel>>(
            stream: viewModel.transaksiList,
            builder: (context, snapshot) {
              final allData = snapshot.data ?? [];
              final filteredByPeriode = _filterByPeriode(allData);
              final filteredList = viewModel.filterTransaksiList(
                filteredByPeriode,
              );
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
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _showFilterPeriodeDialog,
                            child: AppTheme.buildStatCard(
                              'Kas',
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
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cardWhite,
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

                    if (filteredList.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Belum ada data transaksi."),
                      )
                    else
                      ...filteredList.map(
                        (data) => _buildTransactionItem(
                          context,
                          viewModel,
                          data,
                          isExpanded: viewModel.expandedKeuanganId == data.id,
                          onTap: () =>
                              viewModel.toggleExpandedKeuangan(data.id),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          // FAB untuk Input Pembayaran - hanya tampil jika punya akses
          floatingActionButton: !_canInputPembayaran
              ? null
              : (_isSpeedDialOpen
                    ? SizedBox(
                        height: 250,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            if (_isSpeedDialOpen) ...[
                              Positioned(
                                bottom: 120,
                                right: 0,
                                child: _buildFabOption(
                                  'Pengeluaran',
                                  Icons.arrow_upward,
                                  Colors.red,
                                  _navigateToPengeluaran,
                                ),
                              ),
                              Positioned(
                                bottom: 60,
                                right: 0,
                                child: _buildFabOption(
                                  'Pemasukan',
                                  Icons.arrow_downward,
                                  Colors.green,
                                  _navigateToPemasukan,
                                ),
                              ),
                            ],
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: FloatingActionButton(
                                heroTag: 'main_fab',
                                onPressed: () => setState(
                                  () => _isSpeedDialOpen = !_isSpeedDialOpen,
                                ),
                                backgroundColor: AppTheme.primaryBlue,
                                child: AnimatedRotation(
                                  turns: _isSpeedDialOpen ? 0.125 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    _isSpeedDialOpen ? Icons.close : Icons.add,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : FloatingActionButton(
                        heroTag: 'main_fab',
                        onPressed: () =>
                            setState(() => _isSpeedDialOpen = true),
                        backgroundColor: AppTheme.primaryBlue,
                        child: const Icon(Icons.add, color: Colors.white),
                      )),

          bottomNavigationBar: AppTheme.buildBottomNavigationBar(
            context: context,
            currentIndex: 3,
            onTap: (index) => AppTheme.handlePageNavigation(
              context: context,
              index: index,
              currentPageIndex: 3,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 1
                  ? const DataWargaPage()
                  : i == 2
                  ? const Market()
                  : const Riwayat(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabButton(
    String title,
    bool isTransaksiTab,
    KeuanganViewModel viewModel,
  ) {
    final bool isActive = viewModel.showTransaksi == isTransaksiTab;
    final Color activeColor = isTransaksiTab
        ? AppTheme.primaryBlue
        : Colors.orange;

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
    KeuanganModel data, {
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    bool isLunas = data.status == 'lunas';
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isExpanded ? AppTheme.primaryBlue : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isExpanded
              ? [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    offset: Offset(2, 2),
                    blurRadius: 4,
                  ),
                ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        data.namaWarga,
                        style: const TextStyle(
                          color: AppTheme.textBlack,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      Formatters.formatRupiah(data.nominal),
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppTheme.accentBlue,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Collapsed state keeps clean; status & meta shown only when expanded

            // TOMBOL ACTION (Hanya muncul jika belum lunas dan belum expanded)
            if (!isLunas && _canInputPembayaran && !isExpanded)
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 0,
                    ),
                    minimumSize: const Size(0, 30),
                  ),
                  onPressed: () async {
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
              ),

            // EXPANDED AREA
            if (isExpanded) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              // Meta info shown only when expanded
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: data.jenis == 'pemasukan'
                          ? Colors.green.withValues(alpha: 0.12)
                          : Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: data.jenis == 'pemasukan'
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    child: Text(
                      data.jenis.toUpperCase(),
                      style: TextStyle(
                        color: data.jenis == 'pemasukan'
                            ? Colors.green[800]
                            : Colors.red[800],
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Formatters.formatDate(data.tanggalBayar),
                    style: const TextStyle(
                      color: AppTheme.textGrey,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    data.metode.toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.textGrey,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailKeuanganPage(keuangan: data),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility, size: 18),
                          label: const Text("Detail"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryBlue,
                            side: const BorderSide(color: AppTheme.primaryBlue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      if (_canInputPembayaran) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    EditKeuanganPage(keuangan: data),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text("Edit"),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!isLunas && _canInputPembayaran) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text("Konfirmasi Pembayaran"),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFabOption(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.textBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        FloatingActionButton(
          mini: true,
          backgroundColor: color,
          onPressed: onTap,
          child: Icon(icon, color: Colors.white),
        ),
      ],
    );
  }
}
