
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';

import '../models/pusdalop_models.dart';
import '../services/pusdalop_service.dart';

class BuatLaporanController extends GetxController {
  final PusdalopService service = PusdalopService();

  // =====================================================
  // MAP
  // =====================================================

  final MapController mapController = MapController();

  final Rx<LatLng> selectedLocation =
      LatLng(-8.1724, 113.7000).obs;

  final RxBool isMapReady = false.obs;

  // =====================================================
  // LOADING
  // =====================================================

  final RxBool isLoadingMaster = false.obs;
  final RxBool isLoadingLocation = false.obs;
  final RxBool isSubmitting = false.obs;

  // =====================================================
  // MASTER DATA
  // =====================================================

  final Rxn<PusdalopMasterData> masterData =
      Rxn<PusdalopMasterData>();

  final Rxn<int> selectedEventId = Rxn<int>();
  final Rxn<int> selectedIncidentId = Rxn<int>();
  final Rxn<int> selectedSpotId = Rxn<int>();
  final Rxn<int> selectedSubdistrictId = Rxn<int>();
  final Rxn<int> selectedVillageId = Rxn<int>();

  List<PusdalopMasterItem> get events =>
      masterData.value?.events ?? [];

  List<PusdalopMasterItem> get incidents {
    if (selectedEventId.value == null) return [];

    return (masterData.value?.incidents ?? [])
        .where((item) => item.parentId == selectedEventId.value)
        .toList();
  }

  List<PusdalopMasterItem> get spots {
    if (selectedIncidentId.value == null) return [];

    return (masterData.value?.spots ?? [])
        .where((item) => item.parentId == selectedIncidentId.value)
        .toList();
  }

  List<PusdalopMasterItem> get subdistricts =>
      masterData.value?.subdistricts ?? [];

  List<PusdalopMasterItem> get villages {
    if (selectedSubdistrictId.value == null) return [];

    return (masterData.value?.villages ?? [])
        .where((item) => item.parentId == selectedSubdistrictId.value)
        .toList();
  }

  // =====================================================
  // TEXT CONTROLLERS
  // =====================================================

  final TextEditingController kronologiController =
      TextEditingController();

  final TextEditingController dusunController =
      TextEditingController();

  final TextEditingController kecamatanController =
      TextEditingController();

  final TextEditingController desaController =
      TextEditingController();

  // =====================================================
  // TANGGAL DAN WAKTU
  // =====================================================

  final Rx<DateTime> tanggalKejadian = DateTime.now().obs;

  final Rx<TimeOfDay> waktuKejadian =
      TimeOfDay.now().obs;

  // =====================================================
  // INITIALIZATION
  // =====================================================

  @override
  void onInit() {
    super.onInit();
    loadMasterData();
  }

  // =====================================================
  // LOAD MASTER DATA
  // =====================================================

