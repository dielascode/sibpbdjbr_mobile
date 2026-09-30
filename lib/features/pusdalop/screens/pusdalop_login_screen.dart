import 'package:flutter/material.dart';

import '../../../core/widgets/app_text_field.dart';
import 'pusdalop_dashboard_screen.dart';

class PusdalopLoginScreen extends StatefulWidget {
  const PusdalopLoginScreen({super.key});

  @override
  State<PusdalopLoginScreen> createState() =>
      _PusdalopLoginScreenState();
}

class _PusdalopLoginScreenState
    extends State<PusdalopLoginScreen> {
  // ==========================================================
  // FORM
  // ==========================================================

  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  // ==========================================================
  // CONTROLLER
  // ==========================================================

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  // ==========================================================
  // STATE
  // ==========================================================

  bool _obscurePassword = true;

  bool _rememberMe = false;

  bool _isLoading = false;

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // ==========================================================
  // LOGIN
  // ==========================================================

  Future<void> _login() async {
    // Jalankan validasi Form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Tutup keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    // ========================================================
    // SIMULASI LOGIN
    // ========================================================
    //
    // Nanti bagian ini bisa diganti:
    //
    // final response = await authService.login(
    //   email: _emailController.text.trim(),
    //   password: _passwordController.text,
    // );
    //
    // ========================================================

    await Future.delayed(
      const Duration(milliseconds: 800),
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    // ========================================================
    // LOGIN BERHASIL
    // ========================================================

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const PusdalopDashboardScreen(),
      ),
    );
  }

  // ==========================================================
  // FORGOT PASSWORD
  // ==========================================================

  void _forgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur lupa password akan tersedia setelah backend aktif.',
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    final screenWidth = mediaQuery.size.width;

    final screenHeight = mediaQuery.size.height;

    final horizontalPadding =
    screenWidth < 360 ? 20.0 : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),

              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),

                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),

                  child: Column(
                    children: [
                      // ==================================================
                      // TOP SPACING
                      // ==================================================

                      SizedBox(
                        height: screenHeight * 0.07,
                      ),

                      // ==================================================
                      // LOGO
                      // ==================================================

                      _buildLogo(),

                      const SizedBox(height: 14),

                      // ==================================================
                      // TITLE
                      // ==================================================

                      _buildTitle(),

                      const SizedBox(height: 6),

                      // ==================================================
                      // DESCRIPTION
                      // ==================================================

                      _buildDescription(),

                      const SizedBox(height: 22),

                      // ==================================================
                      // LOGIN CARD
                      // ==================================================

                      _buildLoginCard(),

                      const SizedBox(height: 22),

                      // ==================================================
                      // FOOTER
                      // ==================================================

                      _buildFooter(),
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

  // ==========================================================
  // LOGO
  // ==========================================================

  Widget _buildLogo() {
    return Container(
      width: 56,
      height: 56,

      decoration: BoxDecoration(
        color: const Color(0xFF173E65),
        borderRadius: BorderRadius.circular(13),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173E65)
                .withOpacity(.18),

            blurRadius: 12,

            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: const Center(
        child: Icon(
          Icons.cell_tower_rounded,
          color: Colors.white,
          size: 29,
        ),
      ),
    );
  }

  // ==========================================================
  // TITLE
  // ==========================================================

  Widget _buildTitle() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),

          decoration: BoxDecoration(
            color: const Color(0xFFFFE5D0),
            borderRadius: BorderRadius.circular(5),
          ),

          child: const Text(
            'BPBD KABUPATEN JEMBER',
            style: TextStyle(
              fontSize: 7,
              fontWeight: FontWeight.w800,
              color: Color(0xFFE66E12),
              letterSpacing: .5,
            ),
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Masuk Pusdalops',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Color(0xFF173E65),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // DESCRIPTION
  // ==========================================================

  Widget _buildDescription() {
    return const Text(
      'Kelola laporan kejadian dan koordinasi\n'
          'penanganan secara real-time.',

      textAlign: TextAlign.center,

      style: TextStyle(
        fontSize: 9,
        height: 1.5,
        color: Color(0xFF7A899A),
      ),
    );
  }

  // ==========================================================
  // LOGIN CARD
  // ==========================================================

  Widget _buildLoginCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(13),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.08),

            blurRadius: 20,

            offset: const Offset(0, 7),
          ),
        ],
      ),

      child: Form(
        key: _formKey,

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            // ==================================================
            // EMAIL
            // ==================================================

            AppTextField(
              label: 'Email',

              hintText: 'nama@jemberkab.go.id',

              controller: _emailController,

              prefixIcon:
              Icons.email_outlined,

              keyboardType:
              TextInputType.emailAddress,

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Email wajib diisi';
                }

                if (!value.contains('@')) {
                  return 'Format email tidak valid';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            // ==================================================
            // PASSWORD
            // ==================================================

            AppTextField(
              label: 'Password',

              hintText: '••••••••••',

              controller: _passwordController,

              prefixIcon:
              Icons.lock_outline_rounded,

              obscureText:
              _obscurePassword,

              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword =
                    !_obscurePassword;
                  });
                },

                icon: Icon(
                  _obscurePassword
                      ? Icons
                      .visibility_off_outlined
                      : Icons
                      .visibility_outlined,

                  size: 17,

                  color:
                  const Color(0xFF7E91A5),
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Password wajib diisi';
                }

                if (value.length < 6) {
                  return 'Password minimal 6 karakter';
                }

                return null;
              },
            ),

            const SizedBox(height: 5),

            // ==================================================
            // REMEMBER ME + FORGOT PASSWORD
            // ==================================================

            Row(
              children: [
                SizedBox(
                  width: 25,
                  height: 25,

                  child: Checkbox(
                    value: _rememberMe,

                    onChanged: (value) {
                      setState(() {
                        _rememberMe =
                            value ?? false;
                      });
                    },

                    activeColor:
                    const Color(0xFF173E65),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(4),
                    ),

                    side: const BorderSide(
                      color: Color(0xFFB9C5D1),
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                const Expanded(
                  child: Text(
                    'Ingat saya',

                    style: TextStyle(
                      fontSize: 8,
                      color: Color(0xFF69788A),
                    ),
                  ),
                ),

                GestureDetector(
                  onTap: _forgotPassword,

                  child: const Text(
                    'Lupa password?',

                    style: TextStyle(
                      fontSize: 8,
                      fontWeight:
                      FontWeight.w700,
                      color: Color(0xFFFF7800),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================================================
            // LOGIN BUTTON
            // ==================================================

            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // LOGIN BUTTON
  // ==========================================================

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 42,

      child: ElevatedButton(
        onPressed:
        _isLoading ? null : _login,

        style: ElevatedButton.styleFrom(
          backgroundColor:
          const Color(0xFF12385F),

          disabledBackgroundColor:
          const Color(0xFF8295A9),

          foregroundColor: Colors.white,

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(8),
          ),
        ),

        child: _isLoading
            ? const SizedBox(
          width: 18,
          height: 18,

          child: CircularProgressIndicator(
            strokeWidth: 2,

            valueColor:
            AlwaysStoppedAnimation<
                Color>(
              Colors.white,
            ),
          ),
        )
            : const Row(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(
              Icons.login_rounded,
              size: 16,
            ),

            SizedBox(width: 7),

            Text(
              'Masuk',
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // FOOTER
  // ==========================================================

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment.center,

      children: [
        const Icon(
          Icons.shield_outlined,
          size: 11,
          color: Color(0xFF9AA7B6),
        ),

        const SizedBox(width: 4),

        Text(
          'Akses khusus petugas terotorisasi BPBD Kabupaten Jember',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 7,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}