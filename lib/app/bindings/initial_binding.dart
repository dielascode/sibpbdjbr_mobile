import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../core/services/api_service.dart';
import '../../features/trc/services/trc_store.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // nyimpen token
    Get.put<StorageService>(StorageService(), permanent: true);

    // konek api
    Get.put<ApiService>(
      ApiService(Get.find<StorageService>()),
      permanent: true,
    );

    Get.put<TrcStore>(
      TrcStore(
        apiService: Get.find<ApiService>(),
        storageService: Get.find<StorageService>(),
      ),
      permanent: true,
    );
  }
}
