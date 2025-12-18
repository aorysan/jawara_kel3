import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_theme.dart';
import '../../view_models/data_warga_viewmodel.dart';
import '../../models/warga_model.dart';

class MutasiKeluarPage extends StatefulWidget {
  final WargaModel? warga; // Ubah jadi optional (nullable)

  // Constructor menerima warga jika ada
  const MutasiKeluarPage({super.key, this.warga});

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
  void initState() {
    super.initState();
    // Jika ada parameter warga dari halaman sebelumnya, langsung pilih
    if (widget.warga != null) {
      _selectedWarga = widget.warga;
    }
  }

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
              primary: Colors.orange, // Sesuaikan warna tema mutasi (Orange)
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
          'Apakah Anda yakin ingin memproses mutasi keluar untuk ${_selectedWarga!.nama}? Status akan berubah menjadi "Tidak Aktif".',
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kita butuh akses viewmodel untuk list warga (jika belum dipilih)
    // Gunakan Consumer atau context.read/watch sesuai kebutuhan
    // Di sini kita pakai Consumer di body agar rebuild saat search
    final viewModel = context.watch<DataWargaViewModel>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Color(0xFFFF8C2B),
        title: const Text(
          'Mutasi Keluar',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF8C2B), Color(0xFFFFC371)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<WargaModel>>(
        stream: viewModel.wargaList, // Mengambil list warga realtime
        builder: (context, snapshot) {
          final allWarga = snapshot.data ?? [];

          // Filter hanya warga AKTIF
          final activeWarga = allWarga
              .where((w) => w.status.toLowerCase() == 'aktif')
              .toList();

          // Filter Search (Client side filtering)
          final filteredWarga = activeWarga.where((w) {
            final query = _searchQuery.toLowerCase();
            return w.nama.toLowerCase().contains(query) ||
                w.nik.contains(query);
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Mutasi keluar akan mengubah status warga menjadi "Tidak Aktif". Data tidak dihapus permanen.',
                          style: TextStyle(
                            color: Colors.orange[800],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // AREA PILIH WARGA (Hanya muncul jika belum ada warga terpilih dari halaman sebelumnya)
                // ATAU jika user ingin mengganti pilihan
                Text(
                  'Pilih Warga',
                  style: AppTheme.statTitle(
                    AppTheme.textBlack,
                  ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: AppTheme.textFieldDecoration(
                    labelText: "Cari Nama / NIK",
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppTheme.accentBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // CARD WARGA TERPILIH
                if (_selectedWarga != null)
                  _buildSelectedWargaCard()
                else
                  // LIST PILIHAN WARGA
                  Container(
                    height:
                        200, // Batasi tinggi list agar tidak memanjangkan halaman
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: filteredWarga.isEmpty
                        ? const Center(child: Text("Tidak ada warga aktif"))
                        : ListView.builder(
                            itemCount: filteredWarga.length,
                            itemBuilder: (context, index) {
                              final w = filteredWarga[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: NetworkImage(w.fotoUrl),
                                ),
                                title: Text(w.nama),
                                subtitle: Text(w.nik),
                                onTap: () => setState(() => _selectedWarga = w),
                              );
                            },
                          ),
                  ),

                const SizedBox(height: 24),

                // FORM MUTASI (Hanya muncul jika warga sudah dipilih)
                if (_selectedWarga != null) ...[
                  const Divider(thickness: 2),
                  const SizedBox(height: 10),
                  Text(
                    'Detail Mutasi',
                    style: AppTheme.statTitle(
                      AppTheme.textBlack,
                    ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),

                  // Input Tanggal
                  ListTile(
                    tileColor: AppTheme.cardWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    leading: const Icon(
                      Icons.calendar_today,
                      color: AppTheme.primaryBlue,
                    ),
                    title: const Text("Tanggal Keluar"),
                    subtitle: Text(
                      "${_tanggalKeluar.day}/${_tanggalKeluar.month}/${_tanggalKeluar.year}",
                    ),
                    trailing: const Icon(Icons.edit, size: 16),
                    onTap: _pilihTanggal,
                  ),
                  const SizedBox(height: 16),

                  // Input Alasan
                  TextField(
                    controller: _alasanController,
                    maxLines: 3,
                    decoration: AppTheme.textFieldDecoration(
                      labelText: "Alasan Mutasi (Wajib)",
                      prefixIcon: const Icon(
                        Icons.note,
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tombol Proses
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _prosesKeluar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "PROSES MUTASI KELUAR",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectedWargaCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.05),
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundImage: NetworkImage(_selectedWarga!.fotoUrl)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedWarga!.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  "NIK: ${_selectedWarga!.nik}",
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () =>
                setState(() => _selectedWarga = null), // Batal pilih
          ),
        ],
      ),
    );
  }
}

