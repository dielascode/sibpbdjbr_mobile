import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/trc_models.dart';
import '../services/trc_store.dart';

/// Desain login mengikuti layar Login Tim Lapangan yang diberikan melalui Figma Make.
/// Autentikasi pada versi ini masih mode prototipe; integrasi API belum dikonfigurasi.
class TrcLoginScreen extends StatefulWidget {
  const TrcLoginScreen({super.key});

  @override
  State<TrcLoginScreen> createState() => _TrcLoginScreenState();
}

class _TrcLoginScreenState extends State<TrcLoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _remember = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;

    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      Get.find<TrcStore>().showMessage('Email dan password wajib diisi.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final TrcStore store = Get.find<TrcStore>();

      final bool success = await store.login(
        _email.text.trim(),
        _password.text,
      );

      if (success) {
        Get.offNamed<void>(TrcRoutes.dashboard);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        Theme.of(context).textTheme,
      ),
    ),
    child: Scaffold(
      backgroundColor: TrcPalette.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Container(
                        color: TrcPalette.navy,
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
                        child: Column(
                          children: <Widget>[
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.10),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.20),
                                ),
                              ),
                              child: const CustomPaint(
                                size: Size(30, 30),
                                painter: _HardHatPainter(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.05),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: TrcPalette.brand.withOpacity(.55),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: TrcPalette.brand,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'BPBD KABUPATEN JEMBER',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.4,
                                      color: TrcPalette.brand,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Masuk TIM LAPANGAN',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 270),
                              child: Text(
                                'Terima penugasan Pusdalops dan laporkan progres penanganan dari lapangan.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  height: 1.6,
                                  color: Colors.white.withOpacity(.62),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -64),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withOpacity(.12),
                                  blurRadius: 26,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  'Email',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: TrcPalette.navy,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                _LoginInput(
                                  controller: _email,
                                  icon: Icons.mail_outline_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  'Password',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: TrcPalette.navy,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                _LoginInput(
                                  controller: _password,
                                  icon: Icons.lock_outline_rounded,
                                  obscure: true,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => setState(
                                          () => _remember = !_remember,
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 160,
                                              ),
                                              width: 40,
                                              height: 23,
                                              padding: const EdgeInsets.all(3),
                                              decoration: BoxDecoration(
                                                color: TrcPalette.navy
                                                    .withOpacity(
                                                      _remember ? 1 : .9,
                                                    ),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: AnimatedAlign(
                                                alignment: _remember
                                                    ? Alignment.centerRight
                                                    : Alignment.centerLeft,
                                                duration: const Duration(
                                                  milliseconds: 160,
                                                ),
                                                child: Container(
                                                  width: 17,
                                                  height: 17,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Ingat saya',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    color: TrcPalette.muted,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Get.find<TrcStore>().showMessage(
                                            'Hubungi admin sistem BPBD untuk reset password.',
                                          ),
                                      child: Text(
                                        'Lupa password?',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: TrcPalette.brand,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _login,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: TrcPalette.navy,
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor: TrcPalette.navy
                                          .withOpacity(.7),
                                      disabledForegroundColor: Colors.white,
                                      elevation: 5,
                                      shadowColor: TrcPalette.navy.withOpacity(
                                        .24,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const SizedBox(
                                                width: 19,
                                                height: 19,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2.2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                        Color
                                                      >(Colors.white),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Sedang masuk...',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.logout_rounded,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                'Masuk',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w800,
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
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.shield_outlined,
                              size: 14,
                              color: Color(0xFF98A2B3),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Akses khusus petugas terotorisasi BPBD Kabupaten Jember',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  color: const Color(0xFF98A2B3),
                                ),
                              ),
                            ),
                          ],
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
    ),
  );
}

class _LoginInput extends StatelessWidget {
  const _LoginInput({
    required this.controller,
    required this.icon,
    this.keyboardType,
    this.obscure = false,
  });
  final TextEditingController controller;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscure;
  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(
      color: TrcPalette.soft,
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: TrcPalette.line),
    ),
    child: Row(
      children: <Widget>[
        const SizedBox(width: 12),
        Icon(icon, size: 18, color: const Color(0xFF98A2B3)),
        const SizedBox(width: 9),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscure,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: TrcPalette.navy,
            ),
            decoration: const InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(width: 5),
      ],
    ),
  );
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
