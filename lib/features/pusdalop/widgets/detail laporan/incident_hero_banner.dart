import 'package:flutter/material.dart';

class IncidentHeroBanner extends StatelessWidget {
  final String statusLabel;
  final String reportedTime;
  final String disasterType;
  final String locationText;

  const IncidentHeroBanner({
    super.key,
    required this.statusLabel,
    required this.reportedTime,
    required this.disasterType,
    required this.locationText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0E2A47),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB45309),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Text(
                reportedTime,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFCBD5E1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            disasterType,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            locationText,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFFCBD5E1),
            ),
          ),
        ],
      ),
    );
  }
}