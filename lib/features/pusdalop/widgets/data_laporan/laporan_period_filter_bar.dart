import 'package:flutter/material.dart';

class LaporanPeriodFilterBar extends StatelessWidget {
  final String periodText;
  final String selectedSubdistrict;
  final List<String> subdistricts;
  final ValueChanged<String> onSubdistrictChanged;

  const LaporanPeriodFilterBar({
    super.key,
    required this.periodText,
    required this.selectedSubdistrict,
    required this.subdistricts,
    required this.onSubdistrictChanged,
  });

  void _showSubdistrictPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Pilih Wilayah Kecamatan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              ...subdistricts.map(
                (kec) => ListTile(
                  title: Text(kec),
                  trailing: kec == selectedSubdistrict
                      ? const Icon(Icons.check_rounded, color: Color(0xFFF97316))
                      : null,
                  onTap: () {
                    onSubdistrictChanged(kec);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showSubdistrictPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF97316),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$periodText • $selectedSubdistrict',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}