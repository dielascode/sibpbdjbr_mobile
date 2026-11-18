import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/detail_dampak/detail_dampak_model.dart';

class TactileTallyDialSheet extends StatefulWidget {
  final String sectionTitle;
  final List<DampakFieldItem> fields;
  final int initialFieldIndex;
  final ValueChanged<Map<String, int>> onSave;

  const TactileTallyDialSheet({
    super.key,
    required this.sectionTitle,
    required this.fields,
    this.initialFieldIndex = 0,
    required this.onSave,
  }) : assert(fields.length > 0);

  @override
  State<TactileTallyDialSheet> createState() => _TactileTallyDialSheetState();
}

class _TactileTallyDialSheetState extends State<TactileTallyDialSheet> {
  late int _activeIndex;
  bool _replaceOnNextDigit = true;

  DampakFieldItem get _currentField => widget.fields[_activeIndex];

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.initialFieldIndex
        .clamp(0, widget.fields.length - 1)
        .toInt();
  }

  void _selectField(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _activeIndex = index;
      _replaceOnNextDigit = true;
    });
  }

  void _onDigitPress(int digit) {
    HapticFeedback.lightImpact();
    setState(() {
      final nextValue = _replaceOnNextDigit || _currentField.value == 0
          ? '$digit'
          : '${_currentField.value}$digit';
      final parsedValue = int.tryParse(nextValue);
      if (parsedValue != null) {
        _currentField.value = parsedValue;
        _replaceOnNextDigit = false;
      }
    });
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    setState(() {
      _currentField.value = _currentField.value ~/ 10;
      _replaceOnNextDigit = _currentField.value == 0;
    });
  }

  void _resetValue() {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentField.value = 0;
      _replaceOnNextDigit = true;
    });
  }

  void _save() {
    HapticFeedback.mediumImpact();
    widget.onSave({for (final field in widget.fields) field.key: field.value});
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            18 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Input ${widget.sectionTitle}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Kolom ${_activeIndex + 1} dari ${widget.fields.length}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 22),
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.fields.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final field = widget.fields[index];
                    final isSelected = index == _activeIndex;
                    return Semantics(
                      button: true,
                      selected: isSelected,
                      child: GestureDetector(
                        onTap: () => _selectField(index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF0E2A47)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF0E2A47)
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                          child: Text(
                            '${field.label}: ${field.value}${field.unitSuffix}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Column(
                  children: [
                    Text(
                      _currentField.label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF9A3412),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        '${_currentField.value}${_currentField.unitSuffix}',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildKeypadRow([1, 2, 3]),
              const SizedBox(height: 8),
              _buildKeypadRow([4, 5, 6]),
              const SizedBox(height: 8),
              _buildKeypadRow([7, 8, 9]),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _KeyButton(
                      label: 'Reset 0',
                      backgroundColor: const Color(0xFFFEF2F2),
                      borderColor: const Color(0xFFFECACA),
                      textColor: const Color(0xFFDC2626),
                      fontSize: 12.5,
                      onTap: _resetValue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KeyButton(
                      label: '0',
                      backgroundColor: const Color(0xFFF8FAFC),
                      borderColor: const Color(0xFFE2E8F0),
                      textColor: const Color(0xFF0F172A),
                      onTap: () => _onDigitPress(0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KeyButton(
                      icon: Icons.backspace_outlined,
                      backgroundColor: const Color(0xFFF1F5F9),
                      borderColor: const Color(0xFFCBD5E1),
                      textColor: const Color(0xFF334155),
                      onTap: _onBackspace,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (_activeIndex > 0) ...[
                    _NavigationButton(
                      icon: Icons.arrow_back_rounded,
                      label: 'Sebelumnya',
                      onTap: () => _selectField(_activeIndex - 1),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (_activeIndex < widget.fields.length - 1) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectField(_activeIndex + 1),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          foregroundColor: const Color(0xFF0E2A47),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text(
                          'Lanjut',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: const Color(0xFFF97316),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 20,
                      ),
                      label: const Text(
                        'Simpan Data',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<int> digits) {
    return Row(
      children: [
        for (var index = 0; index < digits.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _KeyButton(
              label: '${digits[index]}',
              backgroundColor: const Color(0xFFF8FAFC),
              borderColor: const Color(0xFFE2E8F0),
              textColor: const Color(0xFF0F172A),
              onTap: () => _onDigitPress(digits[index]),
            ),
          ),
        ],
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final double fontSize;
  final VoidCallback onTap;

  const _KeyButton({
    this.label,
    this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    this.fontSize = 22,
    required this.onTap,
  }) : assert(label != null || icon != null);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: icon == null
              ? Text(
                  label!,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                )
              : Icon(icon, size: 22, color: textColor),
        ),
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavigationButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF0E2A47),
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
