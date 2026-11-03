import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../controllers/buat_laporan_controller.dart';

class BuatLaporanScreen extends StatefulWidget {
  const BuatLaporanScreen({super.key});

  @override
  State<BuatLaporanScreen> createState() => _BuatLaporanScreenState();
}

class _BuatLaporanScreenState extends State<BuatLaporanScreen> {
  final controller = Get.put(BuatLaporanController());
  final formKey = GlobalKey<FormState>();

  static const Color navy = Color(0xFF12385F);
  static const Color orange = Color(0xFFFF6B00);
  static const Color background = Color(0xFFF4F7FB);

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

  Widget _dropdownField({
    required String hint,
    required List<String> items,
    required RxnString selectedValue,
    IconData? icon,
  }) {
    return Obx(
      () => DropdownButtonFormField<String>(
        value: selectedValue.value,
        isExpanded: true,
        decoration: _inputDecoration(hint, icon: icon),
        hint: Text(
          hint,
          style: const TextStyle(fontSize: 12, color: Color(0xFF98A2B3)),
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item, style: const TextStyle(fontSize: 12)),
          );
        }).toList(),
        onChanged: (value) {
          selectedValue.value = value;
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Bagian ini wajib dipilih';
          }
          return null;
        },
      ),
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
            TextButton.icon(
              onPressed: controller.getCurrentLocation,
              icon: const Icon(Icons.my_location, size: 15, color: orange),
              label: const Text(
                'Perbarui',
                style: TextStyle(
                  fontSize: 11,
                  color: orange,
                  fontWeight: FontWeight.w700,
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
              SizedBox(
                height: 280,
                child: FlutterMap(
                  mapController: controller.mapController,
                  options: MapOptions(
                    initialCenter: LatLng(-8.1724, 113.7000),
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

              const SizedBox(height: 12),

              Text('Latitude: ${location.latitude.toStringAsFixed(6)}'),

              Text('Longitude: ${location.longitude.toStringAsFixed(6)}'),
            ],
          );
        }),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 220,
            child: Obx(
              () => FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(-8.1724, 113.7000),
                  initialZoom: 15,
                  onTap: (tapPosition, point) {
                    // Simpan koordinat titik yang dipilih
                    controller.updateLocation(point);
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
                        point: LatLng(-8.1724, 113.7000),
                        width: 45,
                        height: 45,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 40,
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
        ),
        const SizedBox(height: 5),
        const Text(
          'Ketuk peta untuk menentukan titik lokasi kejadian.',
          style: TextStyle(fontSize: 10, color: Color(0xFF718096)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<BuatLaporanController>()) {
      Get.delete<BuatLaporanController>();
    }
    super.dispose();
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
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('Tanggal & waktu kejadian'),
                    _dateTimeField(),

                    _sectionLabel('Jenis Kejadian'),
                    _dropdownField(
                      hint: 'Pilih jenis kejadian',
                      items: controller.jenisKejadianList,
                      selectedValue: controller.jenisKejadian,
                      icon: Icons.warning_amber_rounded,
                    ),

                    _sectionLabel('Jenis bencana'),
                    _dropdownField(
                      hint: 'Pilih jenis bencana',
                      items: controller.jenisBencanaList,
                      selectedValue: controller.jenisBencana,
                      icon: Icons.landscape_outlined,
                    ),

                    _sectionLabel('Jenis bencana per titik'),
                    _dropdownField(
                      hint: 'Pilih bencana per titik',
                      items: controller.bencanaTitikList,
                      selectedValue: controller.bencanaPerTitik,
                      icon: Icons.place_outlined,
                    ),

                    _sectionLabel('Lokasi / Kecamatan'),
                    TextFormField(
                      controller: controller.kecamatanController,
                      decoration: _inputDecoration(
                        'Masukkan kecamatan',
                        icon: Icons.location_on_outlined,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Kecamatan wajib diisi'
                          : null,
                    ),

                    _sectionLabel('Desa / Kelurahan'),
                    TextFormField(
                      controller: controller.desaController,
                      decoration: _inputDecoration(
                        'Masukkan desa / kelurahan',
                        icon: Icons.map_outlined,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Desa wajib diisi'
                          : null,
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
                      decoration: _inputDecoration(
                        'Tuliskan kronologi kejadian...',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Kronologi wajib diisi'
                          : null,
                    ),

                    const SizedBox(height: 16),
                    _locationMap(),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            controller.submitReport();
                          }
                        },
                        icon: const Icon(Icons.send_outlined, size: 17),
                        label: const Text(
                          'Kirim Laporan Kejadian',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
