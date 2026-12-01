import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/public_controller.dart';

class RecentDisasterCard extends StatelessWidget {
  const RecentDisasterCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PublicController>()
        ? Get.find<PublicController>()
        : null;

    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      final incident = controller.homeData.value?.latestIncident;

      if (incident == null) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFC8E6C9)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF2E7D32),
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'KONDUSIF',
                      style: TextStyle(
                        color: Color(0xFF2E7D32),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Tidak ada laporan bencana terbaru yang perlu ditangani saat ini.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF33691E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      final title = [
        incident.incidentType ?? incident.event ?? 'Kejadian',
        if (incident.subdistrict != null && incident.subdistrict!.isNotEmpty)
          'Kec. ${incident.subdistrict}'
        else if (incident.village != null && incident.village!.isNotEmpty)
          'Desa ${incident.village}',
      ].join(' • ');

      final locationInfo = [
        if (incident.village != null && incident.village!.isNotEmpty)
          'Desa ${incident.village}',
        if (incident.subdistrict != null && incident.subdistrict!.isNotEmpty)
          'Kec. ${incident.subdistrict}',
      ].join(', ');

      final desc = incident.description?.trim().isNotEmpty == true
          ? incident.description!
          : (locationInfo.isNotEmpty
              ? 'Terjadi di $locationInfo. Tim gabungan dan relawan telah berada di lokasi.'
              : 'Laporan bencana sedang dalam pemantauan tim BPBD.');

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E7),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'DALAM PENANGANAN',
                  style: TextStyle(
                    color: Color(0xFFFF7800),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  incident.dateLabel ?? incident.date ?? 'Terbaru',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF25344B),
              ),
            ),

            const SizedBox(height: 5),

            Text(
              desc,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      );
    });
  }
}
