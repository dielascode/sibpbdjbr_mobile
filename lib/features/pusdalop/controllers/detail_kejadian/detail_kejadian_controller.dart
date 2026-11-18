import 'package:flutter/material.dart';
import '../../models/detail_kejadian/detail_kejadian_model.dart';

class DetailKejadianController extends ChangeNotifier {
  late DetailKejadianModel _data;
  DetailKejadianModel get data => _data;

  bool _isRefreshingGps = false;
  bool get isRefreshingGps => _isRefreshingGps;

  DetailKejadianController() {
    _loadInitialData();
  }

  void _loadInitialData() {
    _data = const DetailKejadianModel(
      reportId: '#TRC-2026-0941',
      urgencyLabel: 'Darurat',
      responseStatus: 'Respon\nAktif',
      incidentDateTime: '30 Sep 2026 • 08:15 WIB',
      incidentCategory: 'Bencana Alam',
      disasterType: 'Banjir Luapan',
      subdistrict: 'Kecamatan Sumberbaru',
      addressDetail: 'Dusun Krajan RT 03 / RW 02, Desa Kaliglagah',
      chronology:
          'Hujan deras selama 4 jam berturut-turut mengakibatkan tanggul sungai Kalijompo meluap setinggi 70 cm. 15 rumah warga tergenang dan membutuhkan perahu karet evakuasi lansia.',
      gpsLocationLabel: 'Jl. Hayam Wuruk No. 45, Sumberbaru (Titik Nol Banjir)',
      gpsAccuracyText: 'Akurasi GPS ± 4 meter',
    );
  }

  Future<void> onRefreshGpsTap() async {
    if (_isRefreshingGps) return;
    _isRefreshingGps = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    _isRefreshingGps = false;
    notifyListeners();
  }

  void onExpandMapTap(BuildContext context) {
    debugPrint('Membuka peta layar penuh: ${_data.gpsLocationLabel}');
  }
}