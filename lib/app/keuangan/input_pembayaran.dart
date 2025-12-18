import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../../models/warga_model.dart';
import '../../view_models/data_warga_viewmodel.dart';
import '../../view_models/keuangan_viewmodel.dart';

class InputPembayaranPage extends StatefulWidget {
  final String jenisPembayaran; // 'pemasukan' atau 'pengeluaran'

  const InputPembayaranPage({super.key, this.jenisPembayaran = 'pemasukan'});

  @override
  State<InputPembayaranPage> createState() => _InputPembayaranPageState();
}

class _InputPembayaranPageState extends State<InputPembayaranPage> {
  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _judulController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  late String _selectedBulan;
  String _selectedMetode = "tunai";
  String _selectedKategori = "iuran";
  late final List<String> _bulanOptions;

  WargaModel? _selectedWarga;

  final List<String> _metodeOptions = ["tunai", "transfer"];
  final List<String> _kategoriPemasukanOptions = ["iuran", "donasi"];
  final List<String> _kategoriPengeluaranOptions = [
    "belanja",
    "operasional",
    "lainnya",
  ];

  @override
  void initState() {
    super.initState();
    _bulanOptions = _generateBulanOptions(yearsBack: 3);
    _selectedBulan = _bulanOptions.first;

    // Set kategori default based on jenisPembayaran
    if (widget.jenisPembayaran == 'pemasukan') {
      _selectedKategori = _kategoriPemasukanOptions.first; // "iuran"
    } else {
      _selectedKategori = _kategoriPengeluaranOptions.first; // "belanja"
    }
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _judulController.dispose();
    super.dispose();
  }

  List<String> _generateBulanOptions({int yearsBack = 3}) {
    final now = DateTime.now();
    final startYear = now.year - yearsBack;
    final formatter = DateFormat('MMMM yyyy', 'id_ID');

    final List<String> options = [];
    for (int year = now.year; year >= startYear; year--) {
      final int startMonth = year == now.year ? now.month : 12;
      for (int month = startMonth; month >= 1; month--) {
        options.add(formatter.format(DateTime(year, month)));
      }
    }
    return options;
  }

  Future<void> _simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    // Validasi berbeda untuk pemasukan dan pengeluaran
    if (widget.jenisPembayaran == 'pemasukan') {
      if (_selectedWarga == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih warga terlebih dahulu'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    } else {
      // Untuk pengeluaran, perlu ada judul
      if (_judulController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan isi judul pengeluaran'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final viewModel = context.read<KeuanganViewModel>();

      if (widget.jenisPembayaran == 'pemasukan') {
        await viewModel.bayarIuran(
          wargaId: _selectedWarga!.id,
          namaWarga: _selectedWarga!.nama,
          bulan: _selectedBulan,
          nominal: int.parse(_nominalController.text),
          metode: _selectedMetode,
        );
      } else {
        // Untuk pengeluaran
        await viewModel.catatTransaksi(
          judul: _judulController.text,
          jenis: 'pengeluaran',
          nominal: int.parse(_nominalController.text),
          kategori: _selectedKategori,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.jenisPembayaran == 'pemasukan'
                ? 'Pembayaran berhasil dicatat!'
                : 'Pengeluaran berhasil dicatat!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPemasukan = widget.jenisPembayaran == 'pemasukan';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(isPemasukan ? 'Input Pemasukan' : 'Input Pengeluaran'),
        backgroundColor: isPemasukan ? Colors.green : Colors.red,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Conditional fields based on jenisPembayaran
              if (isPemasukan) ...[
                _buildWargaSelector(),
                const SizedBox(height: 16),
                _buildBulanSelector(),
                const SizedBox(height: 16),
              ] else ...[
                _buildField(_judulController, 'Judul Pengeluaran', Icons.title),
                const SizedBox(height: 16),
                _buildKategoriSelector(),
                const SizedBox(height: 16),
              ],

              _buildField(
                _nominalController,
                'Nominal (Rp)',
                Icons.payments,
                isNumber: true,
              ),
              const SizedBox(height: 16),

              // Dropdown Metode Pembayaran
              Container(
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
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedMetode,
                  decoration: InputDecoration(
                    labelText: 'Metode Pembayaran',
                    prefixIcon: const Icon(Icons.payment),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppTheme.cardWhite,
                  ),
                  items: _metodeOptions
                      .map(
                        (metode) => DropdownMenuItem(
                          value: metode,
                          child: Text(metode.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedMetode = value;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _simpanData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Simpan Pembayaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
  }) {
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
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppTheme.cardWhite,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label tidak boleh kosong';
          }
          if (isNumber && int.tryParse(value) == null) {
            return '$label harus berupa angka';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildBulanSelector() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: Text(
          _selectedBulan,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('Pilih bulan iuran'),
        trailing: const Icon(Icons.keyboard_arrow_down),
        onTap: _openBulanPicker,
      ),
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
        leading: const Icon(Icons.search),
        title: Text(
          _selectedWarga?.nama ?? 'Pilih Warga',
          style: TextStyle(
            color: _selectedWarga == null
                ? AppTheme.textGrey
                : AppTheme.textBlack,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: _selectedWarga == null
            ? const Text('Cari nama / NIK warga')
            : Text('RT ${_selectedWarga!.rt} â€¢ RW ${_selectedWarga!.rw}'),
        trailing: const Icon(Icons.keyboard_arrow_down),
        onTap: () => _openWargaPicker(wargaVm),
      ),
    );
  }

  void _openWargaPicker(DataWargaViewModel wargaVm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Cari warga (nama/NIK)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => setModalState(() {
                      searchQuery = val;
                    }),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.55,
                    child: StreamBuilder<List<WargaModel>>(
                      stream: wargaVm.wargaList,
                      builder: (context, snapshot) {
                        final allWarga = snapshot.data ?? [];
                        final filtered = wargaVm.filterWargaList(
                          allWarga,
                          searchQuery,
                        );

                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            filtered.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (filtered.isEmpty) {
                          return const Center(
                            child: Text('Warga tidak ditemukan'),
                          );
                        }

                        return ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final warga = filtered[index];
                            return ListTile(
                              leading: const Icon(Icons.person_outline),
                              title: Text(warga.nama),
                              subtitle: Text(
                                'NIK ${warga.nik}\nRT ${warga.rt} â€¢ RW ${warga.rw}',
                              ),
                              isThreeLine: true,
                              onTap: () {
                                setState(() => _selectedWarga = warga);
                                Navigator.pop(context);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openBulanPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const Text(
                'Pilih Bulan Iuran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _bulanOptions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final bulan = _bulanOptions[index];
                    final selected = bulan == _selectedBulan;
                    return ListTile(
                      title: Text(bulan),
                      trailing: selected
                          ? const Icon(Icons.check, color: AppTheme.primaryBlue)
                          : null,
                      onTap: () {
                        setState(() => _selectedBulan = bulan);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKategoriSelector() {
    final isPemasukan = widget.jenisPembayaran == 'pemasukan';
    final kategoriOptions = isPemasukan
        ? _kategoriPemasukanOptions
        : _kategoriPengeluaranOptions;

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
      child: DropdownButtonFormField<String>(
        initialValue: _selectedKategori,
        decoration: InputDecoration(
          labelText: 'Kategori',
          prefixIcon: const Icon(Icons.category),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppTheme.cardWhite,
        ),
        items: kategoriOptions
            .map(
              (kategori) => DropdownMenuItem(
                value: kategori,
                child: Text(kategori.toUpperCase()),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() => _selectedKategori = value!),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Kategori harus dipilih';
          }
          return null;
        },
      ),
    );
  }
}

