import 'package:flutter/material.dart';
import 'package:sibpbdjbr_mobile/features/pusdalop/services/pusdalop_service.dart';

import '../../models/dampak_rumah/dampak_penduduk_model.dart';

class DampakPendudukController extends ChangeNotifier {
  /// ID angka dari database Laravel (dipakai untuk URL API), mis. '1'
  final String laporanId;

  DampakPendudukController({required this.laporanId});

  final _service = PusdalopService();

  // Tampilan header (belum ada di API, sementara tetap)
  final String reportId = '#TRC-2026-0941';
  final String urgencyLabel = 'Darurat';
  final String responseStatus = 'Respon\nAktif';

    // Status halaman
  bool isLoading = true;
  String? error;
  bool loadFailed = false;

  DampakPendudukModel _dampakPenduduk = const DampakPendudukModel(
    kkTerdampak: 0,
    kkBeresiko: 0,
    kkMengungsi: 0,
    kkTertangani: 0,
    jiwaTerdampak: 0,
    jiwaMengungsi: 0,
    jiwaTertangani: 0,
    lansia: 0,
    balita: 0,
    ibuHamil: 0,
  );

  DampakKorbanModel _dampakKorban = const DampakKorbanModel(
    luka: 0,
    meninggal: 0,
    hilang: 0,
  );

  DampakPendudukModel get dampakPenduduk => _dampakPenduduk;
  DampakKorbanModel get dampakKorban => _dampakKorban;

  // ---------- Ambil data dari Laravel ----------
    Future<void> load() async {
    isLoading = true;
    error = null;
    loadFailed = false;
    notifyListeners();
    try {
      final data = await _service.getDetailLaporan(laporanId);

      if (data['population_impacts'] != null) {
        _dampakPenduduk =
            DampakPendudukModel.fromJson(data['population_impacts']);
      }
      if (data['victims'] != null) {
        _dampakKorban = DampakKorbanModel.fromJson(data['victims']);
      }
    } catch (e) {
      error = 'Gagal memuat data: $e';
      loadFailed = true;
    }
    isLoading = false;
    notifyListeners();
  }

  // ---------- Simpan dampak penduduk ----------
  Future<bool> updateDampakPenduduk(Map<String, int> values) async {
    final baru = _dampakPenduduk.copyWith(
      kkTerdampak: values['kk_terdampak'],
      kkBeresiko: values['kk_beresiko'],
      kkMengungsi: values['kk_mengungsi'],
      kkTertangani: values['kk_tertangani'],
      jiwaTerdampak: values['jiwa_terdampak'],
      jiwaMengungsi: values['jiwa_mengungsi'],
      jiwaTertangani: values['jiwa_tertangani'],
      lansia: values['lansia'],
      balita: values['balita'],
      ibuHamil: values['ibu_hamil'],
    );

    try {
      await _service.saveDampakPenduduk(laporanId, baru.toJson());
      _dampakPenduduk = baru; // berubah di layar hanya kalau berhasil disimpan
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Gagal menyimpan: $e';
      notifyListeners();
      return false;
    }
  }

  // ---------- Simpan korban ----------
  Future<bool> updateDampakKorban(Map<String, int> values) async {
    final baru = _dampakKorban.copyWith(
      luka: values['luka'],
      meninggal: values['meninggal'],
      hilang: values['hilang'],
    );

    try {
      await _service.saveKorban(laporanId, baru.toJson());
      _dampakKorban = baru;
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Gagal menyimpan: $e';
      notifyListeners();
      return false;
    }
  }
}