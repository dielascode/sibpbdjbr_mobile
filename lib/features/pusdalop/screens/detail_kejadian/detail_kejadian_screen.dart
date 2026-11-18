import 'package:flutter/material.dart';
import '../../controllers/detail_kejadian/detail_kejadian_controller.dart';
import '../../widgets/detail_kejadian/detail_kejadian_app_bar.dart';
import '../../widgets/detail_kejadian/kejadian_gps_map_section.dart';
import '../../widgets/detail_kejadian/kejadian_kronologi_box.dart';
import '../../widgets/detail_kejadian/kejadian_lokasi_box.dart';
import '../../widgets/detail_kejadian/kejadian_readonly_field.dart';
import '../../screens/detail_kejadian/detail_kejadian_screen.dart';


class DetailKejadianScreen extends StatefulWidget {
  const DetailKejadianScreen({super.key});

  @override
  State<DetailKejadianScreen> createState() => _DetailKejadianScreenState();
}

class _DetailKejadianScreenState extends State<DetailKejadianScreen> {
  final DetailKejadianController _controller = DetailKejadianController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final item = _controller.data;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: DetailKejadianAppBar(
            title: 'Proses & Detail Laporan',
            reportId: item.reportId,
            urgencyLabel: item.urgencyLabel,
            responseStatus: item.responseStatus,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 20,
                        color: Color(0xFFF97316),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Informasi Kejadian Pelapor',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ),
                  KejadianReadonlyField(
                    label: 'Tanggal & waktu kejadian',
                    value: item.incidentDateTime,
                    icon: Icons.calendar_today_outlined,
                    iconColor: const Color(0xFF64748B),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: KejadianReadonlyField(
                          label: 'Jenis Kejadian',
                          value: item.incidentCategory,
                          icon: Icons.error_outline_rounded,
                          iconColor: const Color(0xFFF97316),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: KejadianReadonlyField(
                          label: 'Jenis Bencana',
                          value: item.disasterType,
                          icon: Icons.water_damage_outlined,
                          iconColor: const Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  KejadianLokasiBox(
                    subdistrict: item.subdistrict,
                    addressDetail: item.addressDetail,
                  ),
                  const SizedBox(height: 14),
                  KejadianKronologiBox(chronology: item.chronology),
                  const SizedBox(height: 14),
                  KejadianGpsMapSection(
                    gpsLocationLabel: item.gpsLocationLabel,
                    gpsAccuracyText: item.gpsAccuracyText,
                    isRefreshing: _controller.isRefreshingGps,
                    onRefreshTap: _controller.onRefreshGpsTap,
                    onExpandMapTap: () => _controller.onExpandMapTap(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
