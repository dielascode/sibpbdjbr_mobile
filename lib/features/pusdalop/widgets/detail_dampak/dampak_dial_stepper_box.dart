import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DampakDialStepperBox extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback onOpenDial;

  const DampakDialStepperBox({
    super.key,
    required this.label,
    required this.value,
    required this.onOpenDial,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: '$label: $value. Ketuk untuk memasukkan angka',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                onOpenDial();
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 48,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.dialpad_rounded,
                      size: 20,
                      color: Color(0xFF0E2A47),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}