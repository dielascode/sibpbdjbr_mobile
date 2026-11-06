import 'package:flutter/material.dart';

import '../models/disaster_report_model.dart';

const Color pusdalopsNavy = Color(0xFF12385F);
const Color pusdalopsOrange = Color(0xFFFF6B00);
const Color pusdalopsBackground = Color(0xFFF4F7FB);
const Color pusdalopsMuted = Color(0xFF718096);
const Color pusdalopsBorder = Color(0xFFE5ECF3);

class PusdalopsHeader extends StatelessWidget {
  final VoidCallback onNotificationTap;

  const PusdalopsHeader({
    super.key,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.cell_tower_rounded,
              color: pusdalopsNavy,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PUSDALOPS',
                  style: TextStyle(
                    color: pusdalopsNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .4,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Operator • Dinda Maharani',
                  style: TextStyle(
                    color: pusdalopsMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onNotificationTap,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: pusdalopsNavy,
              side: const BorderSide(color: pusdalopsBorder),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
    );
  }
}

class PusdalopsHeroCard extends StatelessWidget {
  const PusdalopsHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pusdalopsNavy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -30,
            child: Icon(
              Icons.cell_tower_rounded,
              size: 125,
              color: Colors.white.withOpacity(.06),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B536C),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Color(0xFF55D6A2), size: 7),
                    SizedBox(width: 5),
                    Text(
                      'AKTIF 24 JAM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Pusdalop PB Jember',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Pusat komando komunikasi, pemantauan wilayah tanggap darurat bencana 24/7 di Kabupaten Jember.',
                style: TextStyle(
                  color: Color(0xFFCBD8E6),
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DashboardSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const DashboardSearchField({
    super.key,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari program, modul, atau nama desa...',
        hintStyle: const TextStyle(fontSize: 11, color: pusdalopsMuted),
        prefixIcon: const Icon(Icons.search, size: 19),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: pusdalopsBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: pusdalopsBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: pusdalopsNavy, width: 1.3),
        ),
      ),
    );
  }
}

class DashboardStatisticRow extends StatelessWidget {
  final int activeReports;

  const DashboardStatisticRow({
    super.key,
    required this.activeReports,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatisticCard(
            title: 'Laporan Aktif',
            value: '$activeReports Kasus',
            icon: Icons.assignment_outlined,
            valueColor: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: _StatisticCard(
            title: 'Tim Reaksi',
            value: '4 Armada',
            icon: Icons.groups_2_outlined,
            valueColor: Color(0xFFFFC2A0),
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: _StatisticCard(
            title: 'VHF Repeater',
            value: '149.00 MHz',
            icon: Icons.sensors_outlined,
            valueColor: Color(0xFF69E0B5),
          ),
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color valueColor;

  const _StatisticCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF23496E),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFB9C8D9), size: 16),
          const SizedBox(height: 7),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFB9C8D9),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InformationCard extends StatelessWidget {
  const InformationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F2FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFF1681C4), size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi',
                  style: TextStyle(
                    color: Color(0xFF176B9E),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Data master jenis bencana, wilayah, dan petugas tetap dikelola melalui website.',
                  style: TextStyle(
                    color: Color(0xFF59748B),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmergencyReportCard extends StatelessWidget {
  final VoidCallback onTap;

  const EmergencyReportCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: pusdalopsOrange,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: pusdalopsOrange.withOpacity(.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kejadian Mendesak?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Kirim koordinat dan visual instan ke TRC.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: pusdalopsOrange,
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 9,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Isi Cepat',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF26364A),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: pusdalopsOrange,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}

class IncidentListItem extends StatelessWidget {
  final DisasterReportModel report;
  final VoidCallback? onTap;

  const IncidentListItem({
    super.key,
    required this.report,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNew = report.status == 'Baru';
    final isOngoing = report.status == 'Berlangsung';

    final Color statusColor = isNew
        ? const Color(0xFFD94C4C)
        : isOngoing
            ? const Color(0xFFD88922)
            : const Color(0xFF2685C7);

    final Color statusBackground = isNew
        ? const Color(0xFFFFEEEE)
        : isOngoing
            ? const Color(0xFFFFF3DF)
            : const Color(0xFFEAF4FC);

    IconData incidentIcon;
    switch (report.title.toLowerCase()) {
      case 'banjir':
        incidentIcon = Icons.water_outlined;
        break;
      case 'longsor':
        incidentIcon = Icons.landscape_outlined;
        break;
      case 'angin kencang':
        incidentIcon = Icons.air;
        break;
      default:
        incidentIcon = Icons.local_fire_department_outlined;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: pusdalopsBorder),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1F8),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                incidentIcon,
                color: pusdalopsNavy,
                size: 19,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${report.title} • ${report.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF29384B),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${report.id} • ${report.time}',
                    style: const TextStyle(
                      color: pusdalopsMuted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: statusBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                report.status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeeklySummaryCard extends StatelessWidget {
  final int totalReports;

  const WeeklySummaryCard({
    super.key,
    required this.totalReports,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pusdalopsBorder),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Total kejadian',
              style: TextStyle(
                color: pusdalopsMuted,
                fontSize: 11,
              ),
            ),
          ),
          Text(
            '$totalReports laporan',
            style: const TextStyle(
              color: pusdalopsNavy,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '+12%',
              style: TextStyle(
                color: pusdalopsOrange,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PusdalopsBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const PusdalopsBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.grid_view_rounded,
      Icons.format_list_bulleted_rounded,
      Icons.person_outline_rounded,
    ];
    const labels = ['Dashboard', 'Data', 'Akun'];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: pusdalopsBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: List.generate(icons.length, (index) {
              final selected = currentIndex == index;
              

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icons[index],
                        size: 19,
                        color: selected
                            ? pusdalopsNavy
                            : const Color(0xFF91A0B2),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: selected
                              ? pusdalopsNavy
                              : const Color(0xFF91A0B2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
