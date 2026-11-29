import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../controllers/prabencana_auth_controller.dart';
import '../controllers/prabencana_data_controller.dart';
import '../services/prabencana_auth_service.dart';
import '../services/prabencana_program_service.dart';

class PrabencanaBinding extends Bindings {
  @override
  void dependencies() {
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
}
