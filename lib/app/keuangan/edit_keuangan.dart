import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_theme.dart';
import '../../models/keuangan_model.dart';
import '../../view_models/keuangan_viewmodel.dart';

class EditKeuanganPage extends StatefulWidget {
  final KeuanganModel keuangan;

  const EditKeuanganPage({super.key, required this.keuangan});

  @override
  State<EditKeuanganPage> createState() => _EditKeuanganPageState();
}

class _EditKeuanganPageState extends State<EditKeuanganPage> {
  late TextEditingController _judulController;
  late TextEditingController _nominalController;
  late TextEditingController _bulanController;

  late String _selectedJenis;
  late String _selectedKategori;
  late String _selectedMetode;
  late String _selectedStatus;
  late DateTime _selectedDate;

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.keuangan.judul);
    _nominalController = TextEditingController(
      text: widget.keuangan.nominal.toString(),
    );
    _bulanController = TextEditingController(text: widget.keuangan.bulan);

    _selectedJenis = widget.keuangan.jenis;
    _selectedKategori = widget.keuangan.kategori;
    _selectedMetode = widget.keuangan.metode;
    _selectedStatus = widget.keuangan.status;
    _selectedDate = widget.keuangan.tanggalBayar;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _nominalController.dispose();
    _bulanController.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final viewModel = context.read<KeuanganViewModel>();

      await viewModel.updateKeuangan(
        id: widget.keuangan.id,
        judul: _judulController.text,
        jenis: _selectedJenis,
        kategori: _selectedKategori,
        nominal: int.parse(_nominalController.text),
        bulan: _bulanController.text,
        metode: _selectedMetode,
        status: _selectedStatus,
        tanggalBayar: _selectedDate,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data keuangan berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pilihTanggal() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.primaryBlue),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Edit Transaksi Keuangan'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Transaksi',
                      style: AppTheme.statTitle(AppTheme.primaryBlue),
                    ),
                    const SizedBox(height: 16),

                    // Judul/Nama
                    _buildTextField(
                      controller: _judulController,
                      label: 'Judul Transaksi',
                      icon: Icons.title,
                    ),
                    const SizedBox(height: 16),

                    // Nominal
                    _buildTextField(
                      controller: _nominalController,
                      label: 'Nominal (Rp)',
                      icon: Icons.money,
                      isNumber: true,
                    ),
                    const SizedBox(height: 16),

                    // Periode/Bulan
                    _buildTextField(
                      controller: _bulanController,
                      label: 'Periode/Bulan (opsional)',
                      icon: Icons.calendar_month,
                    ),
                    const SizedBox(height: 16),

                    // Jenis Transaksi
                    DropdownButtonFormField<String>(
                      initialValue: _selectedJenis,
                      decoration: AppTheme.textFieldDecoration(
                        labelText: 'Jenis Transaksi',
                        prefixIcon: const Icon(
                          Icons.swap_vert,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pemasukan',
                          child: Text('Pemasukan'),
                        ),
                        DropdownMenuItem(
                          value: 'pengeluaran',
                          child: Text('Pengeluaran'),
                        ),
                      ],
                      onChanged: (val) => setState(() => _selectedJenis = val!),
                    ),
                    const SizedBox(height: 16),

                    // Kategori
                    DropdownButtonFormField<String>(
                      initialValue: _selectedKategori,
                      decoration: AppTheme.textFieldDecoration(
                        labelText: 'Kategori',
                        prefixIcon: const Icon(
                          Icons.category,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'iuran', child: Text('Iuran')),
                        DropdownMenuItem(
                          value: 'belanja',
                          child: Text('Belanja'),
                        ),
                        DropdownMenuItem(
                          value: 'donasi',
                          child: Text('Donasi'),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedKategori = val!),
                    ),
                    const SizedBox(height: 16),

                    // Metode Pembayaran
                    DropdownButtonFormField<String>(
                      initialValue: _selectedMetode,
                      decoration: AppTheme.textFieldDecoration(
                        labelText: 'Metode Pembayaran',
                        prefixIcon: const Icon(
                          Icons.payment,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
                        DropdownMenuItem(
                          value: 'transfer',
                          child: Text('Transfer'),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedMetode = val!),
                    ),
                    const SizedBox(height: 16),

                    // Status
                    DropdownButtonFormField<String>(
                      initialValue: _selectedStatus,
                      decoration: AppTheme.textFieldDecoration(
                        labelText: 'Status',
                        prefixIcon: const Icon(
                          Icons.check_circle,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Pending'),
                        ),
                        DropdownMenuItem(value: 'lunas', child: Text('Lunas')),
                        DropdownMenuItem(
                          value: 'ditolak',
                          child: Text('Ditolak'),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedStatus = val!),
                    ),
                    const SizedBox(height: 16),

                    // Tanggal
                    InkWell(
                      onTap: _pilihTanggal,
                      child: InputDecorator(
                        decoration: AppTheme.textFieldDecoration(
                          labelText: 'Tanggal Transaksi',
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: AppTheme.accentBlue,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: AppTheme.accentBlue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Tombol Simpan
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _simpanPerubahan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Tombol Batal
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryBlue,
                    side: const BorderSide(
                      color: AppTheme.primaryBlue,
                      width: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: AppTheme.textFieldDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.accentBlue),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label tidak boleh kosong';
        }
        if (isNumber && int.tryParse(value) == null) {
          return 'Harus berupa angka';
        }
        return null;
      },
    );
  }
}
