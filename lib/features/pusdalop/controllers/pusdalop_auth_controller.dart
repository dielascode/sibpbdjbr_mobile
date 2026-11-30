
import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../services/pusdalop_auth_service.dart';
import '../screens/pusdalop_dashboard_screen.dart';

class PusdalopAuthController extends GetxController {
  late final PusdalopAuthService _authService;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final user = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();

    _authService = PusdalopAuthService(
      apiService: Get.find<ApiService>(),
      storageService: Get.find<StorageService>(),
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final userData = await _authService.login(
        email: email,
        password: password,
      );

      user.assignAll(userData);

      Get.offAll(
        () => const PusdalopDashboardScreen(),
        transition: Transition.fadeIn,
      );
    } catch (e) {
      errorMessage.value =
          e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      await _authService.logout();
    } catch (_) {
      // Token lokal tetap dihapus oleh service.
    } finally {
      user.clear();
      errorMessage.value = '';
      isLoading.value = false;
      Get.offAllNamed('/');
    }
  }
}
