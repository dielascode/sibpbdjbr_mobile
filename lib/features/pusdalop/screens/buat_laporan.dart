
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
  State<BuatLaporanScreen> createState() =>
      _BuatLaporanScreenState();
}

class _BuatLaporanScreenState extends State<BuatLaporanScreen> {
  final BuatLaporanController controller =
      Get.isRegistered<BuatLaporanController>()
          ? Get.find<BuatLaporanController>()
          : Get.put(BuatLaporanController());

  final formKey = GlobalKey<FormState>();

  static const Color navy = Color(0xFF12385F);
  static const Color background = Color(0xFFF7F9FC);
  static const Color orange = Color(0xFFFF8C00);

  InputDecoration _decoration(
    String label, {
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDCE2EA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDCE2EA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: navy, width: 1.5),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: navy,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ],
    );
  }

  Widget _masterDropdown({
    required String label,
    required List<PusdalopMasterItem> items,
    required int? value,
    required ValueChanged<int?> onChanged,
    bool enabled = true,
  }) {
    return DropdownButtonFormField<int>(
      value: items.any((item) => item.id == value) ? value : null,
      isExpanded: true,
      decoration: _decoration(label),
      hint: Text('Pilih $label'),
      items: items.map((item) {
        return DropdownMenuItem<int>(
          value: item.id,
          child: Text(
            item.name,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: enabled ? onChanged : null,
      validator: (value) {
        if (!enabled) return null;
        if (value == null) {
          return '$label wajib dipilih';
        }
        return null;
      },
    );
  }

  Widget _dateTimeField({
    required String label,
    required String value,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: _decoration(label, icon: icon),
        child: Text(
          value,
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  Widget _locationMap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Titik Lokasi Kejadian',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: navy,
                ),
              ),
            ),
            Obx(
              () => OutlinedButton.icon(
                onPressed: controller.isLoadingLocation.value
                    ? null
                    : controller.getCurrentLocation,
                icon: controller.isLoadingLocation.value
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.my_location, size: 17),
                label: const Text('Lokasi Saya'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 260,
            child: Obx(
              () => FlutterMap(
                mapController: controller.mapController,
                options: MapOptions(
                  initialCenter: controller.selectedLocation.value,
                  initialZoom: 14,
                  onMapReady: controller.onMapReady,
                  onTap: (tapPosition, point) {
                    controller.selectMapLocation(point);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.sibpbdjbr.mobile',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: controller.selectedLocation.value,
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
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFDCE2EA)),
            ),
            child: Text(
              'Latitude: ${controller.selectedLocation.value.latitude.toStringAsFixed(7)}\n'
              'Longitude: ${controller.selectedLocation.value.longitude.toStringAsFixed(7)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Ketuk peta untuk menentukan titik lokasi kejadian.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  void _submitForm() {
    if (formKey.currentState?.validate() ?? false) {
      controller.submitReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        foregroundColor: navy,
        title: const Text(
          'Buat Laporan',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoadingMaster.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _sectionTitle(
                'Informasi Kejadian',
                subtitle: 'Lengkapi informasi dasar kejadian bencana.',
              ),
              const SizedBox(height: 16),

              _dateTimeField(
                label: 'Tanggal Kejadian',
                value: DateFormat(
                  'dd MMMM yyyy',
                  'id_ID',
                ).format(controller.tanggalKejadian.value),
                icon: Icons.calendar_today_outlined,
                onTap: () => controller.selectDate(context),
              ),
              const SizedBox(height: 14),

              _dateTimeField(
                label: 'Waktu Kejadian',
                value: controller.waktuKejadian.value.format(context),
                icon: Icons.access_time,
                onTap: () => controller.selectTime(context),
              ),
              const SizedBox(height: 14),

              _masterDropdown(
                label: 'Jenis Bencana',
                items: controller.events,
                value: controller.selectedEventId.value,
                onChanged: controller.selectEvent,
              ),
              const SizedBox(height: 14),

              _masterDropdown(
                label: 'Kejadian',
                items: controller.incidents,
                value: controller.selectedIncidentId.value,
                enabled: controller.selectedEventId.value != null,
                onChanged: controller.selectIncident,
              ),
              const SizedBox(height: 14),

              _masterDropdown(
                label: 'Lokasi / Spot',
                items: controller.spots,
                value: controller.selectedSpotId.value,
                enabled: controller.selectedIncidentId.value != null,
                onChanged: controller.selectSpot,
              ),

              const SizedBox(height: 24),
              _sectionTitle(
                'Lokasi Administratif',
                subtitle: 'Masukkan alamat lokasi kejadian.',
              ),
              const SizedBox(height: 16),

              _masterDropdown(
                label: 'Kecamatan',
                items: controller.subdistricts,
                value: controller.selectedSubdistrictId.value,
                onChanged: controller.selectSubdistrict,
              ),
              const SizedBox(height: 14),

              _masterDropdown(
                label: 'Desa / Kelurahan',
                items: controller.villages,
                value: controller.selectedVillageId.value,
                enabled: controller.selectedSubdistrictId.value != null,
                onChanged: controller.selectVillage,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: controller.dusunController,
                decoration: _decoration(
                  'Dusun',
                  hint: 'Masukkan nama dusun',
                  icon: Icons.home_outlined,
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: controller.jalanController,
                decoration: _decoration(
                  'Jalan',
                  hint: 'Masukkan nama jalan',
                  icon: Icons.signpost_outlined,
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.rtController,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      decoration: _decoration(
                        'RT',
                        hint: '001',
                      ).copyWith(counterText: ''),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: controller.rwController,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      decoration: _decoration(
                        'RW',
                        hint: '001',
                      ).copyWith(counterText: ''),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              _sectionTitle(
                'Titik Lokasi',
                subtitle: 'Tentukan lokasi kejadian melalui peta atau GPS.',
              ),
              const SizedBox(height: 14),

              _locationMap(),

              const SizedBox(height: 24),
              _sectionTitle(
                'Kronologi Kejadian',
                subtitle: 'Jelaskan bagaimana kejadian berlangsung.',
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: controller.kronologiController,
                minLines: 5,
                maxLines: 8,
                decoration: _decoration(
                  'Kronologi',
                  hint: 'Tuliskan kronologi kejadian secara lengkap...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Kronologi wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),

              Obx(
                () => SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Kirim Laporan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }
}
