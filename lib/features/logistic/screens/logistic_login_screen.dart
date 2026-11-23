import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/logistic_auth_controller.dart';
import '../models/logistic_models.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_home_screen.dart';

class LogisticLoginScreen extends StatefulWidget {
  const LogisticLoginScreen({super.key});

  @override
  State<LogisticLoginScreen> createState() => _LogisticLoginScreenState();
}

class _LogisticLoginScreenState extends State<LogisticLoginScreen> {
  late final LogisticAuthController _authController;

  @override
  void initState() {
    super.initState();

    _authController = Get.put(LogisticAuthController()); //inisiasi controller, jadi dia bakal dimasukin ke variabel _authController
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
  void dispose() { //ini berguna untuk membersikan kelebihan memory saat file ditutup. memory yang dimaksud disini adalah inputan
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  //method private karna diawali dengan _, mewakili hasil yang belum ada dan akan ada di masa depan. butuh wakatu dulu karna pakai void jadi tidak mengembalikan nilai ke pemanggul
  Future<void> _login() async { //dia dipakai agar saat mengirimkan request aplikasi tdak macet karna harus menunggu balasan server
    final email = _email.text.trim(); //menghapus spasi 
    final password = _password.text; //mengambil password dari variabel yang private untuk jadi publik

    setState(() { //validasi form ini berguna jika email dan password yang diisikan kosong atau tidak benar maka pesan erornya akan di tarik ke 
      _emailError = email.isEmpty //variabel private _emailEror
          ? 'Email wajib diisi'
          : (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)
                ? 'Format email tidak valid'
                : null);

      _passwordError = password.isEmpty ? 'Kata sandi wajib diisi' : null; //dan variabel private _emailEror
    });

    if (_emailError != null || _passwordError != null) { //kalau ada yang salah prosesnya berenti
      return;
    }

    FocusScope.of(context).unfocus(); //nutup kibod

    await _authController.login(email: email, password: password); //memanggil controller, nunggu respon server disini
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: logisticNavy,
    body: SafeArea(
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -100,
            top: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(.05),
                  width: 28,
                ),
              ),
            ),
          ),
          Positioned(
            left: -70,
            top: 300,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: logisticOrange.withOpacity(.12),
                  width: 22,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).vertical -
                    62,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.10),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: Colors.white.withOpacity(.15)),
                    ),
                    child: const Icon(
                      Icons.inventory_2_rounded,
                      color: logisticOrange,
                      size: 31,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: logisticOrange.withOpacity(.15),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'BPBD KABUPATEN JEMBER',
                      style: TextStyle(
                        color: logisticOrange,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Masuk\nLOGISTIK',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.04,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 11),
                  const Text(
                    'Pencatatan penerimaan dan pengeluaran barang bantuan, stok per gudang, serta laporan bulanan.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withOpacity(.15),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Masuk ke akun petugas',
                          style: TextStyle(
                            color: logisticNavy,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Gunakan akun yang diberikan oleh administrator.',
                          style: TextStyle(
                            color: logisticMute,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 19),
                        LogisticTextField(
                          label: 'Email',
                          controller: _email,
                          hint: 'nama@jemberkab.go.id',
                          error: _emailError,
                          keyboardType: TextInputType.emailAddress,
                          requiredField: true,
                        ),
                        const SizedBox(height: 15),
                        LogisticTextField(
                          label: 'Kata sandi',
                          controller: _password,
                          hint: 'Masukkan kata sandi',
                          error: _passwordError,
                          requiredField: true,
                          obscureText: _obscure,
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: logisticMute,
                              size: 19,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _remember,
                          onChanged: (v) =>
                              setState(() => _remember = v ?? false),
                          activeColor: logisticNavy,
                          title: const Text(
                            'Ingat saya di perangkat ini',
                            style: TextStyle(
                              fontSize: 11,
                              color: logisticMute,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Obx(() {
                          if (_authController.errorMessage.value.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 3),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: logisticBad50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _authController.errorMessage.value,
                              style: const TextStyle(
                                color: logisticBad,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 11),
                        Obx(
                          () => LogisticPrimaryButton(
                            label: 'Masuk ke Logistik',
                            onPressed: _login,
                            icon: Icons.login_rounded,
                            busy: _authController.isLoading.value,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Center(
                    child: Text(
                      'Sistem Informasi BPBD Kabupaten Jember',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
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
  );
}
