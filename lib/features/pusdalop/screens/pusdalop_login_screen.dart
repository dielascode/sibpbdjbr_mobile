import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/pusdalop_auth_controller.dart';
import '../models/pusdalop_models.dart';
import '../../../core/widgets/app_text_field.dart';
import 'pusdalop_dashboard_screen.dart';

class PusdalopLoginScreen extends StatefulWidget {
  const PusdalopLoginScreen({super.key});

  @override
  State<PusdalopLoginScreen> createState() => _PusdalopLoginScreenState();
}

class _PusdalopLoginScreenState extends State<PusdalopLoginScreen> {
  late final PusdalopAuthController _authController;
  @override
  void initState() {
    super.initState();

    _authController = Get.put(PusdalopAuthController()); //inisiasi controller, jadi dia bakal dimasukin ke variabel _authController
  }

  //dibawah ini ngambil data dari textediting controller
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = true;
  bool _loading = false;
  String? _emailError;
  String? _passwordError;
  String? _loginError;

  @override
  void dispose() {
    //ini berguna untuk membersikan kelebihan memory saat file ditutup. memory yang dimaksud disini adalah inputan
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _email.text.trim(); //menghapus spasi
    final password = _password
        .text; //mengambil password dari variabel yang private untuk jadi publik
    FocusScope.of(context).unfocus();

    setState(() {
      //validasi form ini berguna jika email dan password yang diisikan kosong atau tidak benar maka pesan erornya akan di tarik ke
      _emailError =
          email
              .isEmpty //variabel private _emailEror
          ? 'Email wajib diisi'
          : (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)
                ? 'Format email tidak valid'
                : null);

      _passwordError = password.isEmpty
          ? 'Kata sandi wajib diisi'
          : null; //dan variabel private _emailEror
    });
    if (_emailError != null || _passwordError != null) { //kalau ada yang salah prosesnya berenti
      return;
    }
    // final response = await authService.login(
    //   email: _emailController.text.trim(),
    //   password: _passwordController.text,
    // );
    await _authController.login(email: email, password: password); //memanggil controller, nunggu respon server disini
  }

  void _forgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur lupa password akan tersedia setelah backend aktif.',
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
        child: Icon(Icons.cell_tower_rounded, color: Colors.white, size: 29),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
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

      style: TextStyle(fontSize: 9, height: 1.5, color: Color(0xFF7A899A)),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Email',
              hintText: 'nama@jemberkab.go.id',
              controller: _email,
              error: _emailError,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!value.contains('@')) {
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
                if (value.length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 5),
            // Row(
            //   children: [
            //     SizedBox(
            //       width: 25,
            //       height: 25,
            //       child: Checkbox(
            //         value: _rememberMe,
            //         onChanged: (value) {
            //           setState(() {
            //             _rememberMe = value ?? false;
            //           });
            //         },

            //         activeColor: const Color(0xFF173E65),

            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(4),
            //         ),

            //         side: const BorderSide(color: Color(0xFFB9C5D1)),
            //       ),
            //     ),

            //     const SizedBox(width: 4),

            //     const Expanded(
            //       child: Text(
            //         'Ingat saya',

            //         style: TextStyle(fontSize: 8, color: Color(0xFF69788A)),
            //       ),
            //     ),

            //     GestureDetector(
            //       onTap: _forgotPassword,

            //       child: const Text(
            //         'Lupa password?',

            //         style: TextStyle(
            //           fontSize: 8,
            //           fontWeight: FontWeight.w700,
            //           color: Color(0xFFFF7800),
            //         ),
            //       ),
            //     ),
            //   ],
            // ),

            const SizedBox(height: 12),

            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 42,

      child: ElevatedButton(
        onPressed: _login,

        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF12385F),

          disabledBackgroundColor: const Color(0xFF8295A9),

          foregroundColor: Colors.white,

          elevation: 0,

          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),

        child: 
            const Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Icon(Icons.login_rounded, size: 16),

                  SizedBox(width: 7),

                  Text(
                    'Masuk',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        const Icon(Icons.shield_outlined, size: 11, color: Color(0xFF9AA7B6)),

        const SizedBox(width: 4),

        Text(
          'Akses khusus petugas terotorisasi BPBD Kabupaten Jember',

          textAlign: TextAlign.center,

          style: TextStyle(fontSize: 7, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
