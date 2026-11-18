import 'package:flutter/material.dart';

class DataLaporanHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onSearchIconTap;

  const DataLaporanHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onSearchIconTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        InkWell(
          onTap: onSearchIconTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}