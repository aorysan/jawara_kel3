import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';
import '../riwayat/riwayat.dart';
import 'jual_produk.dart';
import '../../auth_gate.dart';
import '../../view_models/market_viewmodel.dart';
import '../../models/marketplace_model.dart';
import '../../utils/formatters.dart';
import '../../utils/auth_helper.dart';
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

  Future<void> _handleLogout() async {
    AuthHelper.clearCache();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (route) => false,
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = query;
      });
    });
  }

  void _navigateToJualProduk() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const JualProdukPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppTheme.buildTitleBar(
            title: 'Marketplace',
            onAvatarTap: () {
              AppTheme.showLogoutConfirmation(
                context: context,
                onConfirm: _handleLogout,
              );
            },
          ),
          body: StreamBuilder<List<MarketplaceModel>>(
            stream: viewModel.produkList,
            builder: (context, snapshot) {
              final List<MarketplaceModel> allProduk = snapshot.data ?? [];
              final filteredProduk = viewModel.filterProdukList(
                allProduk,
                _searchQuery,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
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

                    // Products Grid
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

          // FAB untuk Jual Produk
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _navigateToJualProduk,
            backgroundColor: AppTheme.primaryBlue,
            icon: const Icon(Icons.store, color: Colors.white),
            label: const Text(
              'Jual Produk',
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
            // Product Image
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                ),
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
                    maxLines: 1,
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
