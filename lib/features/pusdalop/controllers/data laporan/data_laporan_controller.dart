import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/data_laporan/laporan_item_model.dart';
import '../../screens/ekspor_laporan_screen.dart';
import '../../services/pusdalop_service.dart';

class DataLaporanController extends ChangeNotifier {
  final PusdalopService _service = PusdalopService();

  String _selectedStatusFilter = 'Semua';
  String _selectedSubdistrict = 'Semua kecamatan';
  String _searchQuery = '';
  bool isLoading = false;
  String? errorMessage;

  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedSubdistrict => _selectedSubdistrict;

  final List<String> subdistricts = [
    'Semua kecamatan',
    'Sumberbaru',
    'Panti',
    'Ambulu',
    'Patrang',
    'Jenggawah',
    'Kaliwates',
  ];

  final List<LaporanItemModel> _allReports = [];

  DataLaporanController() {
    fetchReports();
  }

  Future<void> fetchReports() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getReports(perPage: 100);
      final dataField = response['data'];
      final rawList = dataField is Map ? dataField['data'] : dataField;

      _allReports.clear();
      final dynamicSubdistricts = <String>{'Semua kecamatan'};

      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map) {
            final id = item['id']?.toString() ?? '';
            final incidentName = item['incident_name']?.toString() ?? 'Bencana';
            final subdistrict = item['subdistrict_name']?.toString() ?? '-';
            final village = item['village_name']?.toString() ?? '-';
            final date = item['date']?.toString() ?? '';
            final statusVal = item['validation_status']?.toString();

            if (subdistrict.isNotEmpty && subdistrict != '-') {
              dynamicSubdistricts.add(subdistrict);
            }

            final statusType = switch (statusVal) {
              'approved' => LaporanStatusType.selesai,
              'pending' => LaporanStatusType.baru,
              _ => LaporanStatusType.ditangani,
            };

            final icon = switch (incidentName.toLowerCase()) {
              String s when s.contains('banjir') => Icons.water_rounded,
              String s when s.contains('longsor') => Icons.terrain_rounded,
              String s when s.contains('angin') => Icons.air_rounded,
              String s when s.contains('kebakaran') => Icons.local_fire_department_outlined,
              String s when s.contains('roboh') => Icons.home_outlined,
              _ => Icons.warning_amber_rounded,
            };

            _allReports.add(
              LaporanItemModel(
                reportCode: 'LP-$id',
                disasterType: incidentName,
                subdistrict: subdistrict,
                village: village,
                reportedTime: date,
                dayGroup: 'Laporan',
                statusType: statusType,
                validationStatus: statusVal?.toLowerCase() ?? '',
                icon: icon,
              ),
            );
          }
        }
      }

      if (dynamicSubdistricts.length > 1) {
        subdistricts
          ..clear()
          ..addAll(dynamicSubdistricts);
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<LaporanItemModel> get filteredReports {
    return _allReports.where((item) {
      final matchesStatus = switch (_selectedStatusFilter) {
        'Baru' => item.statusType == LaporanStatusType.baru,
        'Berlangsung' =>
          item.statusType == LaporanStatusType.menuju ||
              item.statusType == LaporanStatusType.ditangani,
        'Selesai' => item.statusType == LaporanStatusType.selesai,
        'Tervalidasi' => item.validationStatus == 'approved',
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

  List<LaporanItemModel> get todayReports => filteredReports;

  List<LaporanItemModel> get yesterdayReports => const [];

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
