import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/services/storage_service.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../services/prabencana_auth_service.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaAuthController extends GetxController {
  final PrabencanaAuthService _authService;
  final StorageService _storageService;

  PrabencanaAuthController(this._authService, this._storageService);

  final Rxn<PrabencanaUser> currentUser = Rxn<PrabencanaUser>();
  final RxBool isLoading = false.obs;
  final RxBool isProfileLoading = false.obs;

  bool get isLoggedIn => _storageService.isLoggedIn;

  String get displayName => currentUser.value?.name ?? PrabencanaStore.userName;

  String get displayEmail =>
      currentUser.value?.email ?? PrabencanaStore.userEmail;

  String get displayRole {
    final user = currentUser.value;
    if (user == null) return PrabencanaStore.userRole;
    if (user.position != null && user.position!.trim().isNotEmpty) {
      return user.position!;
    }
    return _formatRole(user.role);
  }

  String? get displayPhone => currentUser.value?.phoneNumber;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  void onInit() {
    super.onInit();
    if (_storageService.isLoggedIn && currentUser.value == null) {
      loadProfile(silent: true);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    if (isLoading.value) return false;
    isLoading.value = true;

    try {
      final result = await _authService.login(
        email: email.trim(),
        password: password,
      );

      await _storageService.saveToken(result.token);
      currentUser.value = result.user;

      prabencanaMessage('Selamat datang, ${result.user.name}.');
      Get.offNamed<void>(PrabencanaRoutes.dashboard);
      return true;
    } catch (e) {
      prabencanaMessage(_parseError(e), error: true);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProfile({bool silent = false}) async {
    if (!_storageService.isLoggedIn || isProfileLoading.value) return;
    isProfileLoading.value = true;

    try {
      final user = await _authService.me();
      currentUser.value = user;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _storageService.removeToken();
        currentUser.value = null;
        if (!silent) {
          prabencanaMessage(
            'Sesi berakhir, silakan login kembali.',
            error: true,
          );
          Get.offAllNamed<void>(PrabencanaRoutes.login);
        }
      } else if (!silent) {
        prabencanaMessage(_parseError(e), error: true);
      }
    } catch (e) {
      if (!silent) {
        prabencanaMessage(_parseError(e), error: true);
      }
    } finally {
      isProfileLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      if (_storageService.isLoggedIn) {
        await _authService.logout();
      }
    } catch (_) {
      // Tetap hapus token lokal meskipun token di server sudah kedaluwarsa.
    } finally {
      await _storageService.removeToken();
      currentUser.value = null;
      isLoading.value = false;
      Get.offAllNamed<void>(PrabencanaRoutes.login);
    }
  }

  String _formatRole(String role) {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'admin_praben':
        return 'Admin Prabencana';
      case 'kepala_prabencana':
        return 'Kepala Prabencana';
      default:
        return role
            .split('_')
            .map(
              (w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}',
            )
            .join(' ');
    }
  }

  String _parseError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstField = errors.values.first;
          if (firstField is List && firstField.isNotEmpty) {
            return firstField.first.toString();
          }
        }
        if (data['message'] != null && data['message'].toString().isNotEmpty) {
          return data['message'].toString();
        }
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return 'Koneksi ke server timeout. Periksa jaringan Anda.';
        case DioExceptionType.connectionError:
          return 'Tidak dapat terhubung ke server API.';
        default:
          return 'Terjadi kesalahan jaringan (${error.response?.statusCode ?? '-'}).';
      }
    }
    return error.toString();
  }
}
