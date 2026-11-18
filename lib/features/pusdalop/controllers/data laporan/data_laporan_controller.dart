import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/data_laporan/laporan_item_model.dart';
import '../../screens/ekspor_laporan_screen.dart';

class DataLaporanController extends ChangeNotifier {
  String _selectedStatusFilter = 'Semua';
  String _selectedSubdistrict = 'Semua kecamatan';
  String _searchQuery = '';

  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedSubdistrict => _selectedSubdistrict;

  final List<String> subdistricts = const [
    'Semua kecamatan',
    'Sumberbaru',
    'Panti',
    'Ambulu',
    'Patrang',
    'Jenggawah',
    'Kaliwates',
  ];

  final List<LaporanItemModel> _allReports = const [
    LaporanItemModel(
      reportCode: 'LP-260930-018',
      disasterType: 'Banjir',
      subdistrict: 'Sumberbaru',
      village: 'Desa Yosorati',
      reportedTime: '08:35 WIB',
      dayGroup: 'Hari ini',
      statusType: LaporanStatusType.baru,
      icon: Icons.water_rounded,
    ),
    LaporanItemModel(
      reportCode: 'LP-260930-017',
      disasterType: 'Longsor',
      subdistrict: 'Panti',
      village: 'Desa Kemiri',
      reportedTime: '07:50 WIB',
      dayGroup: 'Hari ini',
      statusType: LaporanStatusType.baru,
      icon: Icons.terrain_rounded,
    ),
    LaporanItemModel(
      reportCode: 'LP-260930-012',
      disasterType: 'Angin kencang',
      subdistrict: 'Ambulu',
      village: 'Desa Sabrang',
      reportedTime: '06:20 WIB',
      dayGroup: 'Hari ini',
      statusType: LaporanStatusType.menuju,
      icon: Icons.air_rounded,
    ),
    LaporanItemModel(
      reportCode: 'LP-260930-009',
      disasterType: 'Kebakaran lahan',
      subdistrict: 'Patrang',
      village: 'Kel. Bintoro',
      reportedTime: '01:42 WIB',
      dayGroup: 'Hari ini',
      statusType: LaporanStatusType.ditangani,
      icon: Icons.local_fire_department_outlined,
    ),
    LaporanItemModel(
      reportCode: 'LP-260929-033',
      disasterType: 'Rumah roboh',
      subdistrict: 'Jenggawah',
      village: 'Desa Jatimulyo',
      reportedTime: '16:05 WIB',
      dayGroup: 'Kemarin',
      statusType: LaporanStatusType.selesai,
      icon: Icons.home_outlined,
    ),
    LaporanItemModel(
      reportCode: 'LP-260929-028',
      disasterType: 'Pohon tumbang',
      subdistrict: 'Kaliwates',
      village: 'Kel. Sempusari',
      reportedTime: '13:18 WIB',
      dayGroup: 'Kemarin',
      statusType: LaporanStatusType.selesai,
      icon: Icons.notifications_none_rounded,
    ),
  ];

  List<LaporanItemModel> get filteredReports {
    return _allReports.where((item) {
      final matchesStatus = switch (_selectedStatusFilter) {
        'Baru' => item.statusType == LaporanStatusType.baru,
        'Berlangsung' =>
          item.statusType == LaporanStatusType.menuju ||
              item.statusType == LaporanStatusType.ditangani,
        'Selesai' => item.statusType == LaporanStatusType.selesai,
        _ => true,
      };

      final matchesSubdistrict =
          _selectedSubdistrict == 'Semua kecamatan' ||
          item.subdistrict.toLowerCase() == _selectedSubdistrict.toLowerCase();

      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          item.disasterType.toLowerCase().contains(query) ||
          item.subdistrict.toLowerCase().contains(query) ||
          item.village.toLowerCase().contains(query) ||
          item.reportCode.toLowerCase().contains(query);

      return matchesStatus && matchesSubdistrict && matchesSearch;
    }).toList();
  }

  List<LaporanItemModel> get todayReports =>
      filteredReports.where((item) => item.dayGroup == 'Hari ini').toList();

  List<LaporanItemModel> get yesterdayReports =>
      filteredReports.where((item) => item.dayGroup == 'Kemarin').toList();

  void setStatusFilter(String filter) {
    if (_selectedStatusFilter == filter) return;
    _selectedStatusFilter = filter;
    notifyListeners();
  }

  void setSubdistrictFilter(String subdistrict) {
    if (_selectedSubdistrict == subdistrict) return;
    _selectedSubdistrict = subdistrict;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void onExportTap() {
    Get.to(() => const EksporLaporanScreen());
  }
}
