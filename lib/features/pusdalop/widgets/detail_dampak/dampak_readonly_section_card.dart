import 'package:flutter/material.dart';

import 'dampak_readonly_box.dart';

class DampakReadonlySectionCard extends StatelessWidget {
  final String title;
  final VoidCallback onEditTap;
  final String? jenisInfrastruktur;
  final int rusakRingan;
  final int rusakSedang;
  final int rusakBerat;
  final int? jumlah;
  final int? luasM2;
  final String keterangan;

  const DampakReadonlySectionCard({
    super.key,
    required this.title,
    required this.onEditTap,
    this.jenisInfrastruktur,
    required this.rusakRingan,
    required this.rusakSedang,
    required this.rusakBerat,
    this.jumlah,
    this.luasM2,
    required this.keterangan,
  }) : assert((jumlah == null) == (luasM2 == null));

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
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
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
          if (jenisInfrastruktur != null) ...[
            DampakReadonlyBox(
              label: 'Jenis Infrastruktur',
              valueText: jenisInfrastruktur!,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: DampakReadonlyBox(
                  label: 'Rusak ringan',
                  valueText: '$rusakRingan',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DampakReadonlyBox(
                  label: 'Rusak sedang',
                  valueText: '$rusakSedang',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DampakReadonlyBox(
                  label: 'Rusak berat',
                  valueText: '$rusakBerat',
                ),
              ),
            ],
          ),
          if (jumlah != null && luasM2 != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DampakReadonlyBox(
                    label: 'Jumlah',
                    valueText: '$jumlah',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DampakReadonlyBox(
                    label: 'Luas (M2)',
                    valueText: '$luasM2 m²',
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Keterangan',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              keterangan.isEmpty ? '-' : keterangan,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
