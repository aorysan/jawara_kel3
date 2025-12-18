import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../models/keuangan_model.dart';
import '../../utils/formatters.dart';

class DetailKeuanganPage extends StatelessWidget {
  final KeuanganModel keuangan;

  const DetailKeuanganPage({super.key, required this.keuangan});

  @override
  Widget build(BuildContext context) {
    // Tentukan warna status
    Color getStatusColor(String status) {
      if (status.toLowerCase() == 'lunas') return Colors.green;
      if (status.toLowerCase() == 'pending') return Colors.orange;
      if (status.toLowerCase() == 'ditolak') return Colors.red;
      return Colors.grey;
    }

    final statusColor = getStatusColor(keuangan.status);
    final isIncome = keuangan.jenis == 'pemasukan';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        title: const Text(
          'Detail Transaksi',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.paddingHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card dengan nominal besar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  Icon(
                    isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 48,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    keuangan.judul,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Formatters.formatRupiah(keuangan.nominal),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      keuangan.status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Informasi Detail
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
                children: [
                  _buildInfoRow('Nama Warga', keuangan.namaWarga),
                  const Divider(),
                  _buildInfoRow('Jenis', keuangan.jenis.toUpperCase()),
                  const Divider(),
                  _buildInfoRow('Kategori', keuangan.kategori.toUpperCase()),
                  const Divider(),
                  _buildInfoRow('Periode/Bulan', keuangan.bulan),
                  const Divider(),
                  _buildInfoRow(
                    'Metode Pembayaran',
                    keuangan.metode.toUpperCase(),
                  ),
                  const Divider(),
                  _buildInfoRow(
                    'Tanggal Bayar',
                    Formatters.formatDate(keuangan.tanggalBayar),
                  ),
                  const Divider(),
                  _buildInfoRow(
                    'Nominal',
                    Formatters.formatRupiah(keuangan.nominal),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Keterangan tambahan jika ada
            if (keuangan.kategori != 'iuran') ...[
              Text(
                'Catatan',
                style: AppTheme.statTitle(
                  AppTheme.primaryBlue,
                ).copyWith(fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.cardDecoration(),
                child: Text(
                  keuangan.kategori == 'belanja'
                      ? 'Transaksi pengeluaran untuk belanja kebutuhan RT/RW'
                      : keuangan.kategori == 'donasi'
                      ? 'Transaksi pemasukan dari donasi warga'
                      : 'Transaksi ${keuangan.jenis}',
                  style: const TextStyle(color: AppTheme.textGrey),
                ),
              ),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textBlack,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

