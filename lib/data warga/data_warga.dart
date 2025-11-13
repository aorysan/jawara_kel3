import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DataWargaPage extends StatefulWidget {
  const DataWargaPage({super.key});

  @override
  State<DataWargaPage> createState() => _DataWargaPageState();
}

class _DataWargaPageState extends State<DataWargaPage> {
  int _currentIndex = 1; // Set ke 1 karena ini halaman Warga
  final TextEditingController _searchController = TextEditingController();

  Widget _buildWargaCard({
    required String nama,
    required String alamat,
    required String status,
    Color? statusColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMedium),
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          // Avatar
          AppTheme.buildCircleAvatar(
            icon: Icons.person,
            size: 50,
          ),
          const SizedBox(width: AppTheme.spacingMedium),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(alamat, style: AppTheme.bodyText),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: TextStyle(
                    color: statusColor ?? AppTheme.accentBlue,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          // Arrow
          const Icon(Icons.chevron_right, color: AppTheme.accentBlue, size: 28),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
                    Text('Data Warga', style: AppTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Kelola data penduduk RT/RW',
                      style: AppTheme.subtitleSmall,
                    ),
                  ],
                ),
                AppTheme.buildCircleAvatar(
                  icon: Icons.add,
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
            // Search Bar
            TextField(
              controller: _searchController,
              decoration: AppTheme.textFieldDecoration(
                hintText: 'Cari warga...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.accentBlue),
              ).copyWith(
                hintStyle: const TextStyle(color: AppTheme.accentBlue),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.7),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.accentBlue, width: 1.7),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Stat cards - responsive using Wrap
            Wrap(
              spacing: AppTheme.spacingMedium,
              runSpacing: AppTheme.spacingMedium,
              children: [
                AppTheme.buildStatCard(title: 'Total Warga', value: '180'),
                AppTheme.buildStatCard(title: 'Kepala Keluarga', value: '65'),
                AppTheme.buildStatCard(title: 'Laki-laki', value: '92'),
                AppTheme.buildStatCard(title: 'Perempuan', value: '88'),
              ],
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Filter Section
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.cardDecoration(),
              child: Row(
                children: [
                  Text(
                    'Filter:',
                    style: AppTheme.bodyText.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: AppTheme.spacingMedium),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('Semua'),
                          const SizedBox(width: AppTheme.spacingSmall),
                          _buildFilterChip('Aktif Bayar'),
                          const SizedBox(width: AppTheme.spacingSmall),
                          _buildFilterChip('Tunggakan'),
                          const SizedBox(width: AppTheme.spacingSmall),
                          _buildFilterChip('Kepala Keluarga'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Section Title
            Text(
              'Daftar Warga',
              style: AppTheme.statTitle(AppTheme.primaryBlue).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMedium),

            // List Warga
            _buildWargaCard(
              nama: 'Budi Santoso',
              alamat: 'Blok A No. 12',
              status: 'Aktif Bayar • Kepala Keluarga',
              statusColor: Colors.green,
            ),
            _buildWargaCard(
              nama: 'Siti Aminah',
              alamat: 'Blok A No. 15',
              status: 'Aktif Bayar',
              statusColor: Colors.green,
            ),
            _buildWargaCard(
              nama: 'Ahmad Rizki',
              alamat: 'Blok B No. 3',
              status: 'Tunggakan 2 Bulan',
              statusColor: Colors.red,
            ),
            _buildWargaCard(
              nama: 'Dewi Lestari',
              alamat: 'Blok B No. 7',
              status: 'Aktif Bayar • Kepala Keluarga',
              statusColor: Colors.green,
            ),
            _buildWargaCard(
              nama: 'Eko Prasetyo',
              alamat: 'Blok C No. 21',
              status: 'Aktif Bayar',
              statusColor: Colors.green,
            ),
            _buildWargaCard(
              nama: 'Fitri Handayani',
              alamat: 'Blok C No. 25',
              status: 'Belum Bayar Bulan Ini',
              statusColor: Colors.orange,
            ),
            _buildWargaCard(
              nama: 'Gunawan Wijaya',
              alamat: 'Blok D No. 8',
              status: 'Aktif Bayar • Kepala Keluarga',
              statusColor: Colors.green,
            ),
            _buildWargaCard(
              nama: 'Hani Putri',
              alamat: 'Blok D No. 14',
              status: 'Aktif Bayar',
              statusColor: Colors.green,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 0) {
            // Kembali ke Dashboard
            Navigator.pop(context);
          } else {
            setState(() => _currentIndex = index);
          }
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

  Widget _buildFilterChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentBlue, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(color: AppTheme.primaryBlue, fontSize: 13),
      ),
    );
  }
}
