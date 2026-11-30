import 'dart:math';

import 'package:get/get.dart';
import '../../../core/services/api_service.dart';
import '../models/pusdalop_models.dart';


class PusdalopService {
  final ApiService _api = Get.find<ApiService>();
  Future<PusdalopMasterData> getMasterData() async {
    try {
      final response = await _api.get('/pusdalop/master-data');

      final body = Map<String, dynamic>.from(response.data);

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Gagal mengambil master data.');
      }

      final data = Map<String, dynamic>.from(body['data']);

      return PusdalopMasterData.fromJson(data);
    } catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  Future<Map<String, dynamic>> createReport(
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _api.post('/pusdalop/laporan', data: payload);

      final body = Map<String, dynamic>.from(response.data);

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Laporan gagal disimpan.');
      }

      return body;
    } catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  String _errorMessage(dynamic error) {
    // Ambil pesan validasi Laravel jika tersedia.
    try {
      final response = error.response;
      if (response?.data is Map) {
        final data = Map<String, dynamic>.from(response.data);

        if (data['errors'] is Map) {
          final errors = Map<String, dynamic>.from(data['errors']);

          return errors.values
              .map((value) {
                if (value is List && value.isNotEmpty) {
                  return value.first.toString();
                }
                return value.toString();
              })
              .join('\n');
        }

        if (data['message'] != null) {
          return data['message'].toString();
        }
      }
    } catch (_) {}

    return error.toString().replaceFirst('Exception: ', '');
  }

  // ---------------- Detail Dampak ----------------
  Future<DampakLain> getDampak(String laporanId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const DampakLain(
      nama: 'Jalan',
      rusakRingan: 1,
      rusakSedang: 2,
      rusakBerat: 1,
      jumlah: 1,
      luas: '2',
      keterangan:
          'Hujan deras selama 4 jam berturut-turut mengakibatkan tanggul sungai '
          'Kalijompo meluap setinggi 70 cm. 15 rumah warga tergenang dan '
          'membutuhkan perahu karet evakuasi lansia.',
    );
  }

  Future<void> simpanDampak(String laporanId, DampakLain data) async {
    // TODO: POST/PUT ke Laravel
    await Future.delayed(const Duration(milliseconds: 600));
  }

  // ---------------- Dokumentasi ----------------
  Future<List<FotoLapangan>> getFoto(String laporanId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const [
      FotoLapangan(id: '1', waktu: '08:14 WIB'),
      FotoLapangan(id: '2', waktu: '08:15 WIB'),
    ];
  }

  Future<void> simpanFoto(String laporanId, List<FotoLapangan> foto) async {
    // TODO: upload multipart ke Laravel
    await Future.delayed(const Duration(milliseconds: 600));
  }

  // ---------------- Detail Laporan (dipakai halaman Detail Dampak) ----------------
  Future<Map<String, dynamic>> getDetailLaporan(String laporanId) async {
    try {
      final res = await _api.get('/pusdalop/laporan/$laporanId');
      final body = Map<String, dynamic>.from(res.data);

      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Gagal mengambil detail laporan.');
      }
      return Map<String, dynamic>.from(body['data']);
    } catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  Future<void> saveDampakPenduduk(
    String laporanId,
    Map<String, dynamic> body,
  ) async {
    try {
      await _api.put(
        '/pusdalop/laporan/$laporanId/dampak-penduduk',
        data: body,
      );
    } catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  Future<void> saveKorban(String laporanId, Map<String, dynamic> body) async {
    try {
      await _api.put('/pusdalop/laporan/$laporanId/korban', data: body);
    } catch (e) {
      throw Exception(_errorMessage(e));
    }
  }
  // ---------------- Riwayat Penanganan ----------------
  Future<RiwayatPenanganan> getRiwayat(String laporanId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const RiwayatPenanganan(
      idLaporan: 'LP-260930-018',
      judul: 'Banjir Sumberbaru',
      durasi: '3j 10m',
      statusLabel: 'DALAM PENANGANAN',
      steps: [
        RiwayatStep(
          judul: 'Dalam Penanganan',
          waktu: '10:32',
          keterangan: 'Tim tiba dan memulai evakuasi • AR',
        ),
        RiwayatStep(
          judul: 'Menuju Lokasi',
          waktu: '09:05',
          keterangan: 'Tim Reaksi Cepat 02 berangkat',
        ),
        RiwayatStep(
          judul: 'Tim Ditugaskan',
          waktu: '08:52',
          keterangan: 'Ditugaskan oleh Dinda Maharani',
        ),
        RiwayatStep(
          judul: 'Laporan Terverifikasi',
          waktu: '08:45',
          keterangan: 'Verifikasi melalui call center',
        ),
        RiwayatStep(
          judul: 'Laporan Dibuat',
          waktu: '08:35',
          keterangan: 'Sumber: Call center 112',
        ),
      ],
      umpanBalik: UmpanBalik(
        judul: 'Evakuasi 18 warga dan pemasangan tali pengaman',
        deskripsi: 'Ketinggian air mulai turun. Akses kendaraan roda dua masih terbatas.',
        jumlahFoto: 3,
      ),
    );
  }

  // ---------------- Ekspor Laporan ----------------
  /// Perkiraan jumlah laporan sesuai filter. `null` = semua.
  Future<int> hitungLaporan({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));
    var n = 40;
    if (jenis != null) n -= 14;
    if (kecamatan != null) n -= 12;
    if (status != null) n -= 10;
    final hari = min(30, max(1, selesai.difference(mulai).inDays + 1));
    return max(0, (n * hari / 30).round());
  }

  /// TODO: panggil endpoint ekspor Laravel, simpan file (path_provider),
  /// lalu buka (open_filex).
  Future<void> eksporLaporan({
    required DateTime mulai,
    required DateTime selesai,
    String? jenis,
    String? kecamatan,
    String? status,
    required String format,
    required String namaFile,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
  }
}