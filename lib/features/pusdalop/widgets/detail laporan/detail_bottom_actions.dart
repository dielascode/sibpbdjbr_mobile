import 'package:flutter/material.dart';

class DetailBottomActions extends StatelessWidget {
  final VoidCallback onHistoryTap;
  final VoidCallback onMapTap;

  const DetailBottomActions({
    super.key,
    required this.onHistoryTap,
    required this.onMapTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onHistoryTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.sync_rounded, size: 20),
              label: const Text(
                'Riwayat Penanganan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: onMapTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDBEAFE)),
            ),
            child: const Icon(
              Icons.map_outlined,
              size: 22,
              color: Color(0xFF1E3A8A),
            ),
          ),
        ),
      ],
    );
  }
}