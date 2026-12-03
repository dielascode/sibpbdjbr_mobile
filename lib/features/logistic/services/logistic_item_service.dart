
import '../../../core/services/api_service.dart';
import '../models/logistic_item_model.dart';

class LogisticItemService {
  final ApiService api;

  LogisticItemService(this.api);

  Future<List<LogisticItemApi>> getItems() async {
    final response = await api.get('/logistik/items');

    final body = Map<String, dynamic>.from(response.data);

    if (body['success'] != true) {
      throw Exception(
        body['message'] ?? 'Gagal mengambil data barang',
      );
    }

    final rawData = body['data'];

    if (rawData is! List) {
      throw Exception('Format data barang tidak valid');
    }

    return rawData.map((item) {
      return LogisticItemApi.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<LogisticItemApi> getDetail(int id) async {
    final response = await api.get('/logistik/items/$id');

    final body = Map<String, dynamic>.from(response.data);

    if (body['success'] != true) {
      throw Exception(
        body['message'] ?? 'Gagal mengambil detail barang',
      );
    }

    return LogisticItemApi.fromJson(
      Map<String, dynamic>.from(body['data']),
    );
  }
}
