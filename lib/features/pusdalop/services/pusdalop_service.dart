import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../models/pusdalop_models.dart';

class PusdalopService {
  final ApiService _api = Get.find<ApiService>();

  // ============================================================
  // HELPER
  // ============================================================

  dynamic _unwrap(dynamic response) {
    if (response is Map && response.containsKey('data')) {
      return response['data'];
    }
    return response;
  }

  String _errorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map) {
      if (data['message'] != null) {
        return data['message'].toString();
      }

      if (data['errors'] != null) {
        return data['errors'].toString();
      }
    }

    return e.message ?? 'Terjadi kesalahan pada server.';
  }

  // ============================================================
  // MASTER DATA
  // ============================================================

  Future<PusdalopMasterData> getMasterData() async {
    try {
      final response = await _api.dio.get('/pusdalop/master-data');

      final data = _unwrap(response.data);

      if (data is! Map<String, dynamic>) {
        throw Exception('Format master data tidak valid.');
      }

      return PusdalopMasterData.fromJson(data);
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // BUAT LAPORAN
  // ============================================================

  Future<Map<String, dynamic>> createReport(
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _api.dio.post('/pusdalop/laporan', data: payload);

      final data = _unwrap(response.data);

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      return {};
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DETAIL LAPORAN
  // ============================================================

  Future<Map<String, dynamic>> getDetailLaporan(String laporanId) async {
    try {
      final response = await _api.dio.get('/pusdalop/laporan/$laporanId');

      final data = _unwrap(response.data);
      return data is Map ? Map<String, dynamic>.from(data) : {};
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DAMPAK PENDUDUK
  // ============================================================

  Future<void> saveDampakPenduduk(
    String laporanId,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _api.dio.put(
        '/pusdalop/laporan/$laporanId/dampak-penduduk',
        data: payload,
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // KORBAN
  // ============================================================

  Future<void> saveKorban(
    String laporanId,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _api.dio.put('/pusdalop/laporan/$laporanId/korban', data: payload);
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DETAIL DAMPAK LAIN
  // ============================================================
  // MODE DEMO:
  // Endpoint dampak lain belum dipastikan.
  // Fungsi ini dibuat agar DetailDampakController tetap kompatibel.

  Future<DampakLain> getDampak(String laporanId) async {
    return DampakLain(
      nama: '',
      rusakRingan: 0,
      rusakSedang: 0,
      rusakBerat: 0,
      jumlah: 0,
      luas: '',
      keterangan: '',
    );
  }

  Future<void> simpanDampak(String laporanId, DampakLain dampak) async {
    // TODO: Hubungkan ke endpoint dampak lain.
  }

  // ============================================================
  // DOKUMENTASI FOTO
  // ============================================================
  // MODE DEMO:
  // Endpoint upload dokumentasi belum dipastikan.

  Future<List<FotoLapangan>> getFoto(String laporanId) async {
    return <FotoLapangan>[];
  }

  Future<void> simpanFoto(String laporanId, List<FotoLapangan> fotos) async {
    // TODO: Hubungkan ke endpoint dokumentasi.
  }

  // ============================================================
  // RIWAYAT PENANGANAN
  // ============================================================
  // MODE DEMO:
  // Endpoint riwayat belum dipastikan.

  Future<RiwayatPenanganan> getRiwayat(String laporanId) async {
    throw UnimplementedError('Endpoint riwayat penanganan belum dihubungkan.');
  }

  // ============================================================
  // HITUNG LAPORAN UNTUK EKSPOR
  // ============================================================
  // MODE DEMO:
  // Belum terhubung ke endpoint filter laporan.

  Future<int> hitungLaporan({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
  }) async {
    return 0;
  }

  // ============================================================
  // EKSPOR LAPORAN
  // ============================================================
  // MODE DEMO:
  // Belum terhubung ke endpoint ekspor PDF/Excel.

  Future<void> eksporLaporan({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
    required String format,
    required String namaFile,
  }) async {
    // TODO: Hubungkan dengan endpoint ekspor PDF/Excel.
  }
}
