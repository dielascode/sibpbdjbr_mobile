import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

/// Mengambil data master yang dipakai pada dropdown transaksi logistik.
class LogisticMasterDataService {
  final ApiService _api = Get.find<ApiService>();

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final response = await _api.get(path);
    final body = Map<String, dynamic>.from(response.data as Map);

    if (body['success'] == false) {
      throw Exception(body['message']?.toString() ?? 'Gagal mengambil data master.');
    }

    dynamic raw = body['data'];
    // Mendukung response collection biasa maupun Laravel pagination.
    if (raw is Map && raw['data'] is List) raw = raw['data'];
    if (raw is! List) {
      throw Exception('Format data dari $path tidak sesuai.');
    }

    return raw
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getSources() => _getList('/logistik/sumber');
  Future<List<Map<String, dynamic>>> getStorages() => _getList('/logistik/gudang');
  Future<List<Map<String, dynamic>>> getUnits() => _getList('/logistik/satuan');
  Future<List<Map<String, dynamic>>> getIncidentReports() =>
      _getList('/logistik/laporan-insiden');
}
