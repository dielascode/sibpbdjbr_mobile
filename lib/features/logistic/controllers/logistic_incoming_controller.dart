import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../services/logistic_incoming_service.dart';

class LogisticIncomingController extends GetxController {
  late final LogisticIncomingService service;

  final transactions = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final currentPage = 1.obs;
  final lastPage = 1.obs;
  final total = 0.obs;

  @override
  void onInit() {
    super.onInit();

    service = LogisticIncomingService(
      Get.find<ApiService>(),
    );

    fetchIncoming();
  }

  Future<void> fetchIncoming({int page = 1}) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await service.getIncoming(page: page);

      transactions.assignAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    await fetchIncoming(page: 1);
  }

  Future<void> nextPage() async {
    if (currentPage.value < lastPage.value && !isLoading.value) {
      await fetchIncoming(page: currentPage.value + 1);
    }
  }
}