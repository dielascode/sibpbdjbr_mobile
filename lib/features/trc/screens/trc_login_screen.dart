import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_text_field.dart';
import '../models/trc_models.dart';
import '../services/trc_store.dart';

/// Halaman login Tim Lapangan TRC.
class TrcLoginScreen extends StatefulWidget {
  const TrcLoginScreen({super.key});

  @override
  State<TrcLoginScreen> createState() => _TrcLoginScreenState();
}

class _TrcLoginScreenState extends State<TrcLoginScreen> {
  // Nilai contoh dipertahankan agar perilaku prototipe sebelumnya tidak berubah.
  final TextEditingController _email = TextEditingController(
    text: 'nama@jemberkab.go.id',
  );
  final TextEditingController _password = TextEditingController(
    text: '••••••••••',
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscure = true;
  bool _remember = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    FocusScope.of(context).unfocus();

    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    // TrcStore tetap menjadi sumber status sesi lokal untuk prototipe TRC.
    final TrcStore store = Get.find<TrcStore>();
    store.setLogged(true);
    Get.offNamed<void>(TrcRoutes.dashboard);
  }

  void _forgotPassword() {
    Get.find<TrcStore>().showMessage(
      'Hubungi admin sistem BPBD untuk reset password.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double horizontalPadding = screenWidth < 360 ? 20.0 : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),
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
        child: CustomPaint(
          size: Size(30, 30),
          painter: _HardHatPainter(),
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
          'Masuk Tim Lapangan',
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
      'Terima penugasan Pusdalops dan laporkan progres\n'
      'penanganan dari lapangan.',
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
              controller: _email,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email wajib diisi';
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
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 5),
            _buildRememberAndForgot(),
            const SizedBox(height: 12),
            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildRememberAndForgot() {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 25,
          height: 25,
          child: Checkbox(
            value: _remember,
            onChanged: (bool? value) {
              setState(() {
                _remember = value ?? false;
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Row(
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

class _HardHatPainter extends CustomPainter {
  const _HardHatPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path path = Path()
      ..moveTo(size.width * .08, size.height * .75)
      ..lineTo(size.width * .92, size.height * .75)
      ..lineTo(size.width * .92, size.height * .84)
      ..lineTo(size.width * .08, size.height * .84)
      ..close()
      ..moveTo(size.width * .17, size.height * .75)
      ..lineTo(size.width * .17, size.height * .66)
      ..cubicTo(
        size.width * .17,
        size.height * .32,
        size.width * .34,
        size.height * .15,
        size.width * .5,
        size.height * .15,
      )
      ..cubicTo(
        size.width * .66,
        size.height * .15,
        size.width * .83,
        size.height * .32,
        size.width * .83,
        size.height * .66,
      )
      ..lineTo(size.width * .83, size.height * .75)
      ..moveTo(size.width * .42, size.height * .15)
      ..lineTo(size.width * .42, size.height * .02)
      ..lineTo(size.width * .58, size.height * .02)
      ..lineTo(size.width * .58, size.height * .15);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
