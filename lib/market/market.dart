import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../keuangan/keuangan.dart';

class Market extends StatefulWidget {
  const Market({super.key});

  @override
  State<Market> createState() => _MarketState();
}

class _MarketState extends State<Market> {
  int _currentIndex = 3;
  String selectedCategory = 'Semua';

  final List<String> categories = [
    'Semua',
    'Makanan',
    'Minuman',
    'Jasa',
    'Kebutuhan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFECE3),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF4A70A9),
        title: Container(
          padding: const EdgeInsets.all(5),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Marketplace',
                style: TextStyle(
                  color: Color(0xFFEFECE3),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Jual beli produk warga',
                style: TextStyle(
                  color: Color(0xFF8FABD4),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                hintStyle: const TextStyle(color: Color(0xFF8FABD4)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF8FABD4)),
                filled: true,
                fillColor: Colors.white,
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
                      onTap: () => setState(() => selectedCategory = category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF4A70A9)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF8FABD4),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF4A70A9),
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
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.75,
              children: [
                _buildProductCard(
                  'Nasi Goreng Spesial',
                  'Rp 15,000',
                  'Bu Siti - Blok A',
                  'Makanan',
                ),
                _buildProductCard(
                  'Es Teh Manis',
                  'Rp 3,000',
                  'Warung Pak Budi',
                  'Minuman',
                ),
                _buildProductCard(
                  'Cuci Motor',
                  'Rp 10,000',
                  'Pak Ahmad - Blok B',
                  'Jasa',
                ),
                _buildProductCard(
                  'Ayam Goreng',
                  'Rp 20,000',
                  'Bu Dewi - Blok C',
                  'Makanan',
                ),
                _buildProductCard(
                  'Jus Alpukat',
                  'Rp 8,000',
                  'Warung Ibu Ani',
                  'Minuman',
                ),
                _buildProductCard(
                  'Service AC',
                  'Rp 50,000',
                  'Pak Rudi - Blok D',
                  'Jasa',
                ),
                _buildProductCard(
                  'Soto Ayam',
                  'Rp 12,000',
                  'Bu Fitri - Blok A',
                  'Makanan',
                ),
                _buildProductCard(
                  'Kopi Susu',
                  'Rp 5,000',
                  'Kopi Corner',
                  'Minuman',
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppTheme.buildBottomNavigationBar(
        context: context,
        currentIndex: _currentIndex,
        onTap: (index) => AppTheme.handlePageNavigation(
          context: context,
          index: index,
          currentPageIndex: 3,
          setIndex: (i) => setState(() => _currentIndex = i),
          getPage: (i) => i == 1 ? const DataWargaPage() : const Keuangan(),
        ),
      ),
    );
  }

  Widget _buildProductCard(
    String name,
    String price,
    String seller,
    String category,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
          // Product Image Placeholder
          Container(
            height: 120,
            decoration: const BoxDecoration(
              color: Color(0xFFEFECE3),
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: const Center(
              child: Icon(Icons.image, size: 50, color: Color(0xFF8FABD4)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Price
                Text(
                  price,
                  style: const TextStyle(
                    color: Color(0xFF4A70A9),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Seller
                Text(
                  seller,
                  style: const TextStyle(
                    color: Color(0xFF8FABD4),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Category Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFECE3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      color: Color(0xFF4A70A9),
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
