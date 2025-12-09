import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import '../../auth_gate.dart';
import '../../view_models/dashboard_viewmodel.dart';
import '../../utils/formatters.dart';
import '../../models/dashboard_model.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _DashboardState();
}

class _DashboardState extends State<AdminDashboard> {
  // --- TAMBAHKAN INITSTATE DI SINI ---
  @override
  void initState() {
    super.initState();
    // Panggil refresh profil setiap kali Dashboard dibuka
    // Gunakan addPostFrameCallback agar aman
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardViewModel>().loadUserProfile();
    });
  }
  // -----------------------------------

  Future<void> _handleLogout() async {
    // Panggil logout dari ViewModel agar data dibersihkan
    final viewModel = context.read<DashboardViewModel>();
    await viewModel.logout();

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardViewModel>(
      builder: (context, viewModel, child) {
        // Logic ambil nama user dari ViewModel
        final String welcomeName = viewModel.userName.isNotEmpty
            ? viewModel.userName
            : 'User';

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,

          // --- 1. APP BAR (KONSISTEN DENGAN KEUANGAN) ---
          // Menggunakan buildTitleBar agar ukuran icon profil sama persis
          appBar: AppTheme.buildTitleBar(
            title: 'Dashboard',
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),

          // --- 2. BODY ---
          body: StreamBuilder<DashboardModel>(
            stream: viewModel.dashboardStats,
            builder: (context, snapshot) {
              final DashboardModel data =
                  snapshot.data ?? DashboardModel.empty();
              final bool isLoading =
                  snapshot.connectionState == ConnectionState.waiting;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.paddingHorizontal,
                  vertical: AppTheme.paddingVertical,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isLoading) const LinearProgressIndicator(minHeight: 2),

                    // --- WELCOME CARD ---
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryBlue, Color(0xFF4A90E2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Selamat Datang,",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  welcomeName, // Nama User
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "Role: ${viewModel.userRole.toUpperCase()}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Icon Hiasan
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.analytics_outlined,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // -----------------------------

                    // ROW 1: STAT CARDS
                    Row(
                      children: [
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Warga',
                            '${data.totalWarga}',
                            'Total warga terdata',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Iuran Masuk',
                            Formatters.formatCompactRupiah(data.totalPemasukan),
                            'Total Lunas',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingMedium),

                    // ROW 2: STAT CARDS
                    Row(
                      children: [
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Produk',
                            '${data.totalProduk}',
                            'Marketplace',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Pending',
                            Formatters.formatCompactRupiah(data.totalTunggakan),
                            '${data.wargaNunggak} Transaksi',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.paddingVertical),

                    // CHART PLACEHOLDER
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppTheme.cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Statistik Keuangan',
                            style: AppTheme.statTitle(
                              AppTheme.primaryBlue,
                            ).copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: AppTheme.spacingMedium),
                          Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F6F8),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.bar_chart,
                                  size: 40,
                                  color: AppTheme.accentBlue,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Realisasi Pemasukan: ${(data.totalPemasukan / (data.totalPemasukan + data.totalTunggakan + 1) * 100).toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    color: AppTheme.textGrey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  "(Grafik Placeholder)",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.paddingVertical),

                    // STATUS PEMBAYARAN
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppTheme.cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status Transaksi Iuran',
                            style: AppTheme.statTitle(
                              AppTheme.primaryBlue,
                            ).copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: AppTheme.spacingMedium),
                          _buildStatusRow(
                            'Lunas / Terverifikasi',
                            '${data.wargaAktif}',
                            Colors.green,
                            viewModel,
                          ),
                          const SizedBox(height: 8),
                          _buildStatusRow(
                            'Pending / Menunggu',
                            '${data.wargaNunggak}',
                            Colors.orange,
                            viewModel,
                          ),
                          const SizedBox(height: 8),
                          _buildStatusRow(
                            'Ditolak / Gagal',
                            '0',
                            Colors.red,
                            viewModel,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.paddingVertical),

                    // ALERTS & INFO
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppTheme.cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ringkasan Cepat',
                            style: AppTheme.statTitle(
                              AppTheme.primaryBlue,
                            ).copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: AppTheme.spacingMedium),
                          if (data.wargaNunggak > 0)
                            _buildAlertItem(
                              Icons.warning_amber,
                              '${data.wargaNunggak} pembayaran menunggu verifikasi admin.',
                              Colors.orange,
                              viewModel,
                            )
                          else
                            _buildAlertItem(
                              Icons.check_circle_outline,
                              'Semua pembayaran telah diverifikasi.',
                              Colors.green,
                              viewModel,
                            ),

                          const SizedBox(height: 8),
                          _buildAlertItem(
                            Icons.shopping_bag_outlined,
                            '${data.totalProduk} produk aktif di marketplace.',
                            AppTheme.primaryBlue,
                            viewModel,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
          ),

          bottomNavigationBar: AppTheme.buildBottomNavigationBar(
            context: context,
            currentIndex: viewModel.currentIndex,
            onTap: (index) => AppTheme.handleDashboardNavigation(
              context: context,
              index: index,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 1
                  ? const DataWargaPage()
                  : i == 2
                  ? const Keuangan()
                  : i == 3
                  ? const Market()
                  : const Riwayat(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(
    String label,
    String count,
    Color color,
    DashboardViewModel viewModel,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.bodyText),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            count,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildAlertItem(
    IconData icon,
    String text,
    Color color,
    DashboardViewModel viewModel,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    );
  }
}
