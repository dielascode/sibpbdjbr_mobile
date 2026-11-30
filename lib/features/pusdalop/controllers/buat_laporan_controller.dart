
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';

import '../models/pusdalop_models.dart';
import '../services/pusdalop_service.dart';

class BuatLaporanController extends GetxController {
  final PusdalopService _service = PusdalopService();

  // MAP
  final MapController mapController = MapController();

  final selectedLocation = LatLng(-8.1724, 113.7000).obs;
  final isMapReady = false.obs;
  final isLoadingLocation = false.obs;

  // LOADING
  final isLoadingMaster = false.obs;
  final isSubmitting = false.obs;

  // FORM CONTROLLER
  final kronologiController = TextEditingController();
  final dusunController = TextEditingController();
  final jalanController = TextEditingController();
  final rtController = TextEditingController();
  final rwController = TextEditingController();

  // TANGGAL DAN WAKTU
  final tanggalKejadian = DateTime.now().obs;
  final waktuKejadian = TimeOfDay.now().obs;

  // MASTER DATA
  final masterData = Rxn<PusdalopMasterData>();

  // SELECTED ID
  final selectedEventId = Rxn<int>();
  final selectedIncidentId = Rxn<int>();
  final selectedSpotId = Rxn<int>();
  final selectedSubdistrictId = Rxn<int>();
  final selectedVillageId = Rxn<int>();

  // MASTER DATA GETTER
  List<PusdalopMasterItem> get events =>
      masterData.value?.events ?? [];

  List<PusdalopMasterItem> get incidents {
    if (selectedEventId.value == null) return [];

    return (masterData.value?.incidents ?? [])
        .where((e) => e.parentId == selectedEventId.value)
        .toList();
  }

  List<PusdalopMasterItem> get spots {
    if (selectedIncidentId.value == null) return [];

    return (masterData.value?.spots ?? [])
        .where((e) => e.parentId == selectedIncidentId.value)
        .toList();
  }

  List<PusdalopMasterItem> get subdistricts =>
      masterData.value?.subdistricts ?? [];

  List<PusdalopMasterItem> get villages {
    if (selectedSubdistrictId.value == null) return [];

    return (masterData.value?.villages ?? [])
        .where((e) => e.parentId == selectedSubdistrictId.value)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadMasterData();
  }

  // =========================================================
  // LOAD MASTER DATA
  // =========================================================

  Future<void> loadMasterData() async {
    isLoadingMaster.value = true;

    try {
      final result = await _service.getMasterData();
      masterData.value = result;
    } catch (e) {
      Get.snackbar(
        'Gagal memuat data',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMaster.value = false;
    }
  }

  // =========================================================
  // DROPDOWN CASCADING
  // =========================================================

  void selectEvent(int? value) {
    selectedEventId.value = value;
    selectedIncidentId.value = null;
    selectedSpotId.value = null;
  }

  void selectIncident(int? value) {
    selectedIncidentId.value = value;
    selectedSpotId.value = null;
  }

  void selectSpot(int? value) {
    selectedSpotId.value = value;
  }

  void selectSubdistrict(int? value) {
    selectedSubdistrictId.value = value;
    selectedVillageId.value = null;
  }

  void selectVillage(int? value) {
    selectedVillageId.value = value;
  }

  // =========================================================
  // TANGGAL DAN WAKTU
  // =========================================================

  Future<void> selectDate(BuildContext context) async {
    final result = await showDatePicker(
      context: context,
      initialDate: tanggalKejadian.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (result != null) {
      tanggalKejadian.value = result;
    }
  }

  Future<void> selectTime(BuildContext context) async {
    final result = await showTimePicker(
      context: context,
      initialTime: waktuKejadian.value,
    );

    if (result != null) {
      waktuKejadian.value = result;
    }
  }

  // =========================================================
  // MAP
  // =========================================================

  void onMapReady() {
    isMapReady.value = true;
  }

  void selectMapLocation(LatLng location) {
    selectedLocation.value = location;
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;

      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.snackbar(
          'GPS tidak aktif',
          'Aktifkan layanan lokasi pada perangkat.',
        );
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        Get.snackbar(
          'Izin ditolak',
          'Aplikasi membutuhkan izin lokasi.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Izin lokasi diblokir',
          'Aktifkan izin lokasi melalui pengaturan browser/perangkat.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      selectedLocation.value = location;

      if (isMapReady.value) {
        mapController.move(location, 16);
      }
    } catch (e) {
      Get.snackbar(
        'Gagal mengambil lokasi',
        e.toString(),
      );
    } finally {
      isLoadingLocation.value = false;
    }
  }

  // =========================================================
  // VALIDASI
  // =========================================================

  bool validateForm() {
    if (selectedEventId.value == null ||
        selectedIncidentId.value == null ||
        selectedSpotId.value == null ||
        selectedSubdistrictId.value == null ||
        selectedVillageId.value == null) {
      Get.snackbar(
        'Data belum lengkap',
        'Pilih seluruh data kejadian dan lokasi administratif.',
      );
      return false;
    }

    if (kronologiController.text.trim().isEmpty) {
      Get.snackbar(
        'Data belum lengkap',
        'Kronologi kejadian wajib diisi.',
      );
      return false;
    }

    return true;
  }

  // =========================================================
  // SUBMIT LAPORAN
  // =========================================================

  Future<void> submitReport() async {
    if (isSubmitting.value) return;
    if (!validateForm()) return;

    isSubmitting.value = true;

    try {
      final Map<String, dynamic> payload = {
        'date': DateFormat('yyyy-MM-dd')
            .format(tanggalKejadian.value),

        'event_id': selectedEventId.value,
        'incident_id': selectedIncidentId.value,
        'spot_id': selectedSpotId.value,
        'subdistrict_id': selectedSubdistrictId.value,
        'village_id': selectedVillageId.value,

        'hamlet': dusunController.text.trim(),
        'street': jalanController.text.trim(),
        'rt': rtController.text.trim(),
        'rw': rwController.text.trim(),

        'latitude': selectedLocation.value.latitude,
        'longitude': selectedLocation.value.longitude,

        'desc': kronologiController.text.trim(),
      };

      final response = await _service.createReport(payload);

      final id = response['id'];

      Get.dialog(
        AlertDialog(
          title: const Text('Laporan berhasil dibuat'),
          content: Text(
            id != null
                ? 'Laporan berhasil dikirim dengan ID: $id'
                : 'Laporan berhasil dikirim.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
                Get.back(result: true);
              },
              child: const Text('OK'),
            ),
          ],
        ),
        barrierDismissible: false,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal mengirim laporan',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    kronologiController.dispose();
    dusunController.dispose();
    jalanController.dispose();
    rtController.dispose();
    rwController.dispose();

    super.onClose();
  }
}
