import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as g;
import 'package:share_plus/share_plus.dart';

import '../../../core/services/api_service.dart';
import '../models/pusdalop_models.dart';

class PusdalopService {
  final ApiService _api = g.Get.find<ApiService>();

  // ============================================================
  // HELPER
  // ============================================================

  String _cleanId(String id) => id.replaceFirst(RegExp(r'^LP-'), '');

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
  // DAFTAR LAPORAN (GET /pusdalop/laporan)
  // ============================================================

  Future<Map<String, dynamic>> getReports({
    int? subdistrictId,
    String? validationStatus,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'per_page': perPage,
        if (subdistrictId != null) 'subdistrict_id': subdistrictId,
        if (validationStatus != null && validationStatus.isNotEmpty)
          'validation_status': validationStatus,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };

      final response = await _api.dio.get(
        '/pusdalop/laporan',
        queryParameters: query,
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      return {};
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
      final id = _cleanId(laporanId);
      final response = await _api.dio.get('/pusdalop/laporan/$id');
      final data = _unwrap(response.data);
      return data is Map ? Map<String, dynamic>.from(data) : {};
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DAMPAK RUMAH
  // ============================================================

  Future<void> saveDampakRumah(
    String laporanId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final id = _cleanId(laporanId);
      await _api.dio.put(
        '/pusdalop/laporan/$id/dampak-rumah',
        data: payload,
      );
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
      final id = _cleanId(laporanId);
      await _api.dio.put(
        '/pusdalop/laporan/$id/dampak-penduduk',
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
      final id = _cleanId(laporanId);
      await _api.dio.put('/pusdalop/laporan/$id/korban', data: payload);
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DAMPAK INFRASTRUKTUR
  // ============================================================

  Future<void> saveDampakInfrastruktur(
    String laporanId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final id = _cleanId(laporanId);
      await _api.dio.post(
        '/pusdalop/laporan/$id/dampak-infrastruktur',
        data: payload,
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DETAIL DAMPAK LAIN
  // ============================================================

  Future<DampakLain> getDampak(String laporanId) async {
    try {
      final detail = await getDetailLaporan(laporanId);
      final others = detail['other_impacts'];
      if (others is List && others.isNotEmpty) {
        final first = others.first as Map;
        return DampakLain(
          nama: first['name']?.toString() ?? '',
          rusakRingan: int.tryParse('${first['light_damaged']}') ?? 0,
          rusakSedang: int.tryParse('${first['medium_damaged']}') ?? 0,
          rusakBerat: int.tryParse('${first['heavy_damaged']}') ?? 0,
          jumlah: int.tryParse('${first['qty']}') ?? 0,
          luas: first['wide']?.toString() ?? '',
          keterangan: first['desc']?.toString() ?? '',
        );
      }
    } catch (_) {}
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
    try {
      final id = _cleanId(laporanId);
      await _api.dio.post(
        '/pusdalop/laporan/$id/dampak-lainnya',
        data: {
          'name': dampak.nama,
          'qty': dampak.jumlah,
          'wide': double.tryParse(dampak.luas),
          'light_damaged': dampak.rusakRingan,
          'medium_damaged': dampak.rusakSedang,
          'heavy_damaged': dampak.rusakBerat,
          'desc': dampak.keterangan,
        },
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // DOKUMENTASI FOTO
  // ============================================================

  Future<List<FotoLapangan>> getFoto(String laporanId) async {
    try {
      final detail = await getDetailLaporan(laporanId);
      final docs = detail['documents'] ?? detail['incident_docs'];
      if (docs is List) {
        return docs.map((doc) {
          final id = doc['id']?.toString() ?? '';
          final time = doc['created_at']?.toString() ?? '';
          return FotoLapangan(id: id, waktu: time);
        }).toList();
      }
    } catch (_) {}
    return <FotoLapangan>[];
  }

  Future<void> simpanFoto(String laporanId, List<FotoLapangan> fotos) async {
    // Jika ada file fisik lokal yang perlu diunggah:
    final paths = fotos
        .map((f) => f.id)
        .where((p) => File(p).existsSync())
        .toList();

    if (paths.isEmpty) return;

    try {
      final id = _cleanId(laporanId);
      final formData = FormData();
      for (final p in paths) {
        formData.files.add(
          MapEntry(
            'files[]',
            await MultipartFile.fromFile(p, filename: p.split(Platform.pathSeparator).last),
          ),
        );
      }

      await _api.dio.post(
        '/pusdalop/laporan/$id/dokumentasi',
        data: formData,
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // RIWAYAT PENANGANAN
  // ============================================================

  Future<RiwayatPenanganan> getRiwayat(String laporanId) async {
    try {
      final detail = await getDetailLaporan(laporanId);
      final rawHistories = detail['handling_histories'];
      final list = <RiwayatStep>[];

      if (rawHistories is List) {
        for (final item in rawHistories) {
          if (item is Map) {
            list.add(
              RiwayatStep(
                judul: item['action']?.toString() ?? 'Tindakan',
                waktu: item['date']?.toString() ?? '',
                keterangan: item['desc']?.toString() ?? '',
              ),
            );
          }
        }
      }

      return RiwayatPenanganan(
        idLaporan: laporanId,
        judul: detail['incident']?['name']?.toString() ?? 'Laporan Kejadian',
        durasi: '1 Hari',
        statusLabel: detail['status_name']?.toString() ?? 'Dalam Penanganan',
        steps: list,
        umpanBalik: const UmpanBalik(
          judul: 'Penanganan Lapangan',
          deskripsi: 'Respon awal tim TRC BPBD Jember di lokasi kejadian.',
          jumlahFoto: 0,
        ),
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  Future<void> savePenanganan(
    String laporanId, {
    required String date,
    required String action,
    String? desc,
  }) async {
    try {
      final id = _cleanId(laporanId);
      await _api.dio.post(
        '/pusdalop/laporan/$id/penanganan',
        data: {
          'date': date,
          'action': action,
          if (desc != null && desc.isNotEmpty) 'desc': desc,
        },
      );
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ============================================================
  // HITUNG & EKSPOR LAPORAN
  // ============================================================

  Future<List<Map<String, dynamic>>> _fetchFilteredReports({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
  }) async {
    final response = await getReports(perPage: 100);
    final dataField = response['data'];
    final rawList = dataField is Map ? dataField['data'] : dataField;

    if (rawList is! List) return [];

    final startDay = DateTime(mulai.year, mulai.month, mulai.day);
    final endDay = DateTime(selesai.year, selesai.month, selesai.day, 23, 59, 59);

    final result = <Map<String, dynamic>>[];
    for (final item in rawList) {
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);

      final dateStr = row['date']?.toString() ?? '';
      final dt = DateTime.tryParse(dateStr);
      if (dt != null && (dt.isBefore(startDay) || dt.isAfter(endDay))) {
        continue;
      }

      if (jenis != null && jenis.isNotEmpty) {
        final inc = (row['incident_name'] ?? '').toString().toLowerCase();
        final evt = (row['event_name'] ?? '').toString().toLowerCase();
        if (!inc.contains(jenis.toLowerCase()) &&
            !evt.contains(jenis.toLowerCase())) {
          continue;
        }
      }

      if (kecamatan != null && kecamatan.isNotEmpty) {
        final sub = (row['subdistrict_name'] ?? '').toString().toLowerCase();
        if (!sub.contains(kecamatan.toLowerCase())) {
          continue;
        }
      }

      if (status != null && status.isNotEmpty) {
        final stName = (row['status_name'] ?? '').toString().toLowerCase();
        final valSt = (row['validation_status'] ?? '').toString().toLowerCase();
        if (!stName.contains(status.toLowerCase()) &&
            !valSt.contains(status.toLowerCase())) {
          continue;
        }
      }

      result.add(row);
    }
    return result;
  }

  Future<int> hitungLaporan({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
  }) async {
    try {
      final list = await _fetchFilteredReports(
        mulai: mulai,
        selesai: selesai,
        jenis: jenis,
        kecamatan: kecamatan,
        status: status,
      );
      return list.length;
    } catch (_) {}
    return 0;
  }

  Future<void> eksporLaporan({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
    required String format,
    required String namaFile,
  }) async {
    final list = await _fetchFilteredReports(
      mulai: mulai,
      selesai: selesai,
      jenis: jenis,
      kecamatan: kecamatan,
      status: status,
    );

    final buffer = StringBuffer();
    buffer.writeln('Kode,Tanggal,Jenis Bencana,Kejadian,Kecamatan,Desa,Status,Kronologi');
    for (final row in list) {
      String esc(dynamic v) =>
          '"${(v ?? '').toString().replaceAll('"', '""').replaceAll('\n', ' ')}"';
      buffer.writeln([
        esc('LP-${row['id'] ?? ''}'),
        esc(row['date']),
        esc(row['event_name']),
        esc(row['incident_name']),
        esc(row['subdistrict_name']),
        esc(row['village_name']),
        esc(row['status_name']),
        esc(row['desc']),
      ].join(','));
    }

    final exportName = namaFile.replaceAll(RegExp(r'\.(pdf|xlsx)$'), '.csv');
    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, name: exportName, mimeType: 'text/csv')],
        subject: 'Ekspor Laporan Pusdalops ($exportName)',
      ),
    );
  }
}
