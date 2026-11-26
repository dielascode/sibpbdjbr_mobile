import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

class PusdalopAuthService {
  final ApiService _apiService;
  final StorageService _storageService;

  PusdalopAuthService({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        '/login',
        data: {
          'email': email,
          'password': password,
          'device_name': 'sibpbdjbr-web',
        },
      );

      final data = Map<String, dynamic>.from(response.data);

      final token = data['token']?.toString();

      if (token == null || token.isEmpty) {
        throw Exception('Token login tidak ditemukan.');
      }

      await _storageService.saveToken(token);

      return Map<String, dynamic>.from(data['user'] as Map);
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map) {
        final errors = responseData['errors'];

        if (errors is Map && errors['email'] is List) {
          throw Exception(errors['email'][0].toString());
        }

        if (responseData['message'] != null) {
          throw Exception(responseData['message'].toString());
        }
      }

      if (e.response?.statusCode == 401) {
        throw Exception('Email atau password salah.');
      }

      if (e.response == null) {
        throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.',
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