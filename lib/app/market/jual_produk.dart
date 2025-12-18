import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../../view_models/market_viewmodel.dart';
import '../../services/vegetable_cleanliness_service.dart';
import '../../models/vegetable_cleanliness_model.dart';

class JualProdukPage extends StatefulWidget {
  const JualProdukPage({super.key});

  @override
  State<JualProdukPage> createState() => _JualProdukPageState();
}

class _JualProdukPageState extends State<JualProdukPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final VegetableCleanlinessService _cleanlinessService =
      VegetableCleanlinessService();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isCheckingCleanliness = false;
  String _selectedKategori = "Sayuran";
  io.File? _selectedImage;
  VegetableCleanlinessModel? _cleanlinessResult;

  final List<String> _kategoriOptions = [
    "Sayuran",
    "Makanan",
    "Minuman",
    "Jasa",
    "Kebutuhan",
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final imageFile = io.File(image.path);
        setState(() {
          _selectedImage = imageFile;
          _cleanlinessResult = null;
        });

        // Cek kebersihan hanya untuk kategori Sayuran
        if (_selectedKategori == "Sayuran") {
          await _checkCleanliness(imageFile);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _checkCleanliness(io.File imageFile) async {
    setState(() => _isCheckingCleanliness = true);

    try {
      final result = await _cleanlinessService.predictCleanliness(imageFile);
      setState(() => _isCheckingCleanliness = false);

      if (!mounted) return;

      final bool? shouldContinue = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (sheetContext) {
          final bool isBersih = result.data?.isBersih() ?? false;
          final String status = result.data?.prediction ?? 'UNKNOWN';
          final double confidence = result.data?.confidence ?? 0.0;

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isBersih ? Icons.check_circle : Icons.warning,
                      color: isBersih ? Colors.green : Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isBersih ? 'Sayuran Bersih' : 'Sayuran Kotor',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isBersih ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    imageFile,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isBersih ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isBersih ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status: ${status.toUpperCase()}'),
                      Text(
                        'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isBersih
                            ? 'âœ“ Foto dapat digunakan untuk upload produk'
                            : 'âœ— Foto tidak dapat digunakan. Silakan upload foto sayuran yang bersih.',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: isBersih
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          if (!mounted) return;
                          Navigator.pop(context, false);
                        },
                        child: const Text('Ganti Foto'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isBersih
                            ? () {
                                if (!mounted) return;
                                Navigator.pop(context, true);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Lanjutkan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );

      if (shouldContinue == true) {
        setState(() => _cleanlinessResult = result);
      } else {
        setState(() {
          _selectedImage = null;
          _cleanlinessResult = null;
        });
      }
    } catch (e) {
      setState(() => _isCheckingCleanliness = false);
      if (!mounted) return;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memeriksa kebersihan: $e'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() => _selectedImage = null);
    }
  }

  Future<void> _simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto produk harus dipilih'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedKategori == "Sayuran" && _cleanlinessResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto sayuran harus divalidasi terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Anda harus login sebelum menjual produk');
      }

      final penjualId = user.uid;

      // Ambil nama user dari Firestore
      String namaPenjual = 'User';
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(penjualId)
            .get();
        if (userDoc.exists) {
          namaPenjual = userDoc.data()?['nama_lengkap'] ?? 'User';
        }
      } catch (e) {
        namaPenjual = user.email?.split('@').first ?? 'User';
      }

      if (!mounted) return;
      final viewModel = context.read<MarketViewModel>();
      await viewModel.tambahProduk(
        penjualId: penjualId,
        namaPenjual: namaPenjual,
        namaProduk: _namaController.text,
        deskripsi: _deskripsiController.text,
        harga: int.parse(_hargaController.text),
        kategori: _selectedKategori,
        imageFile: _selectedImage!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil dijual!'),
          backgroundColor: Colors.green,
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Jual Produk Baru'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryBlue, AppTheme.accentBlue],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tombol Pilih Foto
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isCheckingCleanliness || _isLoading
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text("Kamera"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isCheckingCleanliness || _isLoading
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text("Galeri"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Preview Foto
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: AppTheme.cardWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentBlue, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      offset: Offset(2, 2),
                      blurRadius: 4,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: _isCheckingCleanliness
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text(
                            "Memeriksa kebersihan sayuran...",
                            style: TextStyle(
                              color: AppTheme.accentBlue,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : _selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 50,
                            color: AppTheme.accentBlue,
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Preview Foto Produk",
                            style: TextStyle(
                              color: AppTheme.accentBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Pilih dari kamera atau galeri",
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      ),
              ),
              const SizedBox(height: 16),

              // Status Validasi
              if (_cleanlinessResult != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Sayuran Bersih âœ“",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            Text(
                              "Confidence: ${((_cleanlinessResult!.data?.confidence ?? 0.0) * 100).toStringAsFixed(1)}%",
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_selectedImage != null && _selectedKategori != "Sayuran") ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Kategori $_selectedKategori - Tidak perlu validasi kebersihan",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Form Fields
              _buildField(
                _namaController,
                'Nama Produk',
                Icons.shopping_bag,
                enabled: _selectedKategori == "Sayuran"
                    ? _cleanlinessResult != null
                    : _selectedImage != null,
              ),
              const SizedBox(height: 16),

              _buildField(
                _hargaController,
                'Harga (Rp)',
                Icons.payments,
                isNumber: true,
                enabled: _selectedKategori == "Sayuran"
                    ? _cleanlinessResult != null
                    : _selectedImage != null,
              ),
              const SizedBox(height: 16),

              _buildField(
                _deskripsiController,
                'Deskripsi Singkat',
                Icons.description,
                maxLines: 3,
                enabled: _selectedKategori == "Sayuran"
                    ? _cleanlinessResult != null
                    : _selectedImage != null,
              ),
              const SizedBox(height: 16),

              // Dropdown Kategori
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
                  initialValue: _selectedKategori,
                  decoration: InputDecoration(
                    labelText: 'Kategori Produk',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppTheme.cardWhite,
                  ),
                  items: _kategoriOptions
                      .map(
                        (kategori) => DropdownMenuItem(
                          value: kategori,
                          child: Text(kategori),
                        ),
                      )
                      .toList(),
                  onChanged: (value) async {
                    if (value != null) {
                      final oldKategori = _selectedKategori;
                      setState(() {
                        _selectedKategori = value;

                        // Reset validasi jika ganti dari Sayuran ke kategori lain
                        if (oldKategori == "Sayuran" && value != "Sayuran") {
                          _cleanlinessResult = null;
                        }
                      });

                      // Auto check jika ganti ke Sayuran dan ada gambar
                      if (value == "Sayuran" &&
                          _selectedImage != null &&
                          _cleanlinessResult == null) {
                        await _checkCleanliness(_selectedImage!);
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading || _isCheckingCleanliness
                      ? null
                      : _simpanData,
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
                          'Jual Sekarang',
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
    int maxLines = 1,
    bool enabled = true,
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
        enabled: enabled,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: enabled ? AppTheme.cardWhite : Colors.grey.shade100,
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
}

