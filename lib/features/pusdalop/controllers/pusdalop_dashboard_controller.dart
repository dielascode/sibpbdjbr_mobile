import 'package:get/get.dart';

import '../models/disaster_report_model.dart';

class PusdalopsDashboardController extends GetxController {
  final searchQuery = ''.obs;

  // Data dummy untuk tahap pengembangan UI.
  final reports = <DisasterReportModel>[
    DisasterReportModel(
      id: 'LP-260930-018',
      title: 'Banjir',
      location: 'Sumberbaru',
      time: '08:35 WIB',
      status: 'Baru',
      category: 'Bencana Alam',
      reportedAt: DateTime(2026, 9, 30, 8, 35),
    ),
    DisasterReportModel(
      id: 'LP-260930-017',
      title: 'Longsor',
      location: 'Panti',
      time: '07:50 WIB',
      status: 'Baru',
      category: 'Bencana Alam',
      reportedAt: DateTime(2026, 9, 30, 7, 50),
    ),
    DisasterReportModel(
      id: 'LP-260930-012',
      title: 'Angin kencang',
      location: 'Ambulu',
      time: '06:20 WIB',
      status: 'Berlangsung',
      category: 'Bencana Alam',
      reportedAt: DateTime(2026, 9, 30, 6, 20),
    ),
    DisasterReportModel(
      id: 'LP-260929-009',
      title: 'Kebakaran lahan',
      location: 'Patrang',
      time: '01:42 WIB',
      status: 'Ditangani',
      category: 'Kebakaran',
      reportedAt: DateTime(2026, 9, 29, 1, 42),
    ),
  ].obs;

  List<DisasterReportModel> get filteredReports {
    final query = searchQuery.value.trim().toLowerCase();

    if (query.isEmpty) return reports;

    return reports.where((report) {
      return report.title.toLowerCase().contains(query) ||
          report.location.toLowerCase().contains(query) ||
          report.id.toLowerCase().contains(query);
    }).toList();
  }

  int get activeReportCount =>
      reports.where((report) => report.status != 'Selesai').length;

  int get newReportCount =>
      reports.where((report) => report.status == 'Baru').length;

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void showComingSoon(String feature) {
    Get.snackbar(
      'Informasi',
      '$feature akan tersedia pada tahap pengembangan berikutnya.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}
