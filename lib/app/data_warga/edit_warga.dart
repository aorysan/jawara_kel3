import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_theme.dart';
import '../../services/cloudinary_service.dart';
import '../../view_models/data_warga_viewmodel.dart';
import '../../models/warga_model.dart';

class EditWargaPage extends StatefulWidget {
  final WargaModel warga;

  const EditWargaPage({super.key, required this.warga});

  @override
  State<EditWargaPage> createState() => _EditWargaPageState();
}

class _EditWargaPageState extends State<EditWargaPage> {
  late TextEditingController _namaController;
  late TextEditingController _nikController;
  late TextEditingController _alamatController;
  late TextEditingController _rtController;
  late TextEditingController _rwController;

  late String _selectedGender;

  // Untuk fitur Angkat Jabatan (Admin Only)
  String _selectedRole = 'warga';
  bool _isAdmin = false;

  final ImagePicker _picker = ImagePicker();
  io.File? _selectedImage;

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Isi controller dengan data lama
    _namaController = TextEditingController(text: widget.warga.nama);
    _nikController = TextEditingController(text: widget.warga.nik);
    _alamatController = TextEditingController(text: widget.warga.alamat);
    _rtController = TextEditingController(text: widget.warga.rt);
    _rwController = TextEditingController(text: widget.warga.rw);

    // Set gender (default Laki-laki jika kosong)
    _selectedGender = (widget.warga.jenisKelamin.isNotEmpty)
        ? widget.warga.jenisKelamin
        : 'Laki-laki';

    // Cek apakah user yang login adalah Admin (untuk fitur angkat jabatan)
    // Kita gunakan addPostFrameCallback agar aman akses context/provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<DataWargaViewModel>();
      setState(() {
        _isAdmin = viewModel.userRole == 'admin';
        // Idealnya kita load role user ini dari DB, tapi untuk simpelnya default 'warga'
        // atau Admin set ulang.
      });
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _alamatController.dispose();
    _rtController.dispose();
    _rwController.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final viewModel = context.read<DataWargaViewModel>();

      String fotoUrl = widget.warga.fotoUrl;
      if (_selectedImage != null) {
        fotoUrl = await CloudinaryService().uploadImage(
          penjualId: widget.warga.uidAkun.isNotEmpty
              ? widget.warga.uidAkun
              : widget.warga.nik,
          imageFile: _selectedImage,
          folder: 'warga_profile',
        );
      }

      await viewModel.updateWarga(
        id: widget.warga.id,
        nama: _namaController.text,
        nik: _nikController.text,
        alamat: _alamatController.text,
        rt: _rtController.text,
        rw: _rwController.text,
        jenisKelamin: _selectedGender,
        uidAkun: widget
            .warga
            .uidAkun, // Penting untuk update role di collection users
        role: _selectedRole, // Role baru (jika diubah admin)
        fotoUrl: fotoUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data warga berhasil diperbarui!'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Edit Data Warga'),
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
              // Foto Profil + picker
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: _selectedImage != null
                          ? FileImage(_selectedImage as dynamic)
                          : NetworkImage(widget.warga.fotoUrl) as ImageProvider,
                      backgroundColor: Colors.grey[200],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Kamera'),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galeri'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Warga',
                      style: AppTheme.statTitle(
                        AppTheme.primaryBlue,
                      ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _namaController,
                      label: 'Nama Lengkap',
                      icon: Icons.person,
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _nikController,
                      label: 'NIK',
                      icon: Icons.badge,
                      isNumber: true,
                    ),
                    const SizedBox(height: 16),

                    // Dropdown Gender
                    DropdownButtonFormField<String>(
                      initialValue: _selectedGender,
                      decoration: AppTheme.textFieldDecoration(
                        labelText: 'Jenis Kelamin',
                        prefixIcon: const Icon(
                          Icons.wc,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Laki-laki',
                          child: Text('Laki-laki'),
                        ),
                        DropdownMenuItem(
                          value: 'Perempuan',
                          child: Text('Perempuan'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _alamatController,
                      label: 'Alamat',
                      icon: Icons.home,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _rtController,
                            label: 'RT',
                            icon: Icons.map,
                            isNumber: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _rwController,
                            label: 'RW',
                            icon: Icons.location_city,
                            isNumber: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // --- FITUR PROMOSI JABATAN (HANYA ADMIN) ---
              if (_isAdmin) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.blue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.security, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            "Area Admin: Angkat Jabatan",
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Ubah peran warga ini dalam aplikasi:",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedRole,
                        decoration: AppTheme.textFieldDecoration(
                          labelText: 'Jabatan / Role',
                          prefixIcon: const Icon(
                            Icons.admin_panel_settings,
                            color: AppTheme.accentBlue,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'warga',
                            child: Text('Warga Biasa'),
                          ),
                          DropdownMenuItem(
                            value: 'rt',
                            child: Text('Ketua RT'),
                          ),
                          DropdownMenuItem(
                            value: 'rw',
                            child: Text('Ketua RW'),
                          ),
                          DropdownMenuItem(
                            value: 'bendahara',
                            child: Text('Bendahara'),
                          ),
                          DropdownMenuItem(
                            value: 'sekretaris',
                            child: Text('Sekretaris'),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedRole = val!),
                      ),
                    ],
                  ),
                ),
              ],

              // ------------------------------------------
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

  Future<void> _pickImage(ImageSource source) async {
    if (_isLoading) return;

    final pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = io.File(pickedFile.path);
      });
    }
  }

  // Widget Helper Input Field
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
        return null;
      },
    );
  }
}

