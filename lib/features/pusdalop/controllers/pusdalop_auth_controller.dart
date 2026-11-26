// import 'package:get/get.dart';

// import '../../../core/services/api_service.dart';
// import '../../../core/services/storage_service.dart';
import '../services/pusdalop_service.dart';
// import '../screens/logistic_home_screen.dart';

// class LogisticAuthController extends GetxController {
//   late final LogisticAuthService _authService;

//   final isLoading = false.obs;
//   final errorMessage = ''.obs;
//   final user = <String, dynamic>{}.obs;

//   @override
//   void onInit() {
//     super.onInit();

//     _authService = LogisticAuthService(
//       apiService: Get.find<ApiService>(),
//       storageService: Get.find<StorageService>(),
//     );
//   }

//   Future<void> login({
//     required String email,
//     required String password,
//   }) async {
//     if (isLoading.value) return;

//     isLoading.value = true;
//     errorMessage.value = '';

//     try {
//       final userData = await _authService.login(
//         email: email,
//         password: password,
//       );

//       user.assignAll(userData);

//       // Masuk ke halaman utama Logistik.
//       Get.offAll(
//         () => const LogisticHomeScreen(),
//         transition: Transition.fadeIn,
//       );
//     } catch (e) {
//       errorMessage.value = e.toString().replaceFirst('Exception: ', '');
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> logout() async {
//     try {
//       await _authService.logout();
//     } catch (_) {
//       // Token lokal tetap dihapus oleh service.
//     }

//     user.clear();
//     Get.offAllNamed('/');
//   }
// }