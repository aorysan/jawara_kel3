import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import '../theme/app_theme.dart';
import '../auth/login.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _introKey = GlobalKey<IntroductionScreenState>();

  void _onIntroEnd(BuildContext context) {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      key: _introKey,
      globalBackgroundColor: AppTheme.cardWhite,

      pages: [
        // Page 1: Welcome
        PageViewModel(
          title: "Selamat Datang",
          body:
              "di RT/RW Manager - Aplikasi pengelolaan data warga, iuran, dan kegiatan RT/RW yang mudah dan efisien.",
          image: _buildImage(Icons.home_work, AppTheme.primaryBlue),
          decoration: _getPageDecoration(),
        ),

        // Page 2: Data Warga
        PageViewModel(
          title: "Kelola Data Warga",
          body:
              "Catat dan kelola data warga dengan mudah. Lihat detail informasi, tambah data baru, dan edit informasi kapan saja.",
          image: _buildImage(Icons.people_alt_rounded, Colors.green),
          decoration: _getPageDecoration(),
        ),

        // Page 3: Keuangan
        PageViewModel(
          title: "Manajemen Keuangan",
          body:
              "Kelola iuran bulanan, catat pemasukan dan pengeluaran, serta pantau saldo keuangan RT/RW secara real-time.",
          image: _buildImage(
            Icons.account_balance_wallet_rounded,
            Colors.orange,
          ),
          decoration: _getPageDecoration(),
        ),

        // Page 4: Marketplace
        PageViewModel(
          title: "Marketplace Warga",
          body:
              "Platform jual beli khusus untuk warga RT/RW. Promosikan produk dan layanan Anda kepada sesama warga.",
          image: _buildImage(Icons.store_rounded, Colors.purple),
          decoration: _getPageDecoration(),
        ),

        // Page 5: Ready to Start
        PageViewModel(
          title: "Siap Dimulai!",
          body:
              "Semua fitur sudah siap digunakan. Mari mulai kelola RT/RW Anda dengan lebih efisien!",
          image: _buildImage(Icons.rocket_launch_rounded, AppTheme.accentBlue),
          decoration: _getPageDecoration(),
        ),
      ],

      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context),
      showSkipButton: true,
      skip: const Text(
        'Lewati',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryBlue,
        ),
      ),
      next: const Icon(Icons.arrow_forward, color: AppTheme.primaryBlue),
      done: const Text(
        'Mulai',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryBlue,
        ),
      ),

      dotsDecorator: DotsDecorator(
        size: const Size.square(10.0),
        activeSize: const Size(20.0, 10.0),
        activeColor: AppTheme.primaryBlue,
        color: AppTheme.accentBlue.withValues(alpha: 0.3),
        spacing: const EdgeInsets.symmetric(horizontal: 3.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),

      curve: Curves.easeInOut,
      controlsMargin: const EdgeInsets.all(16),
      controlsPadding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 4.0),
    );
  }

  Widget _buildImage(IconData icon, Color color) {
    return Center(
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 100, color: color),
      ),
    );
  }

  PageDecoration _getPageDecoration() {
    return PageDecoration(
      titleTextStyle: const TextStyle(
        fontSize: 28.0,
        fontWeight: FontWeight.w700,
        color: AppTheme.textBlack,
      ),
      bodyTextStyle: const TextStyle(
        fontSize: 16.0,
        color: AppTheme.textGrey,
        height: 1.5,
      ),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 16.0),
      pageColor: AppTheme.cardWhite,
      imagePadding: const EdgeInsets.only(top: 80),
      contentMargin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
