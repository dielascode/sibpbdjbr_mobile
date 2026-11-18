import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../services/logistic_outgoing_service.dart';

class LogisticOutgoingController extends GetxController {
  late final LogisticOutgoingService service;

  final transactions = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final currentPage = 1.obs;
  final lastPage = 1.obs;
  final total = 0.obs;

  @override
  void onInit() {
    super.onInit();

    service = LogisticOutgoingService(
      Get.find<ApiService>(),
    );

    fetchOutgoing();
  }

  Future<void> fetchOutgoing({int page = 1}) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await service.getOutgoing(page: page);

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
    await fetchOutgoing(page: 1);
  }

  Future<void> nextPage() async {
    if (currentPage.value < lastPage.value && !isLoading.value) {
      await fetchOutgoing(page: currentPage.value + 1);
    }
  }
}