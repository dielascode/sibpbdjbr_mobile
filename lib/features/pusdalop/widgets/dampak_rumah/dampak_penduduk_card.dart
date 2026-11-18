import 'package:flutter/material.dart';
import '../../models/dampak_rumah/dampak_penduduk_model.dart';
import 'penduduk_metric_box.dart';

class DampakPendudukCard extends StatelessWidget {
  final DampakPendudukModel data;
  final VoidCallback onEditTap;
  final ValueChanged<int> onFieldTap;

  const DampakPendudukCard({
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
                  'Dampak Penduduk',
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
          // Baris 1: KK Terdampak, KK Beresiko, KK Mengungsi
          Row(
            children: [
              Expanded(
                child: PendudukMetricBox(
                  label: 'KK Terdampak',
                  value: data.kkTerdampak,
                  onTap: () => onFieldTap(0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'KK Beresiko',
                  value: data.kkBeresiko,
                  onTap: () => onFieldTap(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'KK Mengungsi',
                  value: data.kkMengungsi,
                  onTap: () => onFieldTap(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Baris 2: KK Tertangani, Jiwa Terdampak, Jiwa Mengungsi
          Row(
            children: [
              Expanded(
                child: PendudukMetricBox(
                  label: 'KK Tertangani',
                  value: data.kkTertangani,
                  onTap: () => onFieldTap(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'Jiwa Terdampak',
                  value: data.jiwaTerdampak,
                  onTap: () => onFieldTap(4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'Jiwa Mengungsi',
                  value: data.jiwaMengungsi,
                  onTap: () => onFieldTap(5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Baris 3: Jiwa Tertangani, Lansia, Balita
          Row(
            children: [
              Expanded(
                child: PendudukMetricBox(
                  label: 'Jiwa Tertangani',
                  value: data.jiwaTertangani,
                  onTap: () => onFieldTap(6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'Lansia',
                  value: data.lansia,
                  onTap: () => onFieldTap(7),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PendudukMetricBox(
                  label: 'Balita',
                  value: data.balita,
                  onTap: () => onFieldTap(8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Baris 4: Ibu hamil (Lebar penuh)
          PendudukMetricBox(
            label: 'Ibu hamil',
            value: data.ibuHamil,
            onTap: () => onFieldTap(9),
          ),
        ],
      ),
    );
  }
}