import 'package:flutter/material.dart';
import '../../models/data_laporan/laporan_item_model.dart';

class LaporanItemTile extends StatelessWidget {
  final LaporanItemModel item;
  final VoidCallback onTap;

  const LaporanItemTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  Color get _badgeBackground {
    switch (item.statusType) {
      case LaporanStatusType.baru:
        return const Color(0xFFFFEDD5);
      case LaporanStatusType.menuju:
        return const Color(0xFFFEF3C7);
      case LaporanStatusType.ditangani:
        return const Color(0xFFDBEAFE);
      case LaporanStatusType.selesai:
        return const Color(0xFFDCFCE7);
    }
  }

  Color get _badgeText {
    switch (item.statusType) {
      case LaporanStatusType.baru:
        return const Color(0xFFEA580C);
      case LaporanStatusType.menuju:
        return const Color(0xFFD97706);
      case LaporanStatusType.ditangani:
        return const Color(0xFF1D4ED8);
      case LaporanStatusType.selesai:
        return const Color(0xFF16A34A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                item.icon,
                size: 20,
                color: const Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.disasterType} • ${item.subdistrict}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.reportCode} • ${item.reportedTime}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (item.validationStatusLabel.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.validationStatusLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: item.validationStatus == 'approved'
                            ? const Color(0xFF16A34A)
                            : item.validationStatus == 'rejected'
                            ? const Color(0xFFDC2626)
                            : const Color(0xFFD97706),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _badgeBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.statusBadgeText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: _badgeText,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
