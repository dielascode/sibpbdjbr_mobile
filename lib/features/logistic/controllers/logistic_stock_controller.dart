import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/logistic_models.dart';
import '../services/logistic_stock_service.dart';
import '../../../core/services/api_service.dart';

class LogisticStockController extends GetxController {
  late final LogisticStockService service;

  final stocks = <LogisticStockApi>[].obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final currentPage = 1.obs;
  final lastPage = 1.obs;
  final total = 0.obs;

  int get totalItems => total.value;

  double get totalAvailable => stocks.fold(
    0,
    (sum, item) => sum + item.totalQtyAvailable,
  );

  double get totalIncoming => stocks.fold(
    0,
    (sum, item) => sum + item.totalQtyIn,
  );

  int get totalBatches => stocks.fold(
    0,
    (sum, item) => sum + item.totalBatches,
  );

  @override
  void onInit() {
    super.onInit();

    service = LogisticStockService(
      Get.find<ApiService>(),
    );

    fetchStocks();
  }

  Future<void> fetchStocks({int page = 1}) async {
    if (isLoading.value) {
      debugPrint('[STOCK] Request masih berjalan');
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    debugPrint('[STOCK] Mulai mengambil data stok...');

    try {
      final result = await service.getStocks(page: page);

      debugPrint('[STOCK] Data berhasil diterima');
      debugPrint('[STOCK] Jumlah data: ${result.data.length}');

      stocks.assignAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;

    } catch (e, stackTrace) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');

      debugPrint('[STOCK] ERROR: $e');
      debugPrint('[STOCK] STACKTRACE: $stackTrace');

    } finally {
      isLoading.value = false;
      debugPrint('[STOCK] Loading selesai: ${isLoading.value}');
    }
  }

  Future<void> refreshData() async {
    await fetchStocks(page: 1);
  }

  Future<void> nextPage() async {
    if (currentPage.value < lastPage.value && !isLoading.value) {
      await fetchStocks(page: currentPage.value + 1);
    }
  }
}