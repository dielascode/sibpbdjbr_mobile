import 'package:flutter/material.dart';
import 'dampak_dial_stepper_box.dart';

class DampakInputSectionCard extends StatelessWidget {
  final String title;
  final VoidCallback onSaveChangesTap;
  final String? jenisInfrastruktur;
  final List<String>? jenisOptions;
  final ValueChanged<String>? onJenisChanged;
  final int rusakRingan;
  final int rusakSedang;
  final int rusakBerat;
  final int? jumlah;
  final int? luasM2;
  final ValueChanged<int> onOpenDialForField;
  final TextEditingController keteranganController;

  const DampakInputSectionCard({
    super.key,
    required this.title,
    required this.onSaveChangesTap,
    this.jenisInfrastruktur,
    this.jenisOptions,
    this.onJenisChanged,
    required this.rusakRingan,
    required this.rusakSedang,
    required this.rusakBerat,
    this.jumlah,
    this.luasM2,
    required this.onOpenDialForField,
    required this.keteranganController,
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
              ElevatedButton(
                onPressed: onSaveChangesTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0E2A47),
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
                  'Simpan Perubahan',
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
          if (jenisInfrastruktur != null && jenisOptions != null) ...[
            const Text(
              'Jenis Infrastruktur',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: jenisInfrastruktur,
                  isExpanded: true,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                  items: jenisOptions!
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null && onJenisChanged != null) {
                      onJenisChanged!(val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              Expanded(
                child: DampakDialStepperBox(
                  label: 'Rusak ringan',
                  value: rusakRingan,
                  onOpenDial: () => onOpenDialForField(0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DampakDialStepperBox(
                  label: 'Rusak sedang',
                  value: rusakSedang,
                  onOpenDial: () => onOpenDialForField(1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DampakDialStepperBox(
                  label: 'Rusak berat',
                  value: rusakBerat,
                  onOpenDial: () => onOpenDialForField(2),
                ),
              ),
            ],
          ),
          if (jumlah != null && luasM2 != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DampakDialStepperBox(
                    label: 'Jumlah',
                    value: jumlah!,
                    onOpenDial: () => onOpenDialForField(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DampakDialStepperBox(
                    label: 'Luas (M2)',
                    value: luasM2!,
                    onOpenDial: () => onOpenDialForField(4),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Keterangan',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: keteranganController,
            maxLines: 4,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF1E293B),
              height: 1.5,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}