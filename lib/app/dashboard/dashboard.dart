import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import '../../auth_gate.dart';
import '../../view_models/dashboard_viewmodel.dart';
import '../../utils/formatters.dart';
import '../../models/dashboard_model.dart';
import '../../app/notification/notification_badge_icon.dart';
import '../../app/notification/notification_page.dart';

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
        // Logic ambil nama user dari ViewModel
        final String welcomeName = viewModel.userName.isNotEmpty
            ? viewModel.userName
            : 'User';

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,

          // --- 1. APP BAR (KONSISTEN DENGAN KEUANGAN) ---
          appBar: AppBar(
            title: const Text('Dashboard'),
            backgroundColor: Colors.blueAccent,
            elevation: 0,
            leading: GestureDetector(
              onTap: () {
                AppTheme.showLogoutConfirmation(
                  context: context,
                  onConfirm: _handleLogout,
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.blueAccent),
                ),
              ),
            ),
            actions: [
              NotificationBadgeIcon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationPage()),
                ),
              ),
            ],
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
                            color: AppTheme.primaryBlue.withValues(alpha: 0.3),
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
                                    color: Colors.white.withValues(alpha: 0.2),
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
                              color: Colors.white.withValues(alpha: 0.2),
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

                    // CHART KEUANGAN
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Statistik Keuangan per Bulan',
                            style: AppTheme.statTitle(AppTheme.primaryBlue)
                                .copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 250,
                            child: _buildFinancialChart(data),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildLegendItem('Lunas', Colors.green),
                              _buildLegendItem('Pending', Colors.orange),
                            ],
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
            currentIndex: 0,
            onTap: (index) => AppTheme.handleDashboardNavigation(
              context: context,
              index: index,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 1
                  ? const DataWargaPage()
                  : i == 2
                  ? const Market()
                  : i == 3
                  ? const Keuangan()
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

  Widget _buildFinancialChart(DashboardModel data) {
    // Debug: Print monthlyData
    debugPrint('Chart monthlyData: ${data.monthlyData}');
    debugPrint('Total data entries: ${data.monthlyData.length}');

    // Konversi data per bulan ke spots untuk line chart
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    List<FlSpot> lunasSpots = [];
    List<FlSpot> pendingSpots = [];
    double maxY = 0;

    // Buat spots untuk semua bulan (walaupun data kosong, tetap tampilkan)
    for (int i = 0; i < months.length; i++) {
      final monthData = data.monthlyData[months[i]];
      final lunasValue = (monthData?['lunas'] ?? 0).toDouble();
      final pendingValue = (monthData?['pending'] ?? 0).toDouble();

      lunasSpots.add(FlSpot(i.toDouble(), lunasValue));
      pendingSpots.add(FlSpot(i.toDouble(), pendingValue));

      if (lunasValue > maxY) maxY = lunasValue;
      if (pendingValue > maxY) maxY = pendingValue;
    }

    // Jika tidak ada data sama sekali, set maxY default
    if (maxY == 0) maxY = 100000;

    debugPrint(
      'Lunas spots: ${lunasSpots.length}, Pending spots: ${pendingSpots.length}',
    );
    debugPrint('MaxY: $maxY');

    // LineChart membutuhkan minimal 2 spots
    if (lunasSpots.isEmpty) {
      return const Center(
        child: Text(
          'Sedang memuat data...',
          style: TextStyle(color: AppTheme.textGrey),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY > 0 ? maxY * 1.2 : 100000,
              lineBarsData: [
                // Garis Lunas (hijau)
                LineChartBarData(
                  spots: lunasSpots,
                  isCurved: false, // gunakan garis lurus
                  color: Colors.green,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: Colors.green,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.green.withValues(alpha: 0.1),
                  ),
                ),
                // Garis Pending (oranye)
                LineChartBarData(
                  spots: pendingSpots,
                  isCurved: false, // gunakan garis lurus
                  color: Colors.orange,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: Colors.orange,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.orange.withValues(alpha: 0.1),
                  ),
                ),
              ],
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() < 0 || value.toInt() >= months.length) {
                        return const Text('');
                      }
                      // Tampilkan singkatan bulan
                      const shortMonths = [
                        'Jan',
                        'Feb',
                        'Mar',
                        'Apr',
                        'Mei',
                        'Jun',
                        'Jul',
                        'Agu',
                        'Sep',
                        'Okt',
                        'Nov',
                        'Des',
                      ];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          shortMonths[value.toInt()],
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    interval: maxY > 0 ? maxY / 4 : 25000,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        Formatters.formatCompactRupiah(value.toInt()),
                        style: const TextStyle(fontSize: 9),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY > 0 ? maxY / 4 : 25000,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withValues(alpha: 0.2),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                  left: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                ),
              ),
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final monthIndex = spot.x.toInt();
                      final monthName = months[monthIndex];
                      final isLunas = spot.barIndex == 0;
                      final label = isLunas ? 'Lunas' : 'Pending';

                      return LineTooltipItem(
                        '$monthName\n$label: ${Formatters.formatCompactRupiah(spot.y.toInt())}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Legend
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
