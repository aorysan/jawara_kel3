import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import 'detail_warga.dart';
import '../../view_models/data_warga_viewmodel.dart';
import '../../models/warga_model.dart';

class DataWargaPage extends StatefulWidget {
  const DataWargaPage({super.key});

  @override
  State<DataWargaPage> createState() => _DataWargaPageState();
}

class _DataWargaPageState extends State<DataWargaPage> {
  final TextEditingController _searchController = TextEditingController();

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
    final viewModel = context.read<DataWargaViewModel>();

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
                await viewModel.tambahWarga(
                  nama: namaController.text,
                  nik: nikController.text,
                  alamat: alamatController.text,
                  rt: rtController.text,
                  rw: rwController.text,
                );
                if (!context.mounted) return;
                Navigator.pop(context);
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
    return Consumer<DataWargaViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(title: 'Data Warga'),

          // STREAM BUILDER: Mendengarkan data dari Firebase secara Live
          body: StreamBuilder<List<WargaModel>>(
            stream: viewModel.wargaList,
            builder: (context, snapshot) {
              // 1. Handle Loading & Error
              if (snapshot.hasError) {
                return Center(child: Text("Terjadi Error: ${snapshot.error}"));
              }

              // 2. Ambil Data dari Snapshot
              final List<WargaModel> allWarga = snapshot.data ?? [];

              // 3. LOGIKA FILTER menggunakan ViewModel
              List<WargaModel> filteredWarga = viewModel.filterWargaList(
                allWarga,
                _searchController.text,
              );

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

                    // Stat cards (Dinamis)
                    Row(
                      children: [
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Total Warga',
                            'Jumlah: $totalWarga',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Keluarga',
                            'Jumlah: $totalWarga',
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
                            'Jumlah: $totalLaki',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppTheme.buildStatCard(
                            'Perempuan',
                            'Jumlah: $totalPerempuan',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.paddingVertical),

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.cardWhite,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x1A000000),
                                  offset: Offset(2, 2),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Cari warga...',
                                hintStyle: const TextStyle(
                                  color: AppTheme.accentBlue,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppTheme.accentBlue,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Filter Button
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A000000),
                                offset: Offset(2, 2),
                                blurRadius: 4,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () => _showFilterDialog(viewModel),
                            icon: const Icon(
                              Icons.filter_list,
                              color: Colors.white,
                            ),
                            tooltip: 'Filter',
                          ),
                        ),
                      ],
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
                      ...filteredWarga.map(
                        (warga) => _buildWargaCard(
                          warga,
                          viewModel: viewModel,
                          isExpanded: viewModel.expandedWargaId == warga.id,
                          onTap: () {
                            viewModel.toggleExpandedWarga(warga.id);
                          },
                        ),
                      ),

                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
          ),

          // FAB untuk Tambah Data
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddWargaDialog,
            backgroundColor: AppTheme.primaryBlue,
            child: const Icon(Icons.add, color: Colors.white),
          ),

          bottomNavigationBar: AppTheme.buildBottomNavigationBar(
            context: context,
            currentIndex: viewModel.currentIndex,
            onTap: (index) => AppTheme.handlePageNavigation(
              context: context,
              index: index,
              currentPageIndex: 1,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 2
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

  // FUNGSI SHOW FILTER DIALOG
  void _showFilterDialog(DataWargaViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Data Warga'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterOption(viewModel, 'Semua'),
            _buildFilterOption(viewModel, 'RT 01'),
            _buildFilterOption(viewModel, 'RT 02'),
            _buildFilterOption(viewModel, 'RW 05'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // WIDGET PENDUKUNG
  Widget _buildFilterOption(DataWargaViewModel viewModel, String label) {
    final bool isActive = viewModel.selectedFilter == label;
    return ListTile(
      title: Text(label),
      leading: Radio<String>(
        value: label,
        groupValue: viewModel.selectedFilter,
        onChanged: (value) {
          if (value != null) {
            viewModel.setSelectedFilter(value);
            Navigator.pop(context);
          }
        },
        activeColor: AppTheme.primaryBlue,
      ),
      onTap: () {
        viewModel.setSelectedFilter(label);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildWargaCard(
    WargaModel data, {
    required DataWargaViewModel viewModel,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: AppTheme.spacingMedium),
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.cardDecoration().copyWith(
          border: Border.all(
            color: isExpanded ? AppTheme.primaryBlue : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Row(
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
                        "NIK: ${data.nik}",
                        style: AppTheme.bodyText.copyWith(
                          fontSize: 13,
                          color: AppTheme.textGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${data.alamat}, RT ${data.rt}/RW ${data.rw}",
                        style: AppTheme.bodyText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Badge Status
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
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
                // Chevron icon untuk indikasi expandable
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppTheme.accentBlue,
                    size: 28,
                  ),
                ),
              ],
            ),
            // Animated expandable section untuk tombol
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailWargaPage(
                                nama: data.nama,
                                alamat:
                                    "${data.alamat} (RT ${data.rt}/RW ${data.rw})",
                                status: "Aktif Bayar",
                                statusColor: Colors.green,
                                nik: data.nik,
                                pekerjaan: "Warga",
                                noHp: "-",
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.visibility_rounded, size: 18),
                        label: const Text(
                          "Detail",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryBlue,
                          side: const BorderSide(
                            color: AppTheme.primaryBlue,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Navigate to Edit Warga Page
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Fitur Edit akan segera hadir!"),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text(
                          "Edit",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }
}
