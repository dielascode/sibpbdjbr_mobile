import '../../../core/services/api_service.dart';
import '../models/logistic_models.dart';

class LogisticOutgoingService {
  final ApiService api;

  LogisticOutgoingService(this.api);

  Future<LogisticApiPagination<Map<String, dynamic>>> getOutgoing({
    int page = 1,
  }) async {
    final response = await api.get(
      '/logistik/barang-keluar',
      queryParameters: {'page': page},
    );

    final body = Map<String, dynamic>.from(response.data);

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal mengambil barang keluar');
    }

    final pagination = Map<String, dynamic>.from(body['data'] ?? {});

    return LogisticApiPagination<Map<String, dynamic>>.fromJson(
      pagination,
      (json) => Map<String, dynamic>.from(json),
    );
  }

  Future<Map<String, dynamic>> getDetail(int id) async {
    final response = await api.get('/logistik/barang-keluar/$id');
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> create(
    Map<String, dynamic> payload,
  ) async {
    final response = await api.post(
      '/logistik/barang-keluar',
      data: payload,
    );

    return Map<String, dynamic>.from(response.data);
  }
}