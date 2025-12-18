import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../../view_models/login_viewmodel.dart';
import '../../auth_gate.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 1. Controllers untuk input
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Fungsi untuk menangani Login
  Future<void> _handleLogin() async {
    final viewModel = context.read<LoginViewModel>();

    final success = await viewModel.login(
      _emailController.text,
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthGate()),
        (route) => false,
      );
    } else {
      // Jika gagal, tampilkan error dari ViewModel
      if (viewModel.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Sandi atau email yang Anda masukkan salah"),
            backgroundColor: Colors.red,
          ),
        );
        viewModel.clearError();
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
      backgroundColor: AppTheme.primaryBlue,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
            return SingleChildScrollView(
              physics: keyboardOpen
                  ? const ClampingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom:
                    AppTheme.spacingLarge +
                    MediaQuery.of(context).viewInsets.bottom,
              ),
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
                              iconColor: AppTheme.primaryBlue,
                              backgroundColor: AppTheme.cardWhite,
                              size: AppTheme.iconSizeLarge,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'KampungKu',
                              textAlign: TextAlign.center,
                              style: AppTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Sistem Manajemen Data dan Kegiatan Warga',
                              textAlign: TextAlign.center,
                              style: AppTheme.bodyText.copyWith(
                                color: AppTheme.cardWhite,
                              ),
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
                                label: 'Email',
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

                              // Login button dengan Loading State dari ViewModel
                              Consumer<LoginViewModel>(
                                builder: (context, viewModel, child) {
                                  return ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primaryBlue,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: viewModel.isLoading
                                        ? null
                                        : _handleLogin,
                                    child: viewModel.isLoading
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
                                  );
                                },
                              ),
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

