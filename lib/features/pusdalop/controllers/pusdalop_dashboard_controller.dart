import 'package:get/get.dart';

import '../../../app/routes.dart';
import '../../../core/services/storage_service.dart';
import '../models/disaster_report_model.dart';
import '../services/pusdalop_service.dart';

class PusdalopsDashboardController extends GetxController {
  final PusdalopService _service = PusdalopService();

  final searchQuery = ''.obs;
  final isLoading = false.obs;
  final reports = <DisasterReportModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchReports();
  }

  Future<void> fetchReports() async {
    isLoading.value = true;
    try {
      final response = await _service.getReports(perPage: 100);
      final dataField = response['data'];
      final rawList = dataField is Map ? dataField['data'] : dataField;

      reports.clear();

      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map) {
            final id = item['id']?.toString() ?? '';
            final incidentName = item['incident_name']?.toString() ?? 'Bencana';
            final village = item['village_name']?.toString() ?? '';
            final subdistrict = item['subdistrict_name']?.toString() ?? '-';
            final location = village.isNotEmpty
                ? '$village, $subdistrict'
                : subdistrict;
            final date = item['date']?.toString() ?? '';
            final statusVal = item['validation_status']?.toString();

            final status = switch (statusVal) {
              'approved' => 'Selesai',
              'rejected' => 'Ditolak',
              'pending' => 'Baru',
              _ => 'Ditangani',
            };

            reports.add(
              DisasterReportModel(
                id: 'LP-$id',
                title: incidentName,
                location: location,
                time: date,
                status: status,
                category: item['event_name']?.toString() ?? 'Bencana Alam',
                reportedAt: DateTime.tryParse(date) ?? DateTime.now(),
              ),
            );
          }
        }
      }
    } catch (_) {
      // jika belum ada koneksi tetap pertahankan list kosong atau fallback
    } finally {
      isLoading.value = false;
    }
  }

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

  Future<void> logout() async {
    try {
      final storage = Get.find<StorageService>();
      await storage.removeToken();
    } catch (_) {}
    Get.offAllNamed(AppRoutes.home);
  }
}
