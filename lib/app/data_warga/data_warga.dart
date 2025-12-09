import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jawara_kel3/app/theme/app_theme.dart';
import 'package:jawara_kel3/app/keuangan/keuangan.dart';
import 'package:jawara_kel3/app/market/market.dart';
import 'package:jawara_kel3/app/riwayat/riwayat.dart';
import 'detail_warga.dart';
import 'edit_warga.dart';
import 'tambah_warga.dart';
import 'mutasi_keluar.dart';
import 'package:jawara_kel3/auth_gate.dart';
import 'package:jawara_kel3/view_models/data_warga_viewmodel.dart';
import 'package:jawara_kel3/models/warga_model.dart';
// import 'package:jawara_kel3/utils/auth_helper.dart';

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
  // bool _canAddWarga = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // --- INI KUNCINYA AGAR TOMBOL EDIT MUNCUL/HILANG SESUAI ROLE ---
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataWargaViewModel>().fetchUserRole();
    });
    // -------------------------------------------------------------

    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    // final canAdd = await AuthHelper.canAddWarga();
    if (mounted) {
      setState(() {
        // _canAddWarga = canAdd;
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
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TambahWargaPage()),
    );
  }

  Future<void> _navigateToMutasiKeluar() async {
    setState(() => _isSpeedDialOpen = false);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MutasiKeluarPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataWargaViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,

          // --- UPDATE TITLE BAR (Konsisten dengan Keuangan) ---
          appBar: AppTheme.buildTitleBar(
            title: 'Data Warga',
            // Gunakan avatar tap handler untuk logout
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),

          body: Column(
            children: [
              Container(
                color: AppTheme.primaryBlue,
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  tabs: const [
                    Tab(text: 'Mutasi'),
                    Tab(text: 'Keluarga'),
                  ],
                ),
              ),

              // Content TabView
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMutasiTab(viewModel),
                    _buildKeluargaTab(viewModel),
                  ],
                ),
              ),
            ],
          ),

          floatingActionButton: !viewModel.canManageWarga
              ? null
              : (_isSpeedDialOpen
                    ? SizedBox(
                        height: 250,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            if (_isSpeedDialOpen) ...[
                              Positioned(
                                bottom: 120,
                                right: 0,
                                child: _buildFabOption(
                                  'Mutasi Keluar',
                                  Icons.output_rounded,
                                  Colors.orange,
                                  _navigateToMutasiKeluar,
                                ),
                              ),
                              Positioned(
                                bottom: 60,
                                right: 0,
                                child: _buildFabOption(
                                  'Mutasi Masuk',
                                  Icons.input_rounded,
                                  Colors.green,
                                  _navigateToMutasiMasuk,
                                ),
                              ),
                            ],
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: FloatingActionButton(
                                heroTag: 'main_fab',
                                onPressed: () => setState(
                                  () => _isSpeedDialOpen = !_isSpeedDialOpen,
                                ),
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
                      )
                    : FloatingActionButton(
                        heroTag: 'main_fab',
                        onPressed: () =>
                            setState(() => _isSpeedDialOpen = true),
                        backgroundColor: AppTheme.primaryBlue,
                        child: const Icon(Icons.add, color: Colors.white),
                      )),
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

  Widget _buildFabOption(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.textBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        FloatingActionButton(
          mini: true,
          backgroundColor: color,
          onPressed: onTap,
          child: Icon(icon, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildMutasiTab(DataWargaViewModel viewModel) {
    return StreamBuilder<List<WargaModel>>(
      stream: viewModel.wargaList,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        final List<WargaModel> allWarga = snapshot.data ?? [];
        List<WargaModel> filteredWarga = viewModel.filterWargaList(
          allWarga,
          _searchController.text,
        );

        final totalWarga = allWarga.length.toString();
        final totalLaki = allWarga
            .where((w) => w.jenisKelamin == 'Laki-laki')
            .length
            .toString();
        final totalPerempuan = allWarga
            .where((w) => w.jenisKelamin == 'Perempuan')
            .length
            .toString();
        final uniqueKK = allWarga.map((w) => w.noKK).toSet().length.toString();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.paddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                      'Keluarga (KK)',
                      'Jumlah: $uniqueKK',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cardWhite,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(color: Color(0x1A000000), blurRadius: 4),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Cari warga...',
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppTheme.accentBlue,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      onPressed: () => _showFilterDialog(viewModel, allWarga),
                      icon: const Icon(Icons.filter_list, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                'Daftar Warga (${filteredWarga.length})',
                style: AppTheme.statTitle(
                  AppTheme.primaryBlue,
                ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              if (filteredWarga.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Data tidak ditemukan',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ...filteredWarga.map(
                  (warga) => _buildWargaCard(
                    warga,
                    viewModel: viewModel,
                    isExpanded: viewModel.expandedWargaId == warga.id,
                    onTap: () => viewModel.toggleExpandedWarga(warga.id),
                  ),
                ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKeluargaTab(DataWargaViewModel viewModel) {
    return StreamBuilder<List<WargaModel>>(
      stream: viewModel.wargaList,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Error"));
        final allWarga = snapshot.data ?? [];

        Map<String, List<WargaModel>> groupedByKK = {};
        for (var w in allWarga) {
          if (w.noKK.isNotEmpty) {
            if (!groupedByKK.containsKey(w.noKK)) {
              groupedByKK[w.noKK] = [];
            }
            groupedByKK[w.noKK]!.add(w);
          }
        }

        if (groupedByKK.isEmpty) {
          return const Center(
            child: Text("Belum ada data keluarga (No KK kosong)"),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groupedByKK.length,
          itemBuilder: (context, index) {
            String noKK = groupedByKK.keys.elementAt(index);
            List<WargaModel> members = groupedByKK[noKK]!;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: AppTheme.cardDecoration(),
              child: ExpansionTile(
                leading: const Icon(Icons.house, color: AppTheme.primaryBlue),
                title: Text(
                  "Keluarga No. KK $noKK",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("${members.length} Anggota Keluarga"),
                children: members
                    .map(
                      (member) => ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(member.fotoUrl),
                          radius: 16,
                        ),
                        title: Text(member.nama),
                        subtitle: Text(
                          "${member.jenisKelamin} • ${member.status}",
                        ),
                        dense: true,
                      ),
                    )
                    .toList(),
              ),
            );
          },
        );
      },
    );
  }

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
            children: [
              _buildFilterOption(viewModel, 'Semua'),
              if (uniqueRT.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'RT',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...uniqueRT.map(
                  (rt) => _buildFilterOption(viewModel, 'RT $rt'),
                ),
              ],
              if (uniqueRW.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'RW',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...uniqueRW.map(
                  (rw) => _buildFilterOption(viewModel, 'RW $rw'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(DataWargaViewModel viewModel, String label) {
    return ListTile(
      title: Text(label),
      leading: Icon(
        viewModel.selectedFilter == label
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
        color: AppTheme.primaryBlue,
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
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.cardDecoration().copyWith(
          border: Border.all(
            color: isExpanded ? AppTheme.primaryBlue : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isExpanded
              ? [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            // --- HEADER CARD (FOTO & NAMA) ---
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(data.fotoUrl),
                  backgroundColor: Colors.grey[200],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.nama,
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "NIK: ${data.nik}",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            data.jenisKelamin == 'Laki-laki'
                                ? Icons.male
                                : Icons.female,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            data.jenisKelamin,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Status Badge Kecil
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: data.status == 'aktif'
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              data.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: data.status == 'aktif'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppTheme.accentBlue,
                ),
              ],
            ),

            // --- EXPANDED AREA (TOMBOL AKSI) ---
            if (isExpanded) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              Column(
                children: [
                  Row(
                    children: [
                      // Tombol DETAIL (Semua Role Bisa Lihat)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailWargaPage(warga: data),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility, size: 18),
                          label: const Text("Detail"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryBlue,
                            side: const BorderSide(color: AppTheme.primaryBlue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),

                      // Tombol EDIT (Hanya Admin/Sekretaris)
                      if (viewModel.canManageWarga) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditWargaPage(warga: data),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text("Edit"),
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Tombol MUTASI KELUAR (Hanya Admin/Sekretaris - Full Width)
                  if (viewModel.canManageWarga) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MutasiKeluarPage(
                              warga: data,
                            ), // Kirim data warga yang mau dimutasi
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          foregroundColor: Colors.red,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Colors.red),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.exit_to_app, size: 18),
                        label: const Text("Mutasi Keluar / Non-Aktifkan"),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
