import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../market/market.dart';
import '../../auth_gate.dart';
import '../../view_models/riwayat_viewmodel.dart';
import '../../models/riwayat_model.dart';
import '../../models/aktivitas_model.dart';
import '../../utils/formatters.dart';
import '../../utils/auth_helper.dart';

class Riwayat extends StatefulWidget {
  const Riwayat({super.key});

  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  bool _canAddAktivitas = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final isAdmin = await AuthHelper.isAdmin();
    if (mounted) {
      setState(() {
        _canAddAktivitas = isAdmin;
      });
    }
  }

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RiwayatViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(
            title: 'Log Aktivitas',
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),

          body: StreamBuilder<List<AktivitasModel>>(
            stream: viewModel.aktivitasList,
            builder: (context, aktivitasSnapshot) {
              final aktivitasList = aktivitasSnapshot.data ?? [];

              return StreamBuilder<List<RiwayatModel>>(
                stream: viewModel.riwayatList,
                builder: (context, riwayatSnapshot) {
                  final List<RiwayatModel> allRiwayat =
                      riwayatSnapshot.data ?? [];
                  final displayedRiwayat = viewModel.filterRiwayatList(
                    allRiwayat,
                  );

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // KALENDER
                        Container(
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
                          child: TableCalendar(
                            firstDay: DateTime.utc(2020, 1, 1),
                            lastDay: DateTime.utc(2030, 12, 31),
                            focusedDay: viewModel.focusedDay,
                            selectedDayPredicate: (day) {
                              return isSameDay(viewModel.selectedDay, day);
                            },
                            onDaySelected: (selectedDay, focusedDay) {
                              viewModel.setSelectedDay(selectedDay);
                              viewModel.setFocusedDay(focusedDay);
                              _showAktivitasDialog(
                                context,
                                viewModel,
                                selectedDay,
                                aktivitasList,
                              );
                            },
                            calendarFormat: CalendarFormat.month,
                            calendarStyle: CalendarStyle(
                              todayDecoration: BoxDecoration(
                                color: AppTheme.accentBlue,
                                shape: BoxShape.circle,
                              ),
                              selectedDecoration: const BoxDecoration(
                                color: AppTheme.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                              markerDecoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                            headerStyle: const HeaderStyle(
                              formatButtonVisible: false,
                              titleCentered: true,
                              titleTextStyle: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                            calendarBuilders: CalendarBuilders(
                              defaultBuilder: (context, day, focusedDay) {
                                final hasActivity = viewModel.hasAktivitas(
                                  day,
                                  aktivitasList,
                                );
                                return Container(
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: hasActivity
                                        ? Colors.orange.shade50
                                        : null,
                                    shape: BoxShape.circle,
                                    border: hasActivity
                                        ? Border.all(
                                            color: Colors.orange,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${day.day}',
                                      style: TextStyle(
                                        color: hasActivity
                                            ? Colors.orange.shade900
                                            : AppTheme.textBlack,
                                        fontWeight: hasActivity
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // FILTER KATEGORI
                        SizedBox(
                          height: 40,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: viewModel.categories.length,
                            itemBuilder: (context, index) {
                              final category = viewModel.categories[index];
                              final isSelected =
                                  category == viewModel.selectedFilter;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () =>
                                      viewModel.setSelectedFilter(category),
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
                          ...displayedRiwayat.map(
                            (item) => _buildRiwayatItem(item, viewModel),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),

          floatingActionButton: !_canAddAktivitas
              ? null
              : FloatingActionButton(
                  onPressed: () =>
                      _showTambahAktivitasDialog(context, viewModel),
                  backgroundColor: AppTheme.primaryBlue,
                  child: const Icon(Icons.add, color: AppTheme.cardWhite),
                ),

          bottomNavigationBar: AppTheme.buildBottomNavigationBar(
            context: context,
            currentIndex: viewModel.currentIndex,
            onTap: (index) => AppTheme.handlePageNavigation(
              context: context,
              index: index,
              currentPageIndex: 4,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 1
                  ? const DataWargaPage()
                  : i == 2
                  ? const Keuangan()
                  : const Market(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRiwayatItem(RiwayatModel item, RiwayatViewModel viewModel) {
    final style = viewModel.getStyle(item.kategori, item.judul);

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
                      Formatters.formatDateTimeFull(item.tanggal),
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

  // Dialog untuk menambah aktivitas baru
  void _showTambahAktivitasDialog(
    BuildContext context,
    RiwayatViewModel viewModel,
  ) {
    final judulController = TextEditingController();
    final deskripsiController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String selectedKategori = 'Lainnya';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Tambah Aktivitas'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Judul
                    TextField(
                      controller: judulController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Aktivitas',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Deskripsi
                    TextField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    // Pilih Tanggal
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(Formatters.formatDate(selectedDate)),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Pilih Kategori
                    DropdownButtonFormField<String>(
                      initialValue: selectedKategori,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Keuangan', 'Warga', 'Market', 'Lainnya']
                          .map(
                            (kategori) => DropdownMenuItem(
                              value: kategori,
                              child: Text(kategori),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedKategori = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (judulController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Judul tidak boleh kosong'),
                        ),
                      );
                      return;
                    }

                    final aktivitas = AktivitasModel(
                      judul: judulController.text,
                      deskripsi: deskripsiController.text,
                      tanggal: selectedDate,
                      kategori: selectedKategori,
                    );

                    await viewModel.tambahAktivitas(aktivitas);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Aktivitas berhasil ditambahkan'),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: AppTheme.cardWhite,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dialog untuk melihat aktivitas pada tanggal tertentu
  void _showAktivitasDialog(
    BuildContext context,
    RiwayatViewModel viewModel,
    DateTime selectedDay,
    List<AktivitasModel> allAktivitas,
  ) {
    final aktivitasHariIni = viewModel.getAktivitasForDay(
      selectedDay,
      allAktivitas,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Aktivitas - ${Formatters.formatDate(selectedDay)}'),
          content: aktivitasHariIni.isEmpty
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_busy,
                      size: 48,
                      color: AppTheme.accentBlue,
                    ),
                    SizedBox(height: 12),
                    Text('Belum ada aktivitas pada tanggal ini'),
                  ],
                )
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: aktivitasHariIni.length,
                    itemBuilder: (context, index) {
                      final aktivitas = aktivitasHariIni[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _getKategoriColor(
                                aktivitas.kategori,
                              ).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getKategoriIcon(aktivitas.kategori),
                              color: _getKategoriColor(aktivitas.kategori),
                            ),
                          ),
                          title: Text(
                            aktivitas.judul,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (aktivitas.deskripsi.isNotEmpty)
                                Text(aktivitas.deskripsi),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _getKategoriColor(
                                    aktivitas.kategori,
                                  ).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  aktivitas.kategori,
                                  style: TextStyle(
                                    color: _getKategoriColor(
                                      aktivitas.kategori,
                                    ),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Hapus Aktivitas'),
                                  content: const Text(
                                    'Yakin ingin menghapus aktivitas ini?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Batal'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true && aktivitas.id != null) {
                                await viewModel.hapusAktivitas(aktivitas.id!);
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Aktivitas berhasil dihapus',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Color _getKategoriColor(String kategori) {
    switch (kategori) {
      case 'Keuangan':
        return const Color(0xFF4169E1);
      case 'Warga':
        return Colors.green;
      case 'Market':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getKategoriIcon(String kategori) {
    switch (kategori) {
      case 'Keuangan':
        return Icons.payment;
      case 'Warga':
        return Icons.person;
      case 'Market':
        return Icons.shopping_cart;
      default:
        return Icons.event;
    }
  }
}
