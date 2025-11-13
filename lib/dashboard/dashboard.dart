import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data warga/data_warga.dart';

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
          padding: const EdgeInsets.only(top: 28, left: 20, right: 20),
          color: AppTheme.primaryBlue,
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Dashboard', style: AppTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('RT 03 / RW 05', style: AppTheme.subtitleSmall),
                  ],
                ),
                AppTheme.buildCircleAvatar(
                  icon: Icons.person,
                  size: AppTheme.iconSizeSmall,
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) async {
          // Navigate to DataWarga when the 'Warga' tab is tapped.
          if (index == 1) {
            // push the data page (clean)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DataWargaPage()),
            );
          }
          setState(() => _currentIndex = index);
        },
        selectedItemColor: AppTheme.primaryBlue,
        unselectedItemColor: AppTheme.accentBlue,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Warga'),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Keuangan',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Market'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notif',
          ),
        ],
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
