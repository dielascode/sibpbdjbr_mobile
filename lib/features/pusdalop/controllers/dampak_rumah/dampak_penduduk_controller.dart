import 'package:flutter/material.dart';

import '../../models/dampak_rumah/dampak_penduduk_model.dart';

class DampakPendudukController extends ChangeNotifier {
  final String reportId = '#TRC-2026-0941';
  final String urgencyLabel = 'Darurat';
  final String responseStatus = 'Respon\nAktif';

  DampakPendudukModel _dampakPenduduk = const DampakPendudukModel(
    kkTerdampak: 1,
    kkBeresiko: 2,
    kkMengungsi: 1,
    kkTertangani: 1,
    jiwaTerdampak: 2,
    jiwaMengungsi: 1,
    jiwaTertangani: 1,
    lansia: 2,
    balita: 1,
    ibuHamil: 1,
  );

  DampakKorbanModel _dampakKorban = const DampakKorbanModel(
    rusakRingan: 1,
    rusakSedang: 2,
    rusakBerat: 1,
  );

  DampakPendudukModel get dampakPenduduk => _dampakPenduduk;
  DampakKorbanModel get dampakKorban => _dampakKorban;

  void updateDampakPenduduk(Map<String, int> values) {
    _dampakPenduduk = _dampakPenduduk.copyWith(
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
    notifyListeners();
  }

  void updateDampakKorban(Map<String, int> values) {
    _dampakKorban = _dampakKorban.copyWith(
      rusakRingan: values['rusak_ringan'],
      rusakSedang: values['rusak_sedang'],
      rusakBerat: values['rusak_berat'],
    );
    notifyListeners();
  }
}
