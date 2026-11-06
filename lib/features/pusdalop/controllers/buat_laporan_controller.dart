
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class BuatLaporanController extends GetxController {
  // Controller OpenStreetMap
  final MapController mapController = MapController();

  // Status apakah peta sudah siap digunakan
  final isMapReady = false.obs;

  void onMapReady() {
    isMapReady.value = true;
  }

  // Lokasi awal peta
  final Rx<LatLng> selectedLocation =
      LatLng(-8.1724, 113.7000).obs;

  // Memperbarui lokasi ketika pengguna mengetuk peta
  void updateLocation(LatLng point) {
    selectedLocation.value = point;
  }

  // Text controllers
  final kronologiController = TextEditingController();
  final kecamatanController = TextEditingController();
  final desaController = TextEditingController();
  final dusunController = TextEditingController();

  // Form state
  final tanggalKejadian = DateTime.now().obs;
  final waktuKejadian = TimeOfDay.now().obs;

  final jenisKejadian = RxnString();
  final jenisBencana = RxnString();
  final bencanaPerTitik = RxnString();

  // Dummy dropdown
  final jenisKejadianList = [
    'Bencana Alam',
    'Bencana Non Alam',
    'Bencana Sosial',
  ];

  final jenisBencanaList = [
    'Banjir',
    'Tanah Longsor',
    'Angin Kencang',
    'Kebakaran',
    'Gempa Bumi',
    'Kekeringan',
  ];

  final bencanaTitikList = [
    'Permukiman',
    'Jalan Raya',
    'Fasilitas Umum',
    'Area Pertanian',
    'Hutan / Lahan',
    'Lainnya',
  ];

  final isLoadingLocation = false.obs;

  // Mengambil lokasi GPS
  Future<void> getCurrentLocation() async {
    try {
      isLoadingLocation.value = true;

      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.snackbar(
          'GPS Tidak Aktif',
          'Silakan aktifkan layanan lokasi perangkat.',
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
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Izin Lokasi',
          'Aktifkan izin lokasi melalui pengaturan aplikasi.',
        );

        await Geolocator.openAppSettings();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final newPosition = LatLng(
        position.latitude,
        position.longitude,
      );

      // Perbarui koordinat
      selectedLocation.value = newPosition;

      // Pindahkan tampilan peta ke lokasi GPS
      if (isMapReady.value) {
        mapController.move(newPosition, 17);
      }

      Get.snackbar(
        'Berhasil',
        'Koordinat lokasi berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Mengambil Lokasi',
        e.toString(),
      );
    } finally {
      isLoadingLocation.value = false;
    }
  }

  // Pilih lokasi dengan mengetuk peta
  void selectMapLocation(LatLng position) {
    updateLocation(position);
  }

  // Pilih tanggal
  Future<void> selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: tanggalKejadian.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      tanggalKejadian.value = picked;
    }
  }

  // Pilih waktu
  Future<void> selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: waktuKejadian.value,
    );

    if (picked != null) {
      waktuKejadian.value = picked;
    }
  }

  // Pengiriman sementara
  void submitReport() {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Laporan'),
        content: const Text(
          'Form laporan berhasil divalidasi. '
          'Data belum dikirim ke server karena backend belum terhubung.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    kronologiController.dispose();
    kecamatanController.dispose();
    desaController.dispose();
    dusunController.dispose();

    super.onClose();
  }
}
