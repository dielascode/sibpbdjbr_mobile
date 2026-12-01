import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  static const List<String> _days = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  String _formatToday() {
    final now = DateTime.now();
    final dayName = _days[now.weekday - 1];
    final monthName = _months[now.month - 1];
    return '$dayName, ${now.day} $monthName ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isSmallScreen = mediaQuery.size.width < 360;

    return Row(
      children: [
        Container(
          width: isSmallScreen ? 32 : 36,
          height: isSmallScreen ? 32 : 36,
          decoration: BoxDecoration(
            color: const Color(0xFF12385F),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'BPBD',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SI-BPBD Jember',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF26364E),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatToday(),
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8490A0),
                ),
              ),
            ],
          ),
        ),

        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/notifikasi');
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 24,
              color: Color(0xFF526278),
            ),
          ),
        ),
      ],
    );
  }
}
