import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          color: AppTheme.primaryBlue,
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [Text('Dashboard', style: AppTheme.titleMedium)],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  child: AppTheme.buildCircleAvatar(
                    icon: Icons.person,
                    size: AppTheme.iconSizeSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.paddingHorizontal,
          vertical: AppTheme.paddingVertical,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Stat cards - responsive using Wrap
            Wrap(
              spacing: AppTheme.spacingMedium,
              runSpacing: AppTheme.spacingMedium,
              alignment: WrapAlignment.center,
              children: [
                AppTheme.buildStatCard(title: 'Warga', value: '180'),
                AppTheme.buildStatCard(
                  title: 'Iuran (Bulan ini)',
                  value: 'Rp 4.9jt',
                ),
                AppTheme.buildStatCard(title: 'Produk', value: '45'),
                AppTheme.buildStatCard(title: 'Tunggakan', value: '12'),
              ],
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Chart placeholder
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tren Pembayaran Iuran',
                    style: AppTheme.statTitle(
                      AppTheme.primaryBlue,
                    ).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppTheme.spacingMedium),
                  Container(
                    height: 200,
                    width: double.infinity,
                    color: const Color(0xFFF6F6F8),
                    alignment: Alignment.center,
                    child: Text(
                      'Chart placeholder',
                      style: AppTheme.statTitle(AppTheme.accentBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Status Pembayaran
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status Pembayaran Warga',
                    style: AppTheme.statTitle(
                      AppTheme.primaryBlue,
                    ).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppTheme.spacingMedium),
                  const Text('Aktif Bayar: 145', style: AppTheme.bodyText),
                  const SizedBox(height: 6),
                  Text(
                    'Belum Bayar: 23',
                    style: AppTheme.statTitle(AppTheme.accentBlue),
                  ),
                  const SizedBox(height: 6),
                  const Text('Terlambat: 12', style: AppTheme.bodyText),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Alerts & Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Peringatan & Info',
                    style: AppTheme.statTitle(
                      AppTheme.primaryBlue,
                    ).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppTheme.spacingMedium),
                  const Text(
                    '12 warga memiliki tunggakan iuran',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  const Text(
                    '5 produk baru ditambahkan di marketplace',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  Text(
                    'Terakhir diperbarui: Hari ini',
                    style: AppTheme.statTitle(AppTheme.accentBlue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: AppTheme.buildBottomNavigationBar(
        context: context,
        currentIndex: _currentIndex,
        onTap: (index) => AppTheme.handleDashboardNavigation(
          context: context,
          index: index,
          setIndex: (i) => setState(() => _currentIndex = i),
          getPage: (i) => i == 1
              ? const DataWargaPage()
              : i == 2
              ? const Keuangan()
              : const Market(),
        ),
      ),
    );
  }
}
