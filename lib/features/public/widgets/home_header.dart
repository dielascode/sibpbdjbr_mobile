import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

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

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SI-BPBD Jember',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF26364E),
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Rabu, 30 September 2026',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8490A0),
                ),
              ),
            ],
          ),
        ),

        Container(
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
            size: 30,
            color: Color(0xFF526278),
          ),
        ),
      ],
    );
  }
}