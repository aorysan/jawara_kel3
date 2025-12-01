import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class DetailWargaPage extends StatelessWidget {
  // Kita terima data-data ini dari halaman sebelumnya
  final String nama;
  final String alamat;
  final String status;
  final Color statusColor;
  final String nik;
  final String pekerjaan;
  final String noHp;

  const DetailWargaPage({
    super.key,
    required this.nama,
    required this.alamat,
    required this.status,
    required this.statusColor,
    required this.nik,
    required this.pekerjaan,
    required this.noHp,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        title: const Text(
          'Detail Warga',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.paddingHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bagian Header Profil
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  AppTheme.buildCircleAvatar(icon: Icons.person, size: 80),
                  const SizedBox(height: 16),
                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(alamat, style: AppTheme.bodyText),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bagian Informasi Detail
            Text(
              'Informasi Pribadi',
              style: AppTheme.statTitle(
                AppTheme.primaryBlue,
              ).copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),

            // Kita buat container besar untuk list info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  _buildInfoRow('NIK', nik),
                  const Divider(),
                  _buildInfoRow('Pekerjaan', pekerjaan),
                  const Divider(),
                  _buildInfoRow('No. Handphone', noHp),
                  const Divider(),
                  _buildInfoRow('Keluarga', '-'),
                  const Divider(),
                  _buildInfoRow(
                    'Jenis Kelamin',
                    'Laki-laki',
                  ), // Contoh hardcode
                  const Divider(),
                  _buildInfoRow('Agama', 'Islam'), // Contoh hardcode
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper kecil biar kodingan rapi
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
