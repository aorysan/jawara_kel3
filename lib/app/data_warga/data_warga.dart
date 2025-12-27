// ignore_for_file: unused_field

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

  // ignore: unused_element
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
          appBar: AppBar(
            backgroundColor: AppTheme.primaryBlue,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Warga',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Text(
                  'Role: ${viewModel.userRole} | Edit: ${viewModel.canManageWarga}',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
            elevation: 0,
            bottom: TabBar(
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
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildMutasiTab(viewModel),
              _buildKeluargaTab(viewModel),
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
              // ignore: deprecated_member_use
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
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.only(bottom: 12),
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
                CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(data.fotoUrl),
                ),
                const SizedBox(width: 12),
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
                      Text(
                        "NIK: ${data.nik}",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        // ignore: unnecessary_string_interpolations
                        "${data.jenisKelamin}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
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
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    Row(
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
                                    status: data.status,
                                    statusColor: data.status == 'aktif'
                                        ? Colors.green
                                        : Colors.red,
                                    nik: data.nik,
                                    pekerjaan: "Warga",
                                    noHp: "-",
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.visibility, size: 16),
                            label: const Text("Detail"),
                          ),
                        ),

                        if (viewModel.canManageWarga) ...[
                          const SizedBox(width: 10),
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
                              ),
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text("Edit"),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (viewModel.canManageWarga) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MutasiKeluarPage(),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.exit_to_app, size: 16),
                          label: const Text("Mutasi Keluar"),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
