import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import 'detail_warga.dart';

// IMPORT BACKEND
import '../../services/warga_service.dart';
import '../../models/warga_model.dart';

class DataWargaPage extends StatefulWidget {
  const DataWargaPage({super.key});

  @override
  State<DataWargaPage> createState() => _DataWargaPageState();
}

class _DataWargaPageState extends State<DataWargaPage> {
  int _currentIndex = 1;
  final TextEditingController _searchController = TextEditingController();

  // PANGGIL SERVICE BACKEND
  final WargaService _wargaService = WargaService();

  String _selectedFilter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // FUNGSI TAMBAH WARGA (Pop-up Dialog)
  void _showAddWargaDialog() {
    final namaController = TextEditingController();
    final nikController = TextEditingController();
    final alamatController = TextEditingController();
    final rtController = TextEditingController();
    final rwController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Warga Baru"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: "Nama Lengkap"),
              ),
              TextField(
                controller: nikController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "NIK"),
              ),
              TextField(
                controller: alamatController,
                decoration: const InputDecoration(labelText: "Alamat"),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: rtController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "RT"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: rwController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "RW"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (namaController.text.isNotEmpty) {
                // PANGGIL SERVICE CREATE
                await _wargaService.tambahWarga(
                  nama: namaController.text,
                  nik: nikController.text,
                  alamat: alamatController.text,
                  rt: rtController.text,
                  rw: rwController.text,
                );
                Navigator.pop(context); // Tutup dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Warga berhasil ditambahkan!")),
                );
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppTheme.buildTitleBar(title: 'Data Warga'),

      // STREAM BUILDER: Mendengarkan data dari Firebase secara Live
      body: StreamBuilder<List<WargaModel>>(
        stream: _wargaService.getWargaList(),
        builder: (context, snapshot) {
          // 1. Handle Loading & Error
          if (snapshot.hasError) {
            return Center(child: Text("Terjadi Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Ambil Data dari Snapshot
          final List<WargaModel> allWarga = snapshot.data ?? [];

          // 3. LOGIKA FILTER (Sekarang pakai data asli)
          List<WargaModel> filteredWarga = allWarga.where((warga) {
            // Filter Search (Nama)
            if (_searchController.text.isNotEmpty) {
              if (!warga.nama.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              )) {
                return false;
              }
            }

            // Filter Chips (Simulasi Logic karena backend belum nyimpan status)
            // Kita anggap semua "Aktif Bayar" dulu agar UI tidak kosong
            if (_selectedFilter == 'Semua') return true;
            if (_selectedFilter == 'Aktif Bayar') return true;
            // if (_selectedFilter == 'Kepala Keluarga') return warga.isKepalaKeluarga; // Nanti dikembangkan

            return true;
          }).toList();

          // 4. Hitung Statistik Realtime
          final totalWarga = allWarga.length.toString();
          // Simulasi gender (karena belum ada field gender di model backend sederhana kita)
          final totalLaki = (allWarga.length / 2).floor().toString();
          final totalPerempuan = (allWarga.length / 2).ceil().toString();

          return SingleChildScrollView(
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
                  onChanged: (value) =>
                      setState(() {}), // Trigger rebuild saat ngetik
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

                // Stat cards (Dinamis)
                Row(
                  children: [
                    Expanded(
                      child: AppTheme.buildStatCard(
                        'Total Warga',
                        totalWarga,
                        'Jumlah warga',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTheme.buildStatCard(
                        'Kepala Keluarga',
                        totalWarga,
                        'Jumlah KK',
                      ),
                    ), // Sementara sama
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMedium),
                Row(
                  children: [
                    Expanded(
                      child: AppTheme.buildStatCard(
                        'Laki-laki',
                        totalLaki,
                        'Warga Laki-laki',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTheme.buildStatCard(
                        'Perempuan',
                        totalPerempuan,
                        'Warga Perempuan',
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
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.paddingVertical),

                // Judul List
                Text(
                  'Daftar Warga (${filteredWarga.length})',
                  style: AppTheme.statTitle(
                    AppTheme.primaryBlue,
                  ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppTheme.spacingMedium),

                // LIST WARGA (Hasil Render)
                if (filteredWarga.isEmpty)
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
                  ...filteredWarga.map((warga) => _buildWargaCard(warga)),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),

      // FAB untuk Tambah Data
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddWargaDialog, // Panggil fungsi dialog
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

  // WIDGET PENDUKUNG
  Widget _buildFilterChip(String label) {
    final bool isActive = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryBlue : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppTheme.primaryBlue : AppTheme.accentBlue,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : AppTheme.primaryBlue,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildWargaCard(WargaModel data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailWargaPage(
              nama: data.nama,
              alamat: "${data.alamat} (RT ${data.rt}/RW ${data.rw})",
              status: "Aktif Bayar", // Default sementara
              statusColor: Colors.green,
              nik: data.nik,
              pekerjaan: "Warga", // Default sementara
              noHp: "-",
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
            // Menggunakan Foto URL dari Model (Avatar Generator)
            CircleAvatar(
              radius: 25,
              backgroundImage: NetworkImage(data.fotoUrl),
              backgroundColor: Colors.grey[200],
            ),
            const SizedBox(width: AppTheme.spacingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.nama,
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${data.alamat}, RT ${data.rt}",
                    style: AppTheme.bodyText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Badge Status Dummy
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "Aktif",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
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
}
