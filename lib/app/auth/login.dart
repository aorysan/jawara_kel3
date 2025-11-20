import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import '../theme/app_theme.dart';
import '../dashboard/dashboard.dart';
import '../../services/auth_service.dart'; // Pastikan path ini benar sesuai folder kamu

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 1. Siapkan Controller untuk menangkap input
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 2. Panggil Service Backend
  final AuthService _authService = AuthService();

  // 3. Status Loading (biar tombol muter saat proses login)
  bool _isLoading = false;

  // Fungsi untuk menangani Login
  Future<void> _handleLogin() async {
    // Validasi input kosong
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan Password tidak boleh kosong')),
      );
      return;
    }

    setState(() {
      _isLoading = true; // Mulai loading
    });

    try {
      // PANGGIL BACKEND FIREBASE DI SINI
      await _authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Jika sukses, pindah ke Dashboard
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => Scaffold(body: Dashboard())),
        );
      }
    } catch (e) {
      // Jika gagal, tampilkan pesan error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal Login: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // Selesai loading
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingLarge),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header (Sama seperti sebelumnya)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spacingLarge,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppTheme.buildCircleAvatar(
                              icon: Icons.home_work,
                              backgroundColor: AppTheme.primaryBlue,
                              size: AppTheme.iconSizeLarge,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'RT/RW Manager',
                              textAlign: TextAlign.center,
                              style: AppTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Sistem Manajemen RT/RW Digital',
                              textAlign: TextAlign.center,
                              style: AppTheme.subtitle,
                            ),
                          ],
                        ),
                      ),

                      // Main white card
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppTheme.cardWhite,
                            borderRadius: AppTheme.cardTopRadius,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingLarge,
                            vertical: AppTheme.paddingVertical,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Masuk ke Akun Anda',
                                style: AppTheme.bodyText.copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 16),

                              // Email field (Dihubungkan dengan Controller)
                              _LabeledBox(
                                label: 'Email / Username',
                                hint: 'Masukkan email',
                                controller: _emailController, // Pass controller
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 12),

                              // Password field (Dihubungkan dengan Controller)
                              _LabeledBox(
                                label: 'Password',
                                hint: 'Masukkan password',
                                obscureText: true,
                                controller:
                                    _passwordController, // Pass controller
                              ),
                              const SizedBox(height: 18),

                              // Login button dengan Loading State
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryBlue,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: _isLoading
                                    ? null
                                    : _handleLogin, // Disable jika loading
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Masuk',
                                        style: AppTheme.bodyText.copyWith(
                                          color: AppTheme.backgroundColor,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 14),

                              // ... (Sisa kode UI Divider dan Biometric sama) ...
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppTheme.accentBlue.withOpacity(
                                        0.7,
                                      ),
                                      thickness: 1.2,
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spacingMedium),
                                  Text(
                                    'atau',
                                    style: AppTheme.statTitle(
                                      AppTheme.primaryBlue,
                                    ).copyWith(fontSize: 16),
                                  ),
                                  const SizedBox(width: AppTheme.spacingMedium),
                                  Expanded(
                                    child: Divider(
                                      color: AppTheme.accentBlue.withOpacity(
                                        0.7,
                                      ),
                                      thickness: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              _BiometricButton(
                                icon: Icons.fingerprint,
                                label: 'Masuk dengan Sidik Jari',
                                onPressed: () {},
                              ),
                              const SizedBox(height: AppTheme.spacingSmall),

                              const Spacer(),
                              // ...
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ==========================================
// MODIFIKASI WIDGET _LabeledBox
// Agar bisa menerima Controller
// ==========================================
class _LabeledBox extends StatelessWidget {
  final String label;
  final String hint;
  final bool obscureText;
  final TextEditingController controller; // Tambahan 1
  final TextInputType? keyboardType; // Tambahan 2

  const _LabeledBox({
    required this.label,
    required this.hint,
    required this.controller, // Wajib diisi
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontFamily: 'Arimo',
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F5),
            border: Border.all(color: const Color(0xFF8FABD4), width: 1.72),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller, // Pasang controller disini
            obscureText: obscureText,
            keyboardType: keyboardType,
            decoration: InputDecoration.collapsed(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFF717182),
                fontSize: 16,
                fontFamily: 'Arimo',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Widget Biometric tetap sama
class _BiometricButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _BiometricButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppTheme.accentBlue, width: 1.7),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: AppTheme.spacingMedium),
          Text(label, style: AppTheme.statTitle(AppTheme.primaryBlue)),
        ],
      ),
    );
  }
}
