import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../../view_models/data_warga_viewmodel.dart';
import '../../../models/warga_model.dart';

class MutasiKeluarPage extends StatefulWidget {
  const MutasiKeluarPage({super.key});

  @override
  State<MutasiKeluarPage> createState() => _MutasiKeluarPageState();
}

class _MutasiKeluarPageState extends State<MutasiKeluarPage> {
  final TextEditingController _alasanController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  WargaModel? _selectedWarga;
  DateTime _tanggalKeluar = DateTime.now();
  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _alasanController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _tanggalKeluar,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.textBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _tanggalKeluar) {
      setState(() {
        _tanggalKeluar = picked;
      });
    }
  }

  Future<void> _prosesKeluar() async {
    if (_selectedWarga == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih warga terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_alasanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan isi alasan mutasi keluar'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Konfirmasi
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Mutasi Keluar'),
        content: Text(
          'Apakah Anda yakin ingin memproses mutasi keluar untuk ${_selectedWarga!.nama}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Proses'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final viewModel = context.read<DataWargaViewModel>();
      await viewModel.mutasiKeluar(
        id: _selectedWarga!.id,
        alasan: _alasanController.text.trim(),
        tanggalKeluar: _tanggalKeluar,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Mutasi keluar ${_selectedWarga!.nama} berhasil diproses',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memproses mutasi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<DataWargaViewModel>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text(
          'Mutasi Keluar',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: StreamBuilder<List<WargaModel>>(
        stream: viewModel.wargaList,
        builder: (context, snapshot) {
          // Filter hanya warga yang aktif
          final allWarga = snapshot.data ?? [];
          final activeWarga = allWarga
              .where((w) => w.status == 'aktif')
              .where(
                (w) =>
                    _searchQuery.isEmpty ||
                    w.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    w.nik.contains(_searchQuery),
              )
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Colors.orange,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Mutasi keluar akan mengubah status warga menjadi "Tidak Aktif"',
                          style: TextStyle(
                            color: Colors.orange.shade800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Pilih Warga Section
                Text(
                  'Pilih Warga',
                  style: AppTheme.statTitle(
                    AppTheme.textBlack,
                  ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardWhite,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau NIK...',
                      hintStyle: const TextStyle(color: AppTheme.accentBlue),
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
                const SizedBox(height: 16),

                // Selected Warga Card
                if (_selectedWarga != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: NetworkImage(
                            _selectedWarga!.fotoUrl,
                          ),
                          backgroundColor: Colors.grey[200],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.orange,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'Terpilih',
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedWarga!.nama,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textBlack,
                                ),
                              ),
                              Text(
                                'NIK: ${_selectedWarga!.nik}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.orange),
                          onPressed: () {
                            setState(() {
                              _selectedWarga = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // List Warga
                Text(
                  'Warga Aktif (${activeWarga.length})',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),

                if (activeWarga.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.cardWhite,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'Tidak ada warga aktif',
                        style: TextStyle(color: AppTheme.textGrey),
                      ),
                    ),
                  )
                else
                  ...activeWarga.map((warga) => _buildWargaItem(warga)),

                const SizedBox(height: 24),

                // Form Input
                if (_selectedWarga != null) ...[
                  Text(
                    'Detail Mutasi Keluar',
                    style: AppTheme.statTitle(
                      AppTheme.textBlack,
                    ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),

                  // Tanggal Keluar
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardWhite,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.calendar_today,
                        color: AppTheme.primaryBlue,
                      ),
                      title: const Text(
                        'Tanggal Keluar',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textGrey,
                        ),
                      ),
                      subtitle: Text(
                        '${_tanggalKeluar.day}/${_tanggalKeluar.month}/${_tanggalKeluar.year}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textBlack,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _pilihTanggal,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Alasan
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardWhite,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _alasanController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Alasan Mutasi Keluar',
                        labelStyle: const TextStyle(color: AppTheme.accentBlue),
                        hintText:
                            'Contoh: Pindah alamat, meninggal dunia, dll.',
                        hintStyle: const TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _prosesKeluar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Proses Mutasi Keluar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWargaItem(WargaModel warga) {
    final isSelected = _selectedWarga?.id == warga.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedWarga = warga;
        });
        // Scroll ke atas untuk melihat form
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 300),
            );
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.orange.withValues(alpha: 0.1)
              : AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.transparent,
            width: isSelected ? 2 : 0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundImage: NetworkImage(warga.fotoUrl),
              backgroundColor: Colors.grey[200],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    warga.nama,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.orange : AppTheme.textBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'NIK: ${warga.nik}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textGrey,
                    ),
                  ),
                  Text(
                    '${warga.alamat}, RT ${warga.rt}/RW ${warga.rw}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.orange, size: 24)
            else
              const Icon(
                Icons.radio_button_unchecked,
                color: AppTheme.accentBlue,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
