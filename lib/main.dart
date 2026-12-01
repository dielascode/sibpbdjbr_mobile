import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/bindings/initial_binding.dart';

import 'package:sibpbdjbr_mobile/core/api_client.dart';

import 'app/routes.dart';
import 'core/services/api_service.dart';
import 'core/services/storage_service.dart';
import 'features/prabencana/controllers/prabencana_auth_controller.dart';
import 'features/prabencana/controllers/prabencana_data_controller.dart';
import 'features/prabencana/services/prabencana_auth_service.dart';
import 'features/prabencana/services/prabencana_program_service.dart';

void initPrabencanaDependencies() {
  final storageService = Get.isRegistered<StorageService>()
      ? Get.find<StorageService>()
      : Get.put<StorageService>(StorageService(), permanent: true);

  final apiService = Get.isRegistered<ApiService>()
      ? Get.find<ApiService>()
      : Get.put<ApiService>(ApiService(storageService), permanent: true);

  if (!Get.isRegistered<PrabencanaAuthService>()) {
    Get.put<PrabencanaAuthService>(
      PrabencanaAuthService(apiService),
      permanent: true,
    );
  }

  if (!Get.isRegistered<PrabencanaProgramService>()) {
    Get.put<PrabencanaProgramService>(
      PrabencanaProgramService(apiService),
      permanent: true,
    );
  }

  if (!Get.isRegistered<PrabencanaAuthController>()) {
    Get.put<PrabencanaAuthController>(
      PrabencanaAuthController(
        Get.find<PrabencanaAuthService>(),
        storageService,
      ),
      permanent: true,
    );
  }

  if (!Get.isRegistered<PrabencanaDataController>()) {
    Get.put<PrabencanaDataController>(
      PrabencanaDataController(Get.find<PrabencanaProgramService>()),
      permanent: true,
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await GetStorage.init();
  await ApiClient.loadToken();

  // SEMENTARA, untuk tes saja. Hapus setelah login asli tersambung.
  //await ApiClient.login('email-admin@anda.com', 'password-anda');

  initPrabencanaDependencies();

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
