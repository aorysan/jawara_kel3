import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFECE3),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4A70A9),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'RT/RW Manager',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 24,
                                fontFamily: 'Arimo',
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Sistem Manajemen RT/RW Digital',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF4A70A9),
                                fontSize: 16,
                                fontFamily: 'Arimo',
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main white card
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Masuk ke Akun Anda',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontFamily: 'Arimo',
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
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
                                  backgroundColor: const Color(0xFF4A70A9),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {},
                                child: const Text(
                                  'Masuk',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFEFECE3),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // divider with 'atau'
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: const Color.fromRGBO(
                                        143,
                                        171,
                                        212,
                                        0.7,
                                      ),
                                      thickness: 1.2,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'atau',
                                    style: TextStyle(
                                      color: Color(0xFF4A70A9),
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Divider(
                                      color: const Color.fromRGBO(
                                        143,
                                        171,
                                        212,
                                        0.7,
                                      ),
                                      thickness: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Biometric options
                              OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFF8FABD4),
                                    width: 1.7,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.fingerprint,
                                      color: Color(0xFF4A70A9),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Masuk dengan Sidik Jari',
                                      style: TextStyle(
                                        color: Color(0xFF4A70A9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFF8FABD4),
                                    width: 1.7,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.face, color: Color(0xFF4A70A9)),
                                    SizedBox(width: 12),
                                    Text(
                                      'Masuk dengan Pengenalan Wajah',
                                      style: TextStyle(
                                        color: Color(0xFF4A70A9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Spacer(),

                              Center(
                                child: TextButton(
                                  onPressed: () {},
                                  child: const Text(
                                    'Lupa Password?',
                                    style: TextStyle(
                                      color: Color(0xFF4A70A9),
                                      fontSize: 16,
                                    ),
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
    Key? key,
    required this.label,
    required this.hint,
    this.obscureText = false,
  }) : super(key: key);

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
