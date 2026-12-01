import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../core/services/api_service.dart';
import '../../features/trc/services/trc_store.dart';
import '../../features/public/services/public_service.dart';
import '../../features/public/controllers/public_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // nyimpen token
    Get.put<StorageService>(
      StorageService(),
      permanent: true,
    );

    // konek api
    final apiService = Get.put<ApiService>(
      ApiService(Get.find<StorageService>()),
      permanent: true,
    );

    // Public API service & controller
    final publicService = Get.put<PublicService>(
      PublicService(apiService),
      permanent: true,
    );
    Get.put<PublicController>(
      PublicController(publicService),
      permanent: true,
    );

    Get.put<TrcStore>(TrcStore(), permanent: true);
  }
}
