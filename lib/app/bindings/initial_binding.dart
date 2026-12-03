import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../core/services/api_service.dart';
import '../../features/trc/services/trc_store.dart';
import '../../features/public/services/public_service.dart';
import '../../features/public/controllers/public_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Penyimpanan token
    Get.put<StorageService>(StorageService(), permanent: true);

    // Koneksi API
    final apiService = Get.put<ApiService>(
      ApiService(Get.find<StorageService>()),
      permanent: true,
    );

    // Public API service dan controller
    final publicService = Get.put<PublicService>(
      PublicService(apiService),
      permanent: true,
    );

    Get.put<PublicController>(PublicController(publicService), permanent: true);

    // TRC menggunakan API dan storage yang sama
    Get.put<TrcStore>(
      TrcStore(
        apiService: apiService,
        storageService: Get.find<StorageService>(),
      ),
      permanent: true,
    );
  }
}
