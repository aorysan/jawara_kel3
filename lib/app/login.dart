import 'package:flutter/material.dart';
import '../app/theme/app_theme.dart';
import '../app/dashboard/dashboard.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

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
                      // Header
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

                              // Email field
                              const _LabeledBox(
                                label: 'Email / Username',
                                hint: 'Masukkan email atau username',
                              ),
                              const SizedBox(height: 12),

                              // Password field
                              const _LabeledBox(
                                label: 'Password',
                                hint: 'Masukkan password',
                                obscureText: true,
                              ),
                              const SizedBox(height: 18),

                              // Login button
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
                                onPressed: () {
                                  // Navigate to dashboard and replace the login page
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          Scaffold(body: Dashboard()),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Masuk',
                                  style: AppTheme.bodyText.copyWith(
                                    color: AppTheme.backgroundColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // divider with 'atau'
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppTheme.accentBlue.withValues(
                                        alpha: 0.7,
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
                                      color: AppTheme.accentBlue.withValues(
                                        alpha: 0.7,
                                      ),
                                      thickness: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Biometric options
                              _BiometricButton(
                                icon: Icons.fingerprint,
                                label: 'Masuk dengan Sidik Jari',
                                onPressed: () {},
                              ),
                              const SizedBox(height: AppTheme.spacingSmall),
                              _BiometricButton(
                                icon: Icons.face,
                                label: 'Masuk dengan Pengenalan Wajah',
                                onPressed: () {},
                              ),

                              const Spacer(),

                              Center(
                                child: TextButton(
                                  onPressed: () {},
                                  child: Text(
                                    'Lupa Password?',
                                    style: AppTheme.statTitle(
                                      AppTheme.primaryBlue,
                                    ).copyWith(fontSize: 16),
                                  ),
                                ),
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

class _LabeledBox extends StatelessWidget {
  final String label;
  final String hint;
  final bool obscureText;

  const _LabeledBox({
    required this.label,
    required this.hint,
    this.obscureText = false,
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
            obscureText: obscureText,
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

// Widget helper untuk tombol biometric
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
