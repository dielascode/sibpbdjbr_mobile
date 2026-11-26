import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';

import '../controllers/buat_laporan_controller.dart';
import '../models/pusdalop_models.dart';

class BuatLaporanScreen extends StatefulWidget {
  const BuatLaporanScreen({super.key});

  @override
  State<BuatLaporanScreen> createState() => _BuatLaporanScreenState();
}

class _BuatLaporanScreenState extends State<BuatLaporanScreen> {
  late final BuatLaporanController controller;
  final formKey = GlobalKey<FormState>();

  static const Color navy = Color(0xFF12385F);
  static const Color orange = Color(0xFFFF6B00);
  static const Color background = Color(0xFFF4F7FB);

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<BuatLaporanController>()
        ? Get.find<BuatLaporanController>()
        : Get.put(BuatLaporanController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<BuatLaporanController>()) {
      Get.delete<BuatLaporanController>();
    }
    super.dispose();
  }

  Widget _sectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7, top: 13),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF344054),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF98A2B3)),
      prefixIcon: icon != null
          ? Icon(icon, size: 17, color: Colors.blueGrey)
          : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: navy, width: 1.3),
      ),
    );
  }

  Widget _masterDropdown({
    required String hint,
    required List<PusdalopMasterItem> items,
    required int? selectedId,
    required ValueChanged<int?> onChanged,
    IconData? icon,
    bool enabled = true,
  }) {
    final validId = items.any((item) => item.id == selectedId)
        ? selectedId
        : null;

    return DropdownButtonFormField<int>(
      value: validId,
      isExpanded: true,
      decoration: _inputDecoration(hint, icon: icon),
      hint: Text(
        hint,
        style: const TextStyle(fontSize: 12, color: Color(0xFF98A2B3)),
      ),
      items: items.map((item) {
        return DropdownMenuItem<int>(
          value: item.id,
          child: Text(
            item.name,
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: enabled ? onChanged : null,
      validator: (value) {
        if (value == null) {
          return 'Bagian ini wajib dipilih';
        }
        return null;
      },
    );
  }

  Widget _dateTimeField() {
    return Obx(() {
      final date = controller.tanggalKejadian.value;
      final time = controller.waktuKejadian.value;

      return Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => controller.selectDate(context),
              child: InputDecorator(
                decoration: _inputDecoration(
                  'Tanggal kejadian',
                  icon: Icons.calendar_today_outlined,
                ),
                child: Text(
                  DateFormat('dd MMM yyyy', 'id_ID').format(date),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: InkWell(
              onTap: () => controller.selectTime(context),
              child: InputDecorator(
                decoration: _inputDecoration(
                  'Waktu kejadian',
                  icon: Icons.access_time,
                ),
                child: Text(
                  time.format(context),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _locationMap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Koordinat Titik Kejadian (GPS)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF344054),
                ),
              ),
            ),
            Obx(
              () => TextButton.icon(
                onPressed: controller.isLoadingLocation.value
                    ? null
                    : controller.getCurrentLocation,
                icon: controller.isLoadingLocation.value
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: orange,
                        ),
                      )
                    : const Icon(Icons.my_location, size: 15, color: orange),
                label: Text(
                  controller.isLoadingLocation.value ? 'Memuat...' : 'Perbarui',
                  style: const TextStyle(
                    fontSize: 11,
                    color: orange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Obx(() {
          final location = controller.selectedLocation.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 280,
                  child: FlutterMap(
                    mapController: controller.mapController,
                    options: MapOptions(
                      initialCenter: location,
                      initialZoom: 15,
                      onMapReady: controller.onMapReady,
                      onTap: (tapPosition, point) {
                        controller.selectMapLocation(point);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.sibpbdjbr_mobile',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: location,
                            width: 45,
                            height: 45,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 42,
                            ),
                          ),
                        ],
                      ),
                      RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution('OpenStreetMap contributors'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Latitude: ${location.latitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Longitude: ${location.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 5),
              const Text(
                'Ketuk peta untuk menentukan titik lokasi kejadian.',
                style: TextStyle(fontSize: 10, color: Color(0xFF718096)),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildForm() {
    return Obx(() {
      if (controller.isLoadingMaster.value) {
        return const Padding(
          padding: EdgeInsets.all(35),
          child: Center(child: CircularProgressIndicator(color: navy)),
        );
      }

      final master = controller.masterData.value;

      if (master == null) {
        return Column(
          children: [
            const Text(
              'Master data belum berhasil dimuat.',
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
            TextButton.icon(
              onPressed: controller.loadMasterData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        );
      }

      return Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionLabel('Tanggal & waktu kejadian'),
            _dateTimeField(),

            _sectionLabel('Jenis Kejadian'),
            _masterDropdown(
              hint: 'Pilih jenis kejadian',
              items: controller.events,
              selectedId: controller.selectedEventId.value,
              onChanged: controller.selectEvent,
              icon: Icons.warning_amber_rounded,
            ),

            _sectionLabel('Jenis bencana'),
            _masterDropdown(
              hint: controller.selectedEventId.value == null
                  ? 'Pilih jenis kejadian dahulu'
                  : 'Pilih jenis bencana',
              items: controller.incidents,
              selectedId: controller.selectedIncidentId.value,
              onChanged: controller.selectIncident,
              icon: Icons.landscape_outlined,
              enabled: controller.selectedEventId.value != null,
            ),

            _sectionLabel('Jenis bencana per titik'),
            _masterDropdown(
              hint: controller.selectedIncidentId.value == null
                  ? 'Pilih jenis bencana dahulu'
                  : 'Pilih bencana per titik',
              items: controller.spots,
              selectedId: controller.selectedSpotId.value,
              onChanged: controller.selectSpot,
              icon: Icons.place_outlined,
              enabled: controller.selectedIncidentId.value != null,
            ),

            _sectionLabel('Lokasi / Kecamatan'),
            _masterDropdown(
              hint: 'Pilih kecamatan',
              items: controller.subdistricts,
              selectedId: controller.selectedSubdistrictId.value,
              onChanged: controller.selectSubdistrict,
              icon: Icons.location_on_outlined,
            ),

            _sectionLabel('Desa / Kelurahan'),
            _masterDropdown(
              hint: controller.selectedSubdistrictId.value == null
                  ? 'Pilih kecamatan dahulu'
                  : 'Pilih desa / kelurahan',
              items: controller.villages,
              selectedId: controller.selectedVillageId.value,
              onChanged: controller.selectVillage,
              icon: Icons.map_outlined,
              enabled: controller.selectedSubdistrictId.value != null,
            ),

            _sectionLabel('Dusun'),
            TextFormField(
              controller: controller.dusunController,
              decoration: _inputDecoration(
                'Masukkan dusun',
                icon: Icons.home_work_outlined,
              ),
            ),

            _sectionLabel('Kronologi singkat'),
            TextFormField(
              controller: controller.kronologiController,
              minLines: 3,
              maxLines: 5,
              decoration: _inputDecoration('Tuliskan kronologi kejadian...'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Kronologi wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),
            _locationMap(),

            const SizedBox(height: 20),

            Obx(
              () => ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.submitReport,
                child: controller.isSubmitting.value
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('Mengirim laporan...'),
                        ],
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.send_outlined, size: 17),
                          SizedBox(width: 8),
                          Text('Kirim Laporan Kejadian'),
                        ],
                      ),
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: navy),
        ),
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Buat Laporan',
              style: TextStyle(
                color: Color(0xFF25344B),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Informasi kejadian',
              style: TextStyle(color: Color(0xFF8492A6), fontSize: 10),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: orange,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              physics: const BouncingScrollPhysics(),
              child: _buildForm(),
            ),
          ),
        ],
      ),
    );
  }
}
