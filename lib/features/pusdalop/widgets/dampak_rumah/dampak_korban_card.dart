import 'package:flutter/material.dart';
import '../../models/dampak_rumah/dampak_penduduk_model.dart';
import 'penduduk_metric_box.dart';

class DampakKorbanCard extends StatelessWidget {
  final DampakKorbanModel data;
  final VoidCallback onEditTap;
  final ValueChanged<int> onFieldTap;

  const DampakKorbanCard({
    super.key,
    required this.data,
    required this.onEditTap,
    required this.onFieldTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.description_outlined,
                size: 20,
                color: Color(0xFFF97316),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Dampak Korban',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: onEditTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Tambah/ubah data',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Row(
            children: [
              Expanded(
                child: PendudukMetricBox(
                  label: 'Rusak ringan',
                  value: data.rusakRingan,
                  onTap: () => onFieldTap(0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'Rusak sedang',
                  value: data.rusakSedang,
                  onTap: () => onFieldTap(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'Rusak berat',
                  value: data.rusakBerat,
                  onTap: () => onFieldTap(2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}