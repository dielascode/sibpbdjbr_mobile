import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_auth_controller.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class PrabencanaLoginScreen extends StatefulWidget {
  const PrabencanaLoginScreen({super.key});

  @override
  State<PrabencanaLoginScreen> createState() => _PrabencanaLoginScreenState();
}

class _PrabencanaLoginScreenState extends State<PrabencanaLoginScreen> {
  final TextEditingController _email = TextEditingController(
    text: 'rina.w@jemberkab.go.id',
  );
  final TextEditingController _password = TextEditingController(
    text: 'password123',
  );
  bool _remember = false;

  PrabencanaAuthController get _authController =>
      Get.find<PrabencanaAuthController>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      prabencanaMessage('Email dan password harus diisi.', error: true);
      return;
    }

    await _authController.login(
      email: _email.text.trim(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: prabencanaNavy,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) =>
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32, 64, 32, 0),
                        child: Column(
                          children: <Widget>[
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.15),
                                ),
                                color: Colors.white.withOpacity(.05),
                              ),
                              child: const Icon(
                                Icons.shield_outlined,
                                size: 32,
                                color: Color(0xCCFFFFFF),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: prabencanaOrange.withOpacity(.20),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Text(
                                'BPBD KABUPATEN JEMBER',
                                style: TextStyle(
                                  color: Color(0xFFFFB04D),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Masuk PRABENCANA',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Kelola pelaksanaan dan capaian program kesiapsiagaan masyarakat.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 22,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _loginLabel('Email'),
                              const SizedBox(height: 6),
                              _loginInput(
                                controller: _email,
                                icon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 15),
                              _loginLabel('Password'),
                              const SizedBox(height: 6),
                              _loginInput(
                                controller: _password,
                                icon: Icons.lock_outline_rounded,
                                obscure: true,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => _remember = !_remember,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Row(
                                        children: <Widget>[
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 160,
                                            ),
                                            width: 36,
                                            height: 20,
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              color: _remember
                                                  ? prabencanaOrange
                                                  : const Color(0xFFCBD5E0),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: AnimatedAlign(
                                              duration: const Duration(
                                                milliseconds: 160,
                                              ),
                                              alignment: _remember
                                                  ? Alignment.centerRight
                                                  : Alignment.centerLeft,
                                              child: Container(
                                                width: 16,
                                                height: 16,
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 7),
                                          const Flexible(
                                            child: Text(
                                              'Ingat saya',
                                              style: TextStyle(
                                                color: prabencanaMuted,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => prabencanaMessage(
                                      'Hubungi admin BPBD untuk reset password.',
                                    ),
                                    child: const Text(
                                      'Lupa password?',
                                      style: TextStyle(
                                        color: prabencanaOrange,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Obx(() {
                                final loading = _authController.isLoading.value;
                                return SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed: loading ? null : _submit,
                                    icon: loading
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.login_rounded,
                                            size: 17,
                                          ),
                                    label: Text(
                                      loading ? 'Memproses...' : 'Masuk',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: prabencanaNavy,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(28, 28, 28, 22),
                        child: Text(
                          'Akses khusus petugas lingkungan BPBD Kabupaten Jember.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ),
    ),
  );

  Widget _loginLabel(String text) => Text(
    text,
    style: const TextStyle(
      color: prabencanaInk,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _loginInput({
    required TextEditingController controller,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
  }) => SizedBox(
    height: 48,
    child: TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: prabencanaInk, fontSize: 12),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 16, color: prabencanaMuted),
        filled: true,
        fillColor: prabencanaBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: prabencanaLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: prabencanaLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: prabencanaOrange),
        ),
      ),
    ),
  );
}
