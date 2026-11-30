
import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

class PusdalopAuthService {
  final ApiService _apiService;
  final StorageService _storageService;

  PusdalopAuthService({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        '/login',
        data: {
          'email': email.trim(),
          'password': password,
          'device_name': 'sibpbdjbr-pusdalops',
        },
      );

      if (response.data is! Map) {
        throw Exception('Respons server tidak valid.');
      }

      final responseData =
          Map<String, dynamic>.from(response.data as Map);

      final payload = responseData['data'] is Map
          ? Map<String, dynamic>.from(responseData['data'])
          : responseData;

      final token = payload['token']?.toString();
      final userData = payload['user'];

      if (token == null || token.isEmpty) {
        throw Exception('Token tidak ditemukan.');
      }

      if (userData is! Map) {
        throw Exception('Data pengguna tidak ditemukan.');
      }

      await _storageService.saveToken(token);

      return Map<String, dynamic>.from(userData);
    } on DioException catch (e) {
      final data = e.response?.data;

      if (data is Map) {
        final errors = data['errors'];

        if (errors is Map) {
          for (final field in ['email', 'password']) {
            final fieldErrors = errors[field];

            if (fieldErrors is List && fieldErrors.isNotEmpty) {
              throw Exception(fieldErrors.first.toString());
            }
          }
        }

        if (data['message'] != null) {
          throw Exception(data['message'].toString());
        }
      }

      if (e.response?.statusCode == 401) {
        throw Exception('Email atau password salah.');
      }

      if (e.response?.statusCode == 403) {
        throw Exception('Akun tidak memiliki akses.');
      }

      if (e.response == null) {
        throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi API.',
        );
      }

      throw Exception('Login gagal. Silakan coba kembali.');
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/logout');
    } finally {
      await _storageService.removeToken();
    }
  }
}
