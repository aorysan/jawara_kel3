import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'dart:async'; // For debounce
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../riwayat/riwayat.dart';
import '../../../view_models/market_viewmodel.dart';
import '../../../models/marketplace_model.dart';
import '../../../utils/formatters.dart';
import '../../../services/vegetable_cleanliness_service.dart';
import '../../../models/vegetable_cleanliness_model.dart';
import 'product_detail.dart';

class Market extends StatefulWidget {
  const Market({super.key});

  @override
  State<Market> createState() => _MarketState();
}

class _MarketState extends State<Market> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = query;
      });
    });
  }

  // FUNGSI TAMBAH PRODUK (Dialog)
  void _showAddProductDialog() {
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final deskripsiController = TextEditingController();
    final viewModel = context.read<MarketViewModel>();
    final ImagePicker picker = ImagePicker();
    final VegetableCleanlinessService cleanlinessService =
        VegetableCleanlinessService();
    final scaffoldMessenger = ScaffoldMessenger.of(context); // Simpan reference

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Ganti nama context jadi dialogContext
        String kategoriDipilih = "Sayuran";
        io.File? selectedImage;
        bool isCheckingCleanliness = false;
        VegetableCleanlinessModel? cleanlinessResult;

        // Catatan: autoCheckCleanliness harus memakai setState milik dialog (StatefulBuilder)
        // agar indikator loading dan hasil deteksi ter-update di dalam dialog.

        return StatefulBuilder(
          builder: (stateContext, setState) {
            // Definisikan fungsi di dalam builder agar menggunakan setState dialog
            Future<void> autoCheckCleanliness(io.File imageFile) async {
              setState(() {
                isCheckingCleanliness = true;
              });

              try {
                final result = await cleanlinessService.predictCleanliness(
                  imageFile,
                );

                setState(() {
                  isCheckingCleanliness = false;
                });

                if (!dialogContext.mounted) return;

                final bool? shouldContinue = await showModalBottomSheet<bool>(
                  context: dialogContext,
                  isScrollControlled: true,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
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
                        bottom:
                            MediaQuery.of(sheetContext).viewInsets.bottom + 16,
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
                              color: isBersih
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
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
                                      ? '✓ Foto dapat digunakan untuk upload produk'
                                      : '✗ Foto tidak dapat digunakan. Silakan upload foto sayuran yang bersih.',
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
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  child: const Text('Ganti Foto'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isBersih
                                      ? () => Navigator.of(
                                          dialogContext,
                                        ).pop(true)
                                      : null,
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
                  setState(() {
                    cleanlinessResult = result;
                  });
                } else {
                  setState(() {
                    selectedImage = null;
                    cleanlinessResult = null;
                  });
                }
              } catch (e) {
                setState(() {
                  isCheckingCleanliness = false;
                });
                if (!dialogContext.mounted) return;

                await showModalBottomSheet<void>(
                  context: dialogContext,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  builder: (ctx) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gagal Memeriksa Kebersihan',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          e.toString(),
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Tutup'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );

                setState(() {
                  selectedImage = null;
                });
              }
            }

            return AlertDialog(
              title: const Text("Jual Produk Baru"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tombol Pilih Kamera atau Galeri
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isCheckingCleanliness
                                ? null
                                : () async {
                                    final XFile? image = await picker.pickImage(
                                      source: ImageSource.camera,
                                      maxWidth: 800,
                                      maxHeight: 800,
                                      imageQuality: 85,
                                    );
                                    if (image != null) {
                                      final imageFile = io.File(image.path);
                                      setState(() {
                                        selectedImage = imageFile;
                                        cleanlinessResult = null;
                                      });

                                      // Cek kebersihan hanya untuk kategori Sayuran
                                      if (kategoriDipilih == "Sayuran") {
                                        await autoCheckCleanliness(imageFile);
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.camera_alt),
                            label: const Text("Kamera"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isCheckingCleanliness
                                ? null
                                : () async {
                                    final XFile? image = await picker.pickImage(
                                      source: ImageSource.gallery,
                                      maxWidth: 800,
                                      maxHeight: 800,
                                      imageQuality: 85,
                                    );
                                    if (image != null) {
                                      final imageFile = io.File(image.path);
                                      setState(() {
                                        selectedImage = imageFile;
                                        cleanlinessResult = null;
                                      });

                                      // Cek kebersihan hanya untuk kategori Sayuran
                                      if (kategoriDipilih == "Sayuran") {
                                        await autoCheckCleanliness(imageFile);
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.photo_library),
                            label: const Text("Galeri"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentBlue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Image Preview Section
                    Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.accentBlue,
                          width: 2,
                        ),
                      ),
                      child: isCheckingCleanliness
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
                          : selectedImage == null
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
                                  "Preview Foto *",
                                  style: TextStyle(
                                    color: AppTheme.accentBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Pilih dari kamera atau galeri",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                    const SizedBox(height: 10),

                    // Cleanliness Check Result (jika sudah disetujui)
                    if (cleanlinessResult != null) ...[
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
                                    "Sayuran Bersih ✓",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                  Text(
                                    "Confidence: ${((cleanlinessResult!.data?.confidence ?? 0.0) * 100).toStringAsFixed(1)}%",
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Info untuk kategori non-sayuran
                    if (selectedImage != null &&
                        kategoriDipilih != "Sayuran") ...[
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
                                "Kategori $kategoriDipilih - Tidak perlu validasi kebersihan",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    TextField(
                      controller: namaController,
                      enabled: kategoriDipilih == "Sayuran"
                          ? cleanlinessResult != null
                          : selectedImage != null,
                      decoration: const InputDecoration(
                        labelText: "Nama Produk",
                      ),
                    ),
                    TextField(
                      controller: hargaController,
                      enabled: kategoriDipilih == "Sayuran"
                          ? cleanlinessResult != null
                          : selectedImage != null,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Harga (Rp)",
                      ),
                    ),
                    TextField(
                      controller: deskripsiController,
                      enabled: kategoriDipilih == "Sayuran"
                          ? cleanlinessResult != null
                          : selectedImage != null,
                      decoration: const InputDecoration(
                        labelText: "Deskripsi Singkat",
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: kategoriDipilih,
                      decoration: const InputDecoration(labelText: "Kategori"),
                      items:
                          ["Sayuran", "Makanan", "Minuman", "Jasa", "Kebutuhan"]
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                      onChanged: (v) {
                        setState(() {
                          final oldKategori = kategoriDipilih;
                          kategoriDipilih = v!;

                          // Jika ganti dari Sayuran ke kategori lain, reset validasi
                          if (oldKategori == "Sayuran" && v != "Sayuran") {
                            cleanlinessResult = null;
                          }

                          // Jika ganti ke Sayuran dan ada gambar, otomatis cek kebersihan
                          if (v == "Sayuran" &&
                              selectedImage != null &&
                              cleanlinessResult == null) {
                            // Trigger auto check
                            Future.microtask(() async {
                              await autoCheckCleanliness(selectedImage!);
                            });
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  onPressed:
                      (kategoriDipilih == "Sayuran" &&
                              cleanlinessResult == null) ||
                          selectedImage == null
                      ? null
                      : () async {
                          if (namaController.text.isEmpty ||
                              hargaController.text.isEmpty) {
                            scaffoldMessenger.showSnackBar(
                              const SnackBar(
                                content: Text("Nama dan harga wajib diisi!"),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }

                          final user = FirebaseAuth.instance.currentUser;
                          if (user == null) {
                            scaffoldMessenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Anda harus login sebelum menjual produk.",
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }

                          try {
                            final penjualId = user.uid;

                            // Ambil nama user dari Firestore
                            String namaPenjual = 'User';
                            try {
                              final userDoc = await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(penjualId)
                                  .get();
                              if (userDoc.exists) {
                                namaPenjual =
                                    userDoc.data()?['nama_lengkap'] ?? 'User';
                              }
                            } catch (e) {
                              // Fallback jika gagal ambil nama
                              namaPenjual =
                                  user.email?.split('@').first ?? 'User';
                            }

                            await viewModel.tambahProduk(
                              penjualId: penjualId,
                              namaPenjual: namaPenjual,
                              namaProduk: namaController.text,
                              deskripsi: deskripsiController.text,
                              harga: int.parse(hargaController.text),
                              kategori: kategoriDipilih,
                              imageFile: selectedImage!,
                            );
                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);
                            scaffoldMessenger.showSnackBar(
                              const SnackBar(
                                content: Text("Produk berhasil dijual!"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            scaffoldMessenger.showSnackBar(
                              SnackBar(
                                content: Text("Gagal menambahkan produk: $e"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: const Text("Jual Sekarang"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(title: 'Marketplace'),

          body: StreamBuilder<List<MarketplaceModel>>(
            stream: viewModel.produkList,
            builder: (context, snapshot) {
              final List<MarketplaceModel> allProduk = snapshot.data ?? [];
              final filteredProduk = viewModel.filterProdukList(
                allProduk,
                _searchQuery, // Use debounced query
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged, // Use debounce callback
                      decoration: InputDecoration(
                        hintText: 'Cari produk...',
                        hintStyle: const TextStyle(color: AppTheme.accentBlue),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppTheme.accentBlue,
                        ),
                        filled: true,
                        fillColor: AppTheme.cardWhite,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Category Filter
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: viewModel.categories.length,
                        itemBuilder: (context, index) {
                          final category = viewModel.categories[index];
                          final isSelected =
                              category == viewModel.selectedCategory;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () =>
                                  viewModel.setSelectedCategory(category),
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

                    // Products Grid (Dinamis)
                    if (filteredProduk.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: Text("Produk tidak ditemukan"),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.75,
                            ),
                        itemCount: filteredProduk.length,
                        itemBuilder: (context, index) {
                          return _buildProductCard(
                            filteredProduk[index],
                            viewModel,
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),

          // FAB UNTUK JUAL PRODUK
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddProductDialog,
            backgroundColor: AppTheme.primaryBlue,
            icon: const Icon(Icons.store, color: Colors.white),
            label: const Text(
              "Jual Produk",
              style: TextStyle(color: Colors.white),
            ),
          ),

          bottomNavigationBar: AppTheme.buildBottomNavigationBar(
            context: context,
            currentIndex: viewModel.currentIndex,
            onTap: (index) => AppTheme.handlePageNavigation(
              context: context,
              index: index,
              currentPageIndex: 3,
              setIndex: (i) => viewModel.setCurrentIndex(i),
              getPage: (i) => i == 1
                  ? const DataWargaPage()
                  : i == 2
                  ? const Keuangan()
                  : const Riwayat(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductCard(
    MarketplaceModel product,
    MarketViewModel viewModel,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetail(product: product),
          ),
        );
      },
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image (Dari URL Backend)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                ),
                // Menampilkan Gambar dari Internet
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  child: Image.network(
                    product.fotoUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: Icon(Icons.image, color: Colors.grey),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.broken_image, color: Colors.red),
                      );
                    },
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.namaProduk,
                    style: const TextStyle(
                      color: AppTheme.textBlack,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1, // Ubah jadi 1 baris biar rapi
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Price
                  Text(
                    Formatters.formatRupiah(product.harga),
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Seller & Rating
                  Row(
                    children: [
                      const Icon(Icons.star, size: 12, color: Colors.amber),
                      Text(
                        " ${product.rating}",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "• ${product.namaPenjual}",
                          style: const TextStyle(
                            color: AppTheme.accentBlue,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Category Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      product.kategori,
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
