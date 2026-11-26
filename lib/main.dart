import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/routes.dart';
import 'app/bindings/initial_binding.dart';
import 'package:sibpbdjbr_mobile/core/api_client.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await GetStorage.init();
  await ApiClient.loadToken();

  // SEMENTARA, untuk tes saja. Hapus setelah login asli tersambung.
  await ApiClient.login('email-admin@anda.com', 'password-anda');

  runApp(const SIBPBDApp());
}

class SIBPBDApp extends StatelessWidget {
  const SIBPBDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SI-BPBD Jember',
      initialRoute: AppRoutes.home,
      initialBinding: InitialBinding(),
      getPages: AppPages.pages,
    );
  }
}