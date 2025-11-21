import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan sudah ada (flutter pub add intl)
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../riwayat/riwayat.dart';

// IMPORT BACKEND
import '../../services/marketplace_service.dart';
import '../../models/marketplace_model.dart';

class Market extends StatefulWidget {
  const Market({super.key});

  @override
  State<Market> createState() => _MarketState();
}

class _MarketState extends State<Market> {
  int _currentIndex = 3;
  String selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  // PANGGIL SERVICE
  final MarketplaceService _marketService = MarketplaceService();

  // Kategori yang tersedia
  final List<String> categories = [
    'Semua',
    'Makanan',
    'Minuman',
    'Jasa',
    'Kebutuhan',
  ];

  // Helper Format Rupiah
  String formatRupiah(int number) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // FUNGSI TAMBAH PRODUK (Dialog)
  void _showAddProductDialog() {
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final deskripsiController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        String kategoriDipilih = "Makanan"; // Default

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Jual Produk Baru"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: "Nama Produk",
                      ),
                    ),
                    TextField(
                      controller: hargaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Harga (Rp)",
                      ),
                    ),
                    TextField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(
                        labelText: "Deskripsi Singkat",
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: kategoriDipilih,
                      decoration: const InputDecoration(labelText: "Kategori"),
                      items: ["Makanan", "Minuman", "Jasa", "Kebutuhan"]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => kategoriDipilih = v!),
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
                  onPressed: () async {
                    if (namaController.text.isNotEmpty &&
                        hargaController.text.isNotEmpty) {
                      // Simpan ke Firebase
                      await _marketService.tambahProduk(
                        penjualId:
                            "user_current", // Nanti diganti user login asli
                        namaPenjual: "Saya Sendiri", // Sementara hardcode
                        namaProduk: namaController.text,
                        deskripsi: deskripsiController.text,
                        harga: int.parse(hargaController.text),
                        kategori:
                            kategoriDipilih, // Backend akan generate gambar sesuai ini
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Produk berhasil dijual!"),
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
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppTheme.buildTitleBar(title: 'Marketplace'),

      // STREAM BUILDER UTAMA
      body: StreamBuilder<List<MarketplaceModel>>(
        stream: _marketService.getProdukList(),
        builder: (context, snapshot) {
          // Handle Loading & Error

          final List<MarketplaceModel> allProduk = snapshot.data ?? [];

          // LOGIKA FILTER
          final filteredProduk = allProduk.where((produk) {
            // 1. Filter Search
            bool matchSearch = true;
            if (_searchController.text.isNotEmpty) {
              matchSearch = produk.namaProduk.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              );
            }
            // 2. Filter Kategori (Backend saya pakai bahasa inggris 'food', UI 'Makanan'. Kita sesuaikan simpel aja)
            // Agar mudah, saat save tadi kita simpan string "Makanan" langsung ke database.
            bool matchCategory = true;
            if (selectedCategory != 'Semua') {
              matchCategory = produk.kategori == selectedCategory;
            }

            return matchSearch && matchCategory;
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() {}), // Refresh saat ngetik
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
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = category == selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => selectedCategory = category),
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
                      return _buildProductCard(filteredProduk[index]);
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
        label: const Text("Jual Produk", style: TextStyle(color: Colors.white)),
      ),

      bottomNavigationBar: AppTheme.buildBottomNavigationBar(
        context: context,
        currentIndex: _currentIndex,
        onTap: (index) => AppTheme.handlePageNavigation(
          context: context,
          index: index,
          currentPageIndex: 3,
          setIndex: (i) => setState(() => _currentIndex = i),
          getPage: (i) => i == 1
              ? const DataWargaPage()
              : i == 2
              ? const Keuangan()
              : const Riwayat(),
        ),
      ),
    );
  }

  // CARD PRODUK DINAMIS
  Widget _buildProductCard(MarketplaceModel product) {
    return Container(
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
                  formatRupiah(product.harga),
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
    );
  }
}
