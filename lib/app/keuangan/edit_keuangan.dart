import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_theme.dart';
import '../../models/keuangan_model.dart';
import '../../models/warga_model.dart';
import '../../view_models/keuangan_viewmodel.dart';
import '../../view_models/data_warga_viewmodel.dart';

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
  WargaModel? _selectedWarga;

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedJenis == 'pemasukan' && widget.keuangan.wargaId.isNotEmpty) {
        loadWargaData();
      }
    });
  }

  @override
  void dispose() {
    _judulController.dispose();
    _nominalController.dispose();
    _bulanController.dispose();
    super.dispose();
  }

  Future<void> loadWargaData() async {
    final wargaVm = context.read<DataWargaViewModel>();
    final wargaStream = wargaVm.wargaList;
    final wargaList = await wargaStream.first;

    _selectedWarga = wargaList.firstWhere(
      (w) => w.id == widget.keuangan.wargaId,
      orElse: () => WargaModel(
        id: widget.keuangan.wargaId,
        uidAkun: '',
        nama: widget.keuangan.namaWarga,
        nik: '',
        noKK: '',
        email: '',
        alamat: '',
        rt: '',
        rw: '',
        fotoUrl: '',
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedJenis == 'pemasukan' && _selectedWarga == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih warga terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedJenis == 'pengeluaran' && _judulController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan isi judul pengeluaran'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final viewModel = context.read<KeuanganViewModel>();

      await viewModel.updateKeuangan(
        id: widget.keuangan.id,
        judul: _selectedJenis == 'pemasukan'
            ? _selectedWarga!.nama
            : _judulController.text,
        jenis: _selectedJenis,
        kategori: _selectedKategori,
        nominal: int.parse(_nominalController.text),
        bulan: _bulanController.text,
        metode: _selectedMetode,
        status: _selectedStatus,
        tanggalBayar: _selectedDate,
        wargaId: _selectedJenis == 'pemasukan' ? _selectedWarga!.id : '',
        namaWarga: _selectedJenis == 'pemasukan'
            ? _selectedWarga!.nama
            : _judulController.text,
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
        title: const Text(
          'Edit Transaksi',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.paddingHorizontal),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Informasi Transaksi',
                style: AppTheme.statTitle(
                  AppTheme.primaryBlue,
                ).copyWith(fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_selectedJenis == 'pemasukan')
                      _buildWargaSelector()
                    else
                      _buildTextField(
                        controller: _judulController,
                        label: 'Judul Transaksi',
                        icon: Icons.title,
                      ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nominalController,
                      label: 'Nominal (Rp)',
                      icon: Icons.money,
                      isNumber: true,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _bulanController,
                      label: 'Periode/Bulan',
                      icon: Icons.calendar_month,
                    ),
                    const SizedBox(height: 16),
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
                      onChanged: (val) {
                        setState(() {
                          _selectedJenis = val!;
                          if (_selectedJenis == 'pemasukan') {
                            _selectedKategori = 'iuran';
                            _selectedWarga = null;
                          } else {
                            _selectedKategori = 'belanja';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedKategori,
                      decoration: AppTheme.textFieldDecoration(
                        labelText: 'Kategori',
                        prefixIcon: const Icon(
                          Icons.category,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      items: _selectedJenis == 'pemasukan'
                          ? const [
                              DropdownMenuItem(
                                value: 'iuran',
                                child: Text('Iuran'),
                              ),
                              DropdownMenuItem(
                                value: 'donasi',
                                child: Text('Donasi'),
                              ),
                            ]
                          : const [
                              DropdownMenuItem(
                                value: 'belanja',
                                child: Text('Belanja'),
                              ),
                              DropdownMenuItem(
                                value: 'operasional',
                                child: Text('Operasional'),
                              ),
                              DropdownMenuItem(
                                value: 'lainnya',
                                child: Text('Lainnya'),
                              ),
                            ],
                      onChanged: (val) =>
                          setState(() => _selectedKategori = val!),
                    ),
                    const SizedBox(height: 16),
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
              const SizedBox(height: 20),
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
              const SizedBox(height: 30),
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

  Widget _buildWargaSelector() {
    final wargaVm = context.read<DataWargaViewModel>();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(2, 2),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ListTile(
        leading: const Icon(Icons.search, color: AppTheme.accentBlue),
        title: Text(
          _selectedWarga?.nama ?? 'Pilih Nama Warga',
          style: TextStyle(
            fontWeight: _selectedWarga != null
                ? FontWeight.w600
                : FontWeight.normal,
            color: _selectedWarga != null ? AppTheme.textBlack : Colors.grey,
          ),
        ),
        subtitle: const Text('Ketuk untuk memilih'),
        trailing: const Icon(
          Icons.keyboard_arrow_down,
          color: AppTheme.accentBlue,
        ),
        onTap: () async {
          final wargaStream = wargaVm.wargaList;
          final all = await wargaStream.first;
          if (!mounted) return;

          final selected = await showDialog<WargaModel>(
            context: context,
            builder: (ctx) {
              List<WargaModel> filtered = all;
              return StatefulBuilder(
                builder: (context, setInnerState) {
                  return AlertDialog(
                    title: const Text('Pilih Warga'),
                    content: SizedBox(
                      width: double.maxFinite,
                      height: 400,
                      child: Column(
                        children: [
                          TextField(
                            decoration: const InputDecoration(
                              hintText: 'Cari nama warga',
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (val) {
                              final q = val.toLowerCase();
                              filtered = all
                                  .where(
                                    (w) => w.nama.toLowerCase().contains(q),
                                  )
                                  .toList();
                              setInnerState(() {});
                            },
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, i) {
                                final warga = filtered[i];
                                return ListTile(
                                  title: Text(warga.nama),
                                  subtitle: Text(warga.alamat),
                                  onTap: () => Navigator.pop(context, warga),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );

          if (selected != null) {
            setState(() {
              _selectedWarga = selected;
            });
          }
        },
      ),
    );
  }
}
