import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_text_field.dart';
import '../controllers/logistic_auth_controller.dart';


class LogisticLoginScreen extends StatefulWidget {
  const LogisticLoginScreen({super.key});

  @override
  State<LogisticLoginScreen> createState() => _LogisticLoginScreenState();
}

class _LogisticLoginScreenState extends State<LogisticLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final LogisticAuthController _authController;

  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _authController = Get.isRegistered<LogisticAuthController>()
        ? Get.find<LogisticAuthController>()
        : Get.put<LogisticAuthController>(LogisticAuthController());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();

    await _authController.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _forgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur lupa password akan tersedia setelah layanan reset akun diaktifkan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final horizontalPadding = screenWidth < 360 ? 20.0 : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    children: <Widget>[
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
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF173E65).withOpacity(.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.inventory_2_rounded,
          color: Colors.white,
          size: 29,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          'Masuk Admin Logistik',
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
      'Kelola stok gudang, penerimaan dan pengeluaran\n'
      'barang bantuan secara terintegrasi.',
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
        boxShadow: <BoxShadow>[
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
          children: <Widget>[
            AppTextField(
              label: 'Email',
              hintText: 'nama@jemberkab.go.id',
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Email wajib diisi';
                if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Password',
              hintText: 'Masukkan kata sandi',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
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
                if (value.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 5),
            Row(
              children: <Widget>[
                SizedBox(
                  width: 25,
                  height: 25,
                  child: Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                    activeColor: const Color(0xFF173E65),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    side: const BorderSide(color: Color(0xFFB9C5D1)),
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
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF7800),
                    ),
                  ),
                ),
              ],
            ),
            Obx(() {
              final message = _authController.errorMessage.value;
              if (message.isEmpty) return const SizedBox.shrink();

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDEBEC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF2C7CB)),
                ),
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.4,
                    color: Color(0xFFB8202A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Obx(() {
      final isLoading = _authController.isLoading.value;
      return SizedBox(
        width: double.infinity,
        height: 42,
        child: ElevatedButton(
          onPressed: isLoading ? null : _login,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF12385F),
            disabledBackgroundColor: const Color(0xFF8295A9),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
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
      children: <Widget>[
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
