import 'package:flutter/material.dart';

class LaporanStatusFilterBar extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onSelected;

  const LaporanStatusFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _FilterChipMeta(
        keyName: 'Semua',
        label: 'Semua 40',
        bgColor: const Color(0xFFE2E8F0),
        textColor: const Color(0xFF1E293B),
      ),
      _FilterChipMeta(
        keyName: 'Baru',
        label: 'Baru 8',
        bgColor: const Color(0xFFFFEDD5),
        textColor: const Color(0xFFEA580C),
      ),
      _FilterChipMeta(
        keyName: 'Berlangsung',
        label: 'Berlangsung 5',
        bgColor: const Color(0xFFFEF3C7),
        textColor: const Color(0xFFD97706),
      ),
      _FilterChipMeta(
        keyName: 'Selesai',
        label: 'Selesai 27',
        bgColor: const Color(0xFFDCFCE7),
        textColor: const Color(0xFF16A34A),
      ),
      _FilterChipMeta(
        keyName: 'Tervalidasi',
        label: 'Tervalidasi',
        bgColor: const Color(0xFFDCFCE7),
        textColor: const Color(0xFF16A34A),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final isSelected = selectedFilter == item.keyName;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(item.keyName),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0E2A47) : item.bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : item.textColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FilterChipMeta {
  final String keyName;
  final String label;
  final Color bgColor;
  final Color textColor;

  _FilterChipMeta({
    required this.keyName,
    required this.label,
    required this.bgColor,
    required this.textColor,
  });
}
