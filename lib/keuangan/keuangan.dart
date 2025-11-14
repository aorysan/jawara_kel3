import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data_warga/data_warga.dart';
import '../market/market.dart';

class Keuangan extends StatefulWidget {
  const Keuangan({super.key});

  @override
  State<Keuangan> createState() => _KeuanganState();
}

class _KeuanganState extends State<Keuangan> {
  bool showTransaksi = true;
  int _currentIndex = 2;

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
                'Keuangan',
                style: TextStyle(
                  color: Color(0xFFEFECE3),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Kelola iuran dan transaksi',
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
          children: [
            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Pemasukan',
                    'Rp 4.9jt',
                    'Bulan ini',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard('Tunggakan', 'Rp 600rb', '12 warga'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Verifikasi Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A70A9),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Verifikasi Bukti Transfer',
                  style: TextStyle(color: Color(0xFFEFECE3), fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tab Selector
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => showTransaksi = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: showTransaksi
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: showTransaksi
                              ? Border.all(color: Colors.transparent, width: 2)
                              : null,
                        ),
                        child: Text(
                          'Transaksi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF4A70A9),
                            fontSize: 14,
                            fontWeight: showTransaksi
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => showTransaksi = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: !showTransaksi
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: !showTransaksi
                              ? Border.all(color: Colors.transparent, width: 2)
                              : null,
                        ),
                        child: Text(
                          'Tunggakan',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF4A70A9),
                            fontSize: 14,
                            fontWeight: !showTransaksi
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Transaction List
            _buildTransactionItem(
              'Budi Santoso',
              '2025-11-10',
              'Rp 50,000',
              'iuran',
              'Terverifikasi',
              true,
            ),
            const SizedBox(height: 12),
            _buildTransactionItem(
              'Siti Aminah',
              '2025-11-09',
              'Rp 50,000',
              'iuran',
              'Terverifikasi',
              true,
            ),
            const SizedBox(height: 12),
            _buildTransactionItem(
              'Ahmad Hidayat',
              '2025-11-08',
              'Rp 50,000',
              'iuran',
              'Menunggu Verifikasi',
              false,
            ),
            const SizedBox(height: 12),
            _buildTransactionItem(
              'Dewi Lestari',
              '2025-11-07',
              'Rp 100,000',
              'donasi',
              'Deteksi Anomali - Perlu Review',
              false,
              isAnomaly: true,
            ),
            const SizedBox(height: 12),
            _buildTransactionItem(
              'Rudi Hartono',
              '2025-11-06',
              'Rp 50,000',
              'iuran',
              'Terverifikasi',
              true,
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
          currentPageIndex: 2,
          setIndex: (i) => setState(() => _currentIndex = i),
          getPage: (i) => i == 1 ? const DataWargaPage() : const Market(),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String amount, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFECE3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  size: 20,
                  color: Color(0xFF4A70A9),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF8FABD4),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF4A70A9), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
    String name,
    String date,
    String amount,
    String type,
    String status,
    bool isVerified, {
    bool isAnomaly = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(
                        color: Color(0xFF8FABD4),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      color: Color(0xFF4A70A9),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: type == 'donasi'
                          ? const Color(0xFF8FABD4)
                          : const Color(0xFFEFECE3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      type,
                      style: const TextStyle(color: Colors.black, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isVerified ? Icons.check_circle : Icons.access_time,
                size: 16,
                color: isAnomaly
                    ? Colors.black
                    : (isVerified
                          ? const Color(0xFF4A70A9)
                          : const Color(0xFF8FABD4)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status,
                  style: TextStyle(
                    color: isAnomaly
                        ? Colors.black
                        : (isVerified
                              ? const Color(0xFF4A70A9)
                              : const Color(0xFF8FABD4)),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
