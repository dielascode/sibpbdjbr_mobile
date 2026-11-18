import 'package:flutter/material.dart';
import '../../models/detail_dampak/detail_dampak_model.dart';

class DetailDampakController extends ChangeNotifier {
  final String reportId = '#TRC-2026-0941';
  final String urgencyLabel = 'Darurat';
  final String responseStatus = 'Respon\nAktif';

  final List<String> jenisInfrastrukturOptions = const [
    'Pendidikan',
    'Kesehatan',
    'Jembatan',
    'Jalan Raya',
    'Tempat Ibadah',
    'Fasilitas Umum',
  ];

  DampakRumahModel _dampakRumah = const DampakRumahModel(
    rusakRingan: 1,
    rusakSedang: 2,
    rusakBerat: 1,
    keterangan:
        'Hujan deras selama 4 jam berturut-turut mengakibatkan tanggul sungai Kalijompo meluap setinggi 70 cm. 15 rumah warga tergenang dan membutuhkan perahu karet evakuasi lansia.',
  );

  DampakInfrastrukturModel _dampakInfrastruktur = const DampakInfrastrukturModel(
    jenisInfrastruktur: 'Pendidikan',
    rusakRingan: 1,
    rusakSedang: 2,
    rusakBerat: 1,
    jumlah: 1,
    luasM2: 2,
    keterangan:
        'Hujan deras selama 4 jam berturut-turut mengakibatkan tanggul sungai Kalijompo meluap setinggi 70 cm. 15 rumah warga tergenang dan membutuhkan perahu karet evakuasi lansia.',
  );

  DampakRumahModel get dampakRumah => _dampakRumah;
  DampakInfrastrukturModel get dampakInfrastruktur => _dampakInfrastruktur;

  void saveDampakRumah(DampakRumahModel updated) {
    _dampakRumah = updated;
    notifyListeners();
  }

  void saveDampakInfrastruktur(DampakInfrastrukturModel updated) {
    _dampakInfrastruktur = updated;
    notifyListeners();
  }
}