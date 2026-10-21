import 'package:flutter/material.dart';

class RecentDisasterCard extends StatelessWidget {
  const RecentDisasterCard({super.key});

  @override
  Widget build(BuildContext context) {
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
                '08:35 WIB',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Banjir • Kec. Sumberbaru',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF25344B),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Ketinggian 40–70 cm di 3 desa. '
                'Tim gabungan telah berada di lokasi.',
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}