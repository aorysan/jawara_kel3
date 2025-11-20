import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';

class Riwayat extends StatefulWidget {
  const Riwayat({super.key});

  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  int _currentIndex = 4;
  String _selectedFilter = 'Semua';

  final List<String> categories = ['Semua', 'Keuangan', 'Warga', 'Market'];

  List<Map<String, dynamic>> get _filteredRiwayat {
    final riwayatList = [
      {
        'judul': 'Pembayaran Iuran Diterima',
        'detail': 'Budi Santoso membayar iuran bulan November',
        'tanggal': '2025-11-20 14:30',
        'kategori': 'Keuangan',
        'icon': Icons.payment,
        'color': AppTheme.primaryBlue,
      },
      {
        'judul': 'Warga Baru Ditambahkan',
        'detail': 'Siti Aminah telah ditambahkan ke data warga',
        'tanggal': '2025-11-20 10:15',
        'kategori': 'Warga',
        'icon': Icons.person_add,
        'color': Colors.green,
      },
      {
        'judul': 'Produk Marketplace Terjual',
        'detail': 'Nasi Goreng Spesial (5 porsi) - Bu Siti',
        'tanggal': '2025-11-19 18:45',
        'kategori': 'Market',
        'icon': Icons.shopping_cart,
        'color': Colors.orange,
      },
      {
        'judul': 'Verifikasi Bukti Transfer',
        'detail': 'Ahmad Hidayat - Pembayaran diverifikasi',
        'tanggal': '2025-11-19 16:20',
        'kategori': 'Keuangan',
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      {
        'judul': 'Data Warga Diperbarui',
        'detail': 'Fitri Handayani - Nomor telepon diperbarui',
        'tanggal': '2025-11-19 14:00',
        'kategori': 'Warga',
        'icon': Icons.edit,
        'color': AppTheme.accentBlue,
      },
      {
        'judul': 'Produk Baru Ditambahkan',
        'detail': 'Kopi Susu - Warung Pak Budi',
        'tanggal': '2025-11-19 09:30',
        'kategori': 'Market',
        'icon': Icons.add_shopping_cart,
        'color': AppTheme.primaryBlue,
      },
      {
        'judul': 'Tunggakan Terdeteksi',
        'detail': 'Dewi Lestari memiliki tunggakan 2 bulan',
        'tanggal': '2025-11-18 15:10',
        'kategori': 'Keuangan',
        'icon': Icons.warning,
        'color': Colors.red,
      },
      {
        'judul': 'Pembayaran Iuran Diterima',
        'detail': 'Rudi Hartono membayar iuran bulan November',
        'tanggal': '2025-11-18 13:45',
        'kategori': 'Keuangan',
        'icon': Icons.payment,
        'color': AppTheme.primaryBlue,
      },
    ];

    if (_selectedFilter == 'Semua') {
      return riwayatList;
    }
    return riwayatList
        .where((item) => item['kategori'] == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayedRiwayat = _filteredRiwayat;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppTheme.buildTitleBar(title: 'Riwayat Aktivitas'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Filter
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = category == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : AppTheme.cardWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.accentBlue,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected
                                ? AppTheme.cardWhite
                                : AppTheme.primaryBlue,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Riwayat List
            Text(
              'Total: ${displayedRiwayat.length} aktivitas',
              style: AppTheme.bodyText.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.accentBlue,
              ),
            ),
            const SizedBox(height: 12),

            if (displayedRiwayat.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Column(
                    children: [
                      Icon(Icons.history, size: 64, color: AppTheme.accentBlue),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada riwayat',
                        style: TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...displayedRiwayat.map((item) => _buildRiwayatItem(item)),
          ],
        ),
      ),
      bottomNavigationBar: AppTheme.buildBottomNavigationBar(
        context: context,
        currentIndex: _currentIndex,
        onTap: (index) => AppTheme.handlePageNavigation(
          context: context,
          index: index,
          currentPageIndex: 4,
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

  Widget _buildRiwayatItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item['icon'], size: 24, color: item['color']),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['judul'],
                  style: const TextStyle(
                    color: AppTheme.textBlack,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['detail'],
                  style: AppTheme.bodyText.copyWith(color: AppTheme.textGrey),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppTheme.accentBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item['tanggal'],
                      style: TextStyle(
                        color: AppTheme.accentBlue,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['kategori'],
                        style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
