import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan sudah ada (flutter pub add intl)
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';

// IMPORT BACKEND
import '../../services/riwayat_service.dart';
import '../../models/riwayat_model.dart';

class Riwayat extends StatefulWidget {
  const Riwayat({super.key});

  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  int _currentIndex = 4;
  String _selectedFilter = 'Semua';

  // PANGGIL SERVICE
  final RiwayatService _riwayatService = RiwayatService();

  final List<String> categories = ['Semua', 'Keuangan', 'Warga', 'Market'];

  // Helper Format Tanggal
  String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  // Helper Icon & Warna berdasarkan Kategori
  Map<String, dynamic> getStyle(String kategori, String judul) {
    if (kategori == 'Keuangan') {
      if (judul.contains('Menunggu')) {
        return {'icon': Icons.warning, 'color': Colors.orange};
      }
      return {'icon': Icons.payment, 'color': AppTheme.primaryBlue};
    } else if (kategori == 'Warga') {
      return {'icon': Icons.person_add, 'color': Colors.green};
    } else {
      return {'icon': Icons.shopping_cart, 'color': Colors.purple};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppTheme.buildTitleBar(title: 'Riwayat Aktivitas'),

      // STREAM BUILDER: Mengambil data gabungan
      body: StreamBuilder<List<RiwayatModel>>(
        stream: _riwayatService.getCombinedRiwayat(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<RiwayatModel> allRiwayat = snapshot.data ?? [];

          // FILTERING CLIENT SIDE
          final displayedRiwayat = _selectedFilter == 'Semua'
              ? allRiwayat
              : allRiwayat
                    .where((item) => item.kategori == _selectedFilter)
                    .toList();

          return SingleChildScrollView(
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
                          onTap: () =>
                              setState(() => _selectedFilter = category),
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

                // Header Total
                Text(
                  'Total: ${displayedRiwayat.length} aktivitas',
                  style: AppTheme.bodyText.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.accentBlue,
                  ),
                ),
                const SizedBox(height: 12),

                // LIST DATA
                if (displayedRiwayat.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.history,
                            size: 64,
                            color: AppTheme.accentBlue,
                          ),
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
          );
        },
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

  Widget _buildRiwayatItem(RiwayatModel item) {
    // Dapatkan Style Icon & Warna sesuai kategori
    final style = getStyle(item.kategori, item.judul);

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
            child: Icon(style['icon'], size: 24, color: style['color']),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul,
                  style: const TextStyle(
                    color: AppTheme.textBlack,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style: AppTheme.bodyText.copyWith(color: AppTheme.textGrey),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppTheme.accentBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatDate(item.tanggal),
                      style: const TextStyle(
                        color: AppTheme.accentBlue,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Badge Kategori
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
                        item.kategori,
                        style: const TextStyle(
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
