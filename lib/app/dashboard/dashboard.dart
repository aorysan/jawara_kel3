import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import '../../auth_gate.dart';
import '../../view_models/dashboard_viewmodel.dart';
import '../../utils/formatters.dart';
import '../../models/dashboard_model.dart';
import '../../utils/auth_helper.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _DashboardState();
}

class _DashboardState extends State<AdminDashboard> {
  Future<void> _handleLogout() async {
    AuthHelper.clearCache();
    await FirebaseAuth.instance.signOut();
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
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(
            title: 'Dashboard',
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),

          // APP BAR CUSTOM
          // appBar: PreferredSize(
          //   preferredSize: const Size.fromHeight(100),
          //   child: Container(
          //     color: AppTheme.primaryBlue,
          //     child: SafeArea(
          //       bottom: false,
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: [
          //           Container(
          //             padding: const EdgeInsets.all(15),
          //             child: Column(
          //               crossAxisAlignment: CrossAxisAlignment.start,
          //               mainAxisSize: MainAxisSize.min,
          //               children: [
          //                 Text('Dashboard', style: AppTheme.titleMedium),
          //               ],
          //             ),
          //           ),
          //           // Avatar dengan Menu Logout
          //           GestureDetector(
          //             onTap: () {
          //               // Tampilkan dialog logout
          //               showDialog(
          //                 context: context,
          //                 builder: (c) => AlertDialog(
          //                   title: const Text("Logout"),
          //                   content: const Text("Yakin ingin keluar akun?"),
          //                   actions: [
          //                     TextButton(
          //                       onPressed: () => Navigator.pop(c),
          //                       child: const Text("Batal"),
          //                     ),
          //                     TextButton(
          //                       onPressed: () {
          //                         Navigator.pop(c);
          //                         _handleLogout(viewModel);
          //                       },
          //                       child: const Text(
          //                         "Keluar",
          //                         style: TextStyle(color: Colors.red),
          //                       ),
          //                     ),
          //                   ],
          //                 ),
          //               );
          //             },
          //             child: Container(
          //               padding: const EdgeInsets.all(15),
          //               child: AppTheme.buildCircleAvatar(
          //                 icon: Icons.person,
          //                 size: AppTheme.iconSizeSmall,
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),

          // BODY DENGAN STREAM BUILDER
          body: StreamBuilder<DashboardModel>(
            stream: viewModel.dashboardStats,
            builder: (context, snapshot) {
              // Gunakan data default jika loading/error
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
                    // LOADING INDICATOR (Kecil di atas jika sedang sync)
                    if (isLoading) const LinearProgressIndicator(minHeight: 2),

                    const SizedBox(height: 10),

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

                    // CHART PLACEHOLDER (Kita biarkan statis tapi angkanya dinamis)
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

                    // STATUS PEMBAYARAN (Dinamis)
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
            color: color.withValues(alpha: 0.1),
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
