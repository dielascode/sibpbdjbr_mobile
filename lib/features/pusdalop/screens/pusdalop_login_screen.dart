
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/pusdalop_auth_controller.dart';
import '../../../core/widgets/app_text_field.dart';

class PusdalopLoginScreen extends StatefulWidget {
  const PusdalopLoginScreen({super.key});

  @override
  State<PusdalopLoginScreen> createState() =>
      _PusdalopLoginScreenState();
}

class _PusdalopLoginScreenState
    extends State<PusdalopLoginScreen> {
  late final PusdalopAuthController _authController;

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;

  @override
  void initState() {
    super.initState();

    _authController = Get.isRegistered<PusdalopAuthController>()
        ? Get.find<PusdalopAuthController>()
        : Get.put(PusdalopAuthController());
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    await _authController.login(
      email: _email.text.trim(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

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
                      SizedBox(height: screenHeight * 0.07),
                      _buildLogo(),
                      const SizedBox(height: 14),
                      _buildTitle(),
                      const SizedBox(height: 6),
                      _buildDescription(),
                      const SizedBox(height: 22),
                      _buildLoginCard(),
                      const SizedBox(height: 22),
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

  Widget _buildLogo() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF173E65),
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173E65).withOpacity(.18),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Email',
              hintText: 'nama@jemberkab.go.id',
              controller: _email,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email wajib diisi';
                }

                if (!RegExp(r'^\S+@\S+\.\S+$')
                    .hasMatch(value.trim())) {
                  return 'Format email tidak valid';
                }

                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Password',
              hintText: '••••••••••',
              controller: _password,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: _obscure,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscure = !_obscure;
                  });
                },
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 17,
                  color: const Color(0xFF7E91A5),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),

            // Pesan error dari API Laravel.
            Obx(() {
              if (_authController.errorMessage.value.isEmpty) {
                return const SizedBox.shrink();
              }

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        _authController.errorMessage.value,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Obx(() {
      final loading = _authController.isLoading.value;

      return SizedBox(
        width: double.infinity,
        height: 42,
        child: ElevatedButton(
          onPressed: loading ? null : _login,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF12385F),
            disabledBackgroundColor: const Color(0xFF8295A9),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: loading
              ? const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login_rounded, size: 16),
                    SizedBox(width: 7),
                    Text(
                      'Masuk',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.shield_outlined,
          size: 11,
          color: Color(0xFF9AA7B6),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Akses khusus petugas terotorisasi BPBD Kabupaten Jember',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 7,
              color: Colors.grey.shade500,
            ),
          ),
        ),
      ],
    );
  }
}
