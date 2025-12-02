import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../riwayat/riwayat.dart';
import 'detail_warga.dart';
import 'edit_warga.dart';
import 'tambah_warga.dart';
import 'mutasi_keluar.dart';
import '../../auth_gate.dart';
import '../../view_models/data_warga_viewmodel.dart';
import '../../models/warga_model.dart';
import '../../utils/auth_helper.dart';

class DataWargaPage extends StatefulWidget {
  const DataWargaPage({super.key});

  @override
  State<DataWargaPage> createState() => _DataWargaPageState();
}

class _DataWargaPageState extends State<DataWargaPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  bool _isSpeedDialOpen = false;
  bool _canAddWarga = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final canAdd = await AuthHelper.canAddWarga();
    if (mounted) {
      setState(() {
        _canAddWarga = canAdd;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _navigateToMutasiMasuk() async {
    setState(() => _isSpeedDialOpen = false);
    await Future.delayed(Duration.zero);
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TambahWargaPage(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  Future<void> _navigateToMutasiKeluar() async {
    setState(() => _isSpeedDialOpen = false);
    await Future.delayed(Duration.zero);
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MutasiKeluarPage(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataWargaViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(
            title: 'Data Warga',
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),

          body: Column(
            children: [
              // Tab Bar Container
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.cardWhite,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.primaryBlue,
                  indicator: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  padding: const EdgeInsets.all(3),
                  tabs: const [
                    Tab(text: 'Mutasi'),
                    Tab(text: 'Keluarga'),
                  ],
                ),
              ),
              // Tab Bar View
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab Mutasi
                    _buildMutasiTab(viewModel),
                    // Tab Keluarga
                    _buildKeluargaTab(viewModel),
                  ],
                ),
              ),
            ],
          ),

          // FAB dengan SpeedDial Menu - hanya tampil jika bisa tambah warga
          floatingActionButton: !_canAddWarga
              ? null
              : SizedBox(
                  height: 250,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      // Menu Items dengan animasi dari bawah ke atas
                      if (_isSpeedDialOpen) ...[
                        // Mutasi Keluar
                        Positioned(
                          bottom: 120,
                          right: 0,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'Mutasi Keluar',
                                  style: TextStyle(
                                    color: AppTheme.textBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              FloatingActionButton(
                                heroTag: 'mutasi_keluar',
                                mini: true,
                                backgroundColor: Colors.orange,
                                onPressed: _navigateToMutasiKeluar,
                                child: const Icon(
                                  Icons.output_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Mutasi Masuk
                        Positioned(
                          bottom: 60,
                          right: 0,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'Mutasi Masuk',
                                  style: TextStyle(
                                    color: AppTheme.textBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              FloatingActionButton(
                                heroTag: 'mutasi_masuk',
                                mini: true,
                                backgroundColor: Colors.green,
                                onPressed: _navigateToMutasiMasuk,
                                child: const Icon(
                                  Icons.input_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Main FAB - Tetap di posisi bawah kanan
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: FloatingActionButton(
                          heroTag: 'main_fab',
                          onPressed: () {
                            setState(
                              () => _isSpeedDialOpen = !_isSpeedDialOpen,
                            );
                          },
                          backgroundColor: AppTheme.primaryBlue,
                          child: AnimatedRotation(
                            turns: _isSpeedDialOpen ? 0.125 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              _isSpeedDialOpen ? Icons.close : Icons.add,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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

  // TAB MUTASI
  Widget _buildMutasiTab(DataWargaViewModel viewModel) {
    return StreamBuilder<List<WargaModel>>(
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
                      onPressed: () => _showFilterDialog(viewModel, allWarga),
                      icon: const Icon(Icons.filter_list, color: Colors.white),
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
    );
  }

  // TAB KELUARGA
  Widget _buildKeluargaTab(DataWargaViewModel viewModel) {
    return StreamBuilder<List<WargaModel>>(
      stream: viewModel.wargaList,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Terjadi Error: ${snapshot.error}"));
        }

        final List<WargaModel> allWarga = snapshot.data ?? [];

        // Group warga by keluarga (for now, just show all as placeholder)
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.paddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                'Data Keluarga',
                style: AppTheme.statTitle(
                  AppTheme.primaryBlue,
                ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              // Placeholder untuk data keluarga
              Container(
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.cardDecoration(),
                child: Column(
                  children: [
                    Icon(
                      Icons.family_restroom,
                      size: 80,
                      color: AppTheme.accentBlue.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Fitur Data Keluarga',
                      style: AppTheme.statTitle(AppTheme.primaryBlue),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total ${allWarga.length} warga terdaftar',
                      style: AppTheme.bodyText.copyWith(
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Fitur pengelompokan data keluarga akan segera hadir',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyText.copyWith(
                        color: AppTheme.textGrey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // FUNGSI SHOW FILTER DIALOG
  void _showFilterDialog(
    DataWargaViewModel viewModel,
    List<WargaModel> allWarga,
  ) {
    final uniqueRT = viewModel.getUniqueRT(allWarga);
    final uniqueRW = viewModel.getUniqueRW(allWarga);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Data Warga'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFilterOption(viewModel, 'Semua'),
              if (uniqueRT.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 4, left: 16),
                  child: Text(
                    'RT',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentBlue,
                      fontSize: 12,
                    ),
                  ),
                ),
                ...uniqueRT.map(
                  (rt) => _buildFilterOption(viewModel, 'RT $rt'),
                ),
              ],
              if (uniqueRW.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 4, left: 16),
                  child: Text(
                    'RW',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentBlue,
                      fontSize: 12,
                    ),
                  ),
                ),
                ...uniqueRW.map(
                  (rw) => _buildFilterOption(viewModel, 'RW $rw'),
                ),
              ],
            ],
          ),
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
    final isSelected = viewModel.selectedFilter == label;
    return ListTile(
      title: Text(label),
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? AppTheme.primaryBlue : Colors.grey,
      ),
      selected: isSelected,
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
                          color:
                              (data.status == 'aktif'
                                      ? Colors.green
                                      : Colors.red)
                                  .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          data.status == 'aktif' ? "Aktif" : "Tidak Aktif",
                          style: TextStyle(
                            color: data.status == 'aktif'
                                ? Colors.green
                                : Colors.red,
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
                    if (_canAddWarga) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditWargaPage(warga: data),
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