  Future<void> loadMasterData() async {
    try {
      isLoadingMaster.value = true;

      final result = await service.getMasterData();

      masterData.value = result;
    } catch (e) {
      Get.snackbar(
        'Gagal Memuat Data',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMaster.value = false;
    }
  }

  // =====================================================
  // DROPDOWN: EVENT
  // =====================================================

  void selectEvent(int? id) {
    selectedEventId.value = id;
    selectedIncidentId.value = null;
    selectedSpotId.value = null;
  }

  // =====================================================
  // DROPDOWN: INCIDENT
  // =====================================================

  void selectIncident(int? id) {
    selectedIncidentId.value = id;
    selectedSpotId.value = null;
  }

  // =====================================================
  // DROPDOWN: SPOT
  // =====================================================

  void selectSpot(int? id) {
    selectedSpotId.value = id;
  }

  // =====================================================
  // DROPDOWN: KECAMATAN
  // =====================================================

  void selectSubdistrict(int? id) {
    selectedSubdistrictId.value = id;
    selectedVillageId.value = null;

    final selected = subdistricts
        .where((item) => item.id == id)
        .toList();

    kecamatanController.text =
        selected.isNotEmpty ? selected.first.name : '';

    desaController.clear();
  }

  // =====================================================
  // DROPDOWN: DESA
  // =====================================================

  void selectVillage(int? id) {
    selectedVillageId.value = id;

    final selected = villages
        .where((item) => item.id == id)
        .toList();

    desaController.text =
        selected.isNotEmpty ? selected.first.name : '';
  }

  // =====================================================
  // MAP READY
  // =====================================================

  void onMapReady() {
    isMapReady.value = true;
  }

  // =====================================================
  // SELECT LOCATION FROM MAP
  // =====================================================

  void selectMapLocation(LatLng point) {
    selectedLocation.value = point;
  }

  // =====================================================
  // GET CURRENT LOCATION
  // =====================================================

  Future<void> getCurrentLocation() async {
    if (isLoadingLocation.value) return;

    try {
      isLoadingLocation.value = true;

      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.snackbar(
          'GPS Tidak Aktif',
          'Aktifkan layanan lokasi pada perangkat.',
          snackPosition: SnackPosition.BOTTOM,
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
          'Izin Ditolak',
          'Aplikasi membutuhkan izin lokasi.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Izin Lokasi Ditolak',
          'Silakan aktifkan izin lokasi melalui pengaturan perangkat.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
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
        'Gagal Mengambil Lokasi',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingLocation.value = false;
    }
  }

  // =====================================================
  // SELECT DATE
  // =====================================================

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: tanggalKejadian.value,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      tanggalKejadian.value = picked;
    }
  }

  // =====================================================
  // SELECT TIME
  // =====================================================

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: waktuKejadian.value,
    );

    if (picked != null) {
      waktuKejadian.value = picked;
    }
  }

  // =====================================================
  // VALIDATION
  // =====================================================

  bool validateForm() {
    if (selectedEventId.value == null) {
      Get.snackbar('Perhatian', 'Pilih jenis kejadian terlebih dahulu.');
      return false;
    }

    if (selectedIncidentId.value == null) {
      Get.snackbar('Perhatian', 'Pilih jenis bencana terlebih dahulu.');
      return false;
    }

    if (selectedSpotId.value == null) {
      Get.snackbar('Perhatian', 'Pilih jenis bencana per titik.');
      return false;
    }

    if (selectedSubdistrictId.value == null) {
      Get.snackbar('Perhatian', 'Pilih kecamatan terlebih dahulu.');
      return false;
    }

    if (selectedVillageId.value == null) {
      Get.snackbar('Perhatian', 'Pilih desa terlebih dahulu.');
      return false;
    }

    if (kronologiController.text.trim().isEmpty) {
      Get.snackbar('Perhatian', 'Kronologi kejadian wajib diisi.');
      return false;
    }

    return true;
  }

  // =====================================================
  // SUBMIT REPORT
  // =====================================================

  Future<void> submitReport() async {
    if (isSubmitting.value) return;

    if (!validateForm()) return;

    try {
      isSubmitting.value = true;

      final Map<String, dynamic> payload = {
        'date': DateFormat('yyyy-MM-dd')
            .format(tanggalKejadian.value),

        'event_id': selectedEventId.value,
        'incident_id': selectedIncidentId.value,
        'spot_id': selectedSpotId.value,
        'subdistrict_id': selectedSubdistrictId.value,
        'village_id': selectedVillageId.value,

        'hamlet': dusunController.text.trim().isEmpty
            ? null
            : dusunController.text.trim(),

        'latitude': selectedLocation.value.latitude,
        'longitude': selectedLocation.value.longitude,

        'desc': kronologiController.text.trim(),
      };

      final response = await service.createReport(payload);

      final responseData = response['data'];

      final reportId = responseData is Map
          ? responseData['id']
          : null;

      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Laporan Berhasil',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            reportId != null
                ? 'Laporan kejadian berhasil dikirim dengan ID #$reportId.'
                : 'Laporan kejadian berhasil dikirim.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
                Get.back();
              },
              child: const Text('Selesai'),
            ),
          ],
        ),
        barrierDismissible: false,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Mengirim Laporan',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void onClose() {
    kronologiController.dispose();
    dusunController.dispose();
    kecamatanController.dispose();
    desaController.dispose();

    super.onClose();
  }
}
