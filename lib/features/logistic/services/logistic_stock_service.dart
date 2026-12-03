import '../../../core/services/api_service.dart';
import '../models/logistic_models.dart';

class LogisticStockService {
  final ApiService api;

  LogisticStockService(this.api);

  Future<LogisticApiPagination<LogisticStockApi>> getStocks({
    int page = 1,
  }) async {
    final response = await api.get(
      '/logistik/stok',
      queryParameters: {'page': page},
    );

    final body = Map<String, dynamic>.from(response.data);

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal mengambil data stok');
    }

    final pagination = Map<String, dynamic>.from(body['data'] ?? {});

    return LogisticApiPagination<LogisticStockApi>.fromJson(
      pagination,
      LogisticStockApi.fromJson,
    );
  }

  Future<Map<String, dynamic>> getDetail(int id) async {
    final response = await api.get('/logistik/stok/$id');

    final body = Map<String, dynamic>.from(response.data);

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal mengambil detail stok');
    }

    final data = body['data'];

    if (data is! Map) {
      throw Exception('Format data detail stok tidak valid');
    }

    return Map<String, dynamic>.from(data);
  }
}
