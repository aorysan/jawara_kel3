import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import 'detail_warga.dart';

class DataWargaPage extends StatefulWidget {
  const DataWargaPage({super.key});

  @override
  State<DataWargaPage> createState() => _DataWargaPageState();
}

class _DataWargaPageState extends State<DataWargaPage> {
  int _currentIndex = 1;
  final TextEditingController _searchController = TextEditingController();

  // 1. Variabel untuk menyimpan filter yang sedang dipilih
  String _selectedFilter = 'Semua';

  // Data Dummy
  final List<Map<String, dynamic>> listWarga = [
    {
      'nama': 'Budi Santoso',
      'alamat': 'Blok A No. 12',
      'status': 'Aktif Bayar • KK',
      'color': Colors.green,
      'nik': '35781200010001',
      'pekerjaan': 'PNS',
      'hp': '081234567890',
    },
    {
      'nama': 'Siti Aminah',
      'alamat': 'Blok A No. 15',
      'status': 'Aktif Bayar',
      'color': Colors.green,
      'nik': '35781200010002',
      'pekerjaan': 'Ibu Rumah Tangga',
      'hp': '081234567891',
    },
    {
      'nama': 'Ahmad Rizki',
      'alamat': 'Blok B No. 3',
      'status': 'Tunggakan 2 Bulan',
      'color': Colors.red,
      'nik': '35781200010003',
      'pekerjaan': 'Wiraswasta',
      'hp': '081234567892',
    },
    {
      'nama': 'Fitri Handayani',
      'alamat': 'Blok C No. 25',
      'status': 'Belum Bayar',
      'color': Colors.orange,
      'nik': '35781200010004',
      'pekerjaan': 'Guru',
      'hp': '081234567893',
    },
    {
      'nama': 'Gunawan Wijaya',
      'alamat': 'Blok D No. 8',
      'status': 'Aktif Bayar • KK',
      'color': Colors.green,
      'nik': '35781200010005',
      'pekerjaan': 'Dokter',
      'hp': '081234567894',
    },
  ];

  // 2. LOGIKA FILTER: Ini fungsi pintar untuk memilah data
  List<Map<String, dynamic>> get _filteredWarga {
    // Jika cari text tidak kosong, filter berdasarkan nama dulu
    if (_searchController.text.isNotEmpty) {
      return listWarga
          .where(
            (warga) => warga['nama'].toString().toLowerCase().contains(
              _searchController.text.toLowerCase(),
            ),
          )
          .toList();
    }

    // Kalau filter "Semua", kembalikan semua data
    if (_selectedFilter == 'Semua') {
      return listWarga;
    }

    // Kalau filter "Aktif Bayar", cari yang statusnya mengandung kata "Aktif"
    if (_selectedFilter == 'Aktif Bayar') {
      return listWarga
          .where((warga) => warga['status'].toString().contains('Aktif'))
          .toList();
    }

    // Kalau filter "Tunggakan", cari yang Merah (Tunggakan) atau Oranye (Belum Bayar)
    if (_selectedFilter == 'Tunggakan') {
      return listWarga
          .where(
            (warga) =>
                warga['status'].toString().contains('Tunggakan') ||
                warga['status'].toString().contains('Belum Bayar'),
          )
          .toList();
    }

    // Kalau filter "Kepala Keluarga", cari yang statusnya ada "KK"
    if (_selectedFilter == 'Kepala Keluarga') {
      return listWarga
          .where((warga) => warga['status'].toString().contains('KK'))
          .toList();
    }

    return listWarga;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildWargaCard(Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailWargaPage(
              nama: data['nama'],
              alamat: data['alamat'],
              status: data['status'],
              statusColor: data['color'],
              nik: data['nik'],
              pekerjaan: data['pekerjaan'],
              noHp: data['hp'],
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spacingMedium),
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.cardDecoration(),
        child: Row(
          children: [
            AppTheme.buildCircleAvatar(icon: Icons.person, size: 50),
            const SizedBox(width: AppTheme.spacingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['nama'],
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(data['alamat'], style: AppTheme.bodyText),
                  const SizedBox(height: 4),
                  Text(
                    data['status'],
                    style: TextStyle(
                      color: data['color'],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.accentBlue,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  // 3. UPDATE TOMBOL FILTER: Sekarang pakai GestureDetector dan setState
  Widget _buildFilterChip(String label) {
    final bool isActive = _selectedFilter == label;

    return GestureDetector(
      onTap: () {
        // Saat diklik, ubah variabel _selectedFilter dan refresh tampilan
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          // Warna background berubah kalau aktif
          color: isActive ? AppTheme.primaryBlue : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppTheme.primaryBlue : AppTheme.accentBlue,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            // Warna teks berubah kalau aktif
            color: isActive ? Colors.white : AppTheme.primaryBlue,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Kita panggil logika filter di sini
    final displayedWarga = _filteredWarga;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppTheme.buildTitleBar(title: 'Data Warga'),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.paddingHorizontal,
          vertical: AppTheme.paddingVertical,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Bar dengan fungsi pencarian realtime
            TextField(
              controller: _searchController,
              onChanged: (value) {
                // Tiap ngetik, refresh tampilan biar filter jalan
                setState(() {});
              },
              decoration:
                  AppTheme.textFieldDecoration(
                    hintText: 'Cari warga...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppTheme.accentBlue,
                    ),
                  ).copyWith(
                    hintStyle: const TextStyle(color: AppTheme.accentBlue),
                  ),
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Stat cards
            Row(
              children: [
                Expanded(
                  child: AppTheme.buildStatCard(
                    'Total Warga',
                    '180',
                    'Jumlah keseluruhan warga',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppTheme.buildStatCard(
                    'Kepala Keluarga',
                    '65',
                    'Jumlah kepala keluarga',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            Row(
              children: [
                Expanded(
                  child: AppTheme.buildStatCard(
                    'Laki-laki',
                    '92',
                    'Jumlah warga laki-laki',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppTheme.buildStatCard(
                    'Perempuan',
                    '88',
                    'Jumlah warga perempuan',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Filter Section
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter Cepat:',
                    style: AppTheme.bodyText.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Semua'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Aktif Bayar'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Tunggakan'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Kepala Keluarga'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.paddingVertical),

            // Judul Section (Jumlahnya dinamis sesuai filter)
            Text(
              'Daftar Warga (${displayedWarga.length})',
              style: AppTheme.statTitle(
                AppTheme.primaryBlue,
              ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppTheme.spacingMedium),

            // 4. LIST WARGA DINAMIS
            // Kalau hasil filter kosong, tampilkan pesan "Tidak ditemukan"
            if (displayedWarga.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    'Data tidak ditemukan',
                    style: TextStyle(color: AppTheme.textGrey),
                  ),
                ),
              )
            else
              // Kalau ada, tampilkan datanya
              ...displayedWarga.map((warga) => _buildWargaCard(warga)),

            const SizedBox(height: 32),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fitur Tambah Warga akan segera hadir!'),
            ),
          );
        },
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      bottomNavigationBar: AppTheme.buildBottomNavigationBar(
        context: context,
        currentIndex: _currentIndex,
        onTap: (index) => AppTheme.handlePageNavigation(
          context: context,
          index: index,
          currentPageIndex: 1,
          setIndex: (i) => setState(() => _currentIndex = i),
          getPage: (i) => i == 2
              ? const Keuangan()
              : i == 3
              ? const Market()
              : const Riwayat(),
        ),
      ),
    );
  }
}
