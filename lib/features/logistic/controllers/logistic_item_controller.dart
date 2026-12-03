
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../models/logistic_item_model.dart';
import '../services/logistic_item_service.dart';

class LogisticItemController extends GetxController {
  late final LogisticItemService service;

  final items = <LogisticItemApi>[].obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    service = LogisticItemService(
      Get.find<ApiService>(),
    );
  }

  Future<void> fetchItems() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await service.getItems();

      items.assignAll(
        result.where((item) => item.isActive),
      );

      debugPrint(
        '[ITEM] Berhasil mengambil ${items.length} barang',
      );
    } catch (e, stackTrace) {
      errorMessage.value = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      debugPrint('[ITEM] ERROR: $e');
      debugPrint('[ITEM] STACKTRACE: $stackTrace');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    await fetchItems();
  }

  LogisticItemApi? findById(int? id) {
    if (id == null) return null;

    return items.firstWhereOrNull(
      (item) => item.id == id,
    );
  }
}
