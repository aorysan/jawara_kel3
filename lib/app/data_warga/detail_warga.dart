import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../../services/warga_service.dart';
import '../../../models/warga_model.dart';

class DetailWargaPage extends StatelessWidget {
  // Kita terima object WargaModel langsung agar datanya lengkap
  final WargaModel warga;

  const DetailWargaPage({super.key, required this.warga});

  @override
  Widget build(BuildContext context) {
    // Inisialisasi Service untuk ambil data keluarga
    final WargaService wargaService = WargaService();

    // Tentukan warna status berdasarkan string status
    Color getStatusColor(String status) {
      if (status.toLowerCase() == 'aktif') return Colors.green;
      if (status.toLowerCase().contains('tunggakan')) return Colors.red;
      return Colors.orange;
    }

    final statusColor = getStatusColor(warga.status);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryBlue, AppTheme.accentBlue],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        title: const Text(
          'Detail Warga',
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
            // Bagian Header Profil
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: NetworkImage(warga.fotoUrl),
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    warga.nama,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    warga.alamat,
                    style: AppTheme.bodyText,
                    textAlign: TextAlign.center,
                  ),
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
                      warga.status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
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

            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                children: [
                  _buildInfoRow('NIK', warga.nik),
                  const Divider(),
                  _buildInfoRow('No. KK', warga.noKK), // Menampilkan No KK
                  const Divider(),
                  _buildInfoRow('Email', warga.email),
                  const Divider(),
                  _buildInfoRow('RT/RW', '${warga.rt}/${warga.rw}'),
                  const Divider(),
                  _buildInfoRow('Jenis Kelamin', warga.jenisKelamin),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // --- BAGIAN DAFTAR KELUARGA (BARU) ---
            Text(
              'Anggota Keluarga (Satu KK)',
              style: AppTheme.statTitle(
                AppTheme.primaryBlue,
              ).copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),

            // StreamBuilder untuk menampilkan keluarga secara Realtime
            StreamBuilder<List<WargaModel>>(
              stream: wargaService
                  .getWargaList(), // Kita ambil semua dulu lalu filter (atau buat query khusus di service)
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Text("Gagal memuat data keluarga.");
                }

                final allWarga = snapshot.data ?? [];

                // Filter: Cari warga yang No KK-nya SAMA dengan warga yang sedang dilihat
                final keluarga = allWarga
                    .where((w) => w.noKK == warga.noKK && w.noKK.isNotEmpty)
                    .toList();

                if (keluarga.isEmpty ||
                    (keluarga.length == 1 && keluarga.first.id == warga.id)) {
                  // Jika cuma sendirian atau data kosong
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.cardDecoration(),
                    child: const Center(
                      child: Text(
                        "Belum ada anggota keluarga lain terdaftar.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                return Column(
                  children: keluarga.map((anggota) {
                    // Tandai jika ini adalah profil yang sedang dilihat
                    final isMe = anggota.id == warga.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: AppTheme.cardDecoration(),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(anggota.fotoUrl),
                        ),
                        title: Text(
                          anggota.nama,
                          style: TextStyle(
                            fontWeight: isMe
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(anggota.nik),
                        trailing: isMe
                            ? const Chip(
                                label: Text(
                                  "Ini",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: AppTheme.primaryBlue,
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                              )
                            : const Icon(
                                Icons.arrow_forward_ios,
                                size: 14,
                                color: Colors.grey,
                              ),
                        onTap: isMe
                            ? null
                            : () {
                                // Navigasi ke detail anggota keluarga (Recursion)
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        DetailWargaPage(warga: anggota),
                                  ),
                                );
                              },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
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
          Text(label, style: const TextStyle(color: Colors.grey)),
          Expanded(
            // Pakai Expanded biar teks panjang tidak overflow
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textBlack,
                fontWeight: FontWeight.w500,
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

