import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/dampak_rumah/dampak_penduduk_model.dart';

class PendudukTallyDialSheet extends StatefulWidget {
  final String sectionTitle;
  final List<PendudukDialField> fields;
  final int initialFieldIndex;
  final ValueChanged<Map<String, int>> onSave;

  const PendudukTallyDialSheet({
    super.key,
    required this.sectionTitle,
    required this.fields,
    this.initialFieldIndex = 0,
    required this.onSave,
  });

  @override
  State<PendudukTallyDialSheet> createState() => _PendudukTallyDialSheetState();
}

class _PendudukTallyDialSheetState extends State<PendudukTallyDialSheet> {
  late int _activeIndex;
  late bool _replaceOnNextDigit;
  final ScrollController _pillScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.initialFieldIndex;
    _replaceOnNextDigit = true;
  }

  @override
  void dispose() {
    _pillScrollController.dispose();
    super.dispose();
  }

  PendudukDialField get _currentField => widget.fields[_activeIndex];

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
      if (_replaceOnNextDigit || _currentField.value == 0) {
        _currentField.value = digit;
        _replaceOnNextDigit = false;
      } else {
        final next = (_currentField.value * 10) + digit;
        if (next <= 99999) {
          _currentField.value = next;
        }
      }
    });
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    setState(() {
      _currentField.value = _currentField.value ~/ 10;
      if (_currentField.value == 0) {
        _replaceOnNextDigit = true;
      }
    });
  }

  void _onAdjustDelta(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      final updated = _currentField.value + delta;
      _currentField.value = updated < 0 ? 0 : (updated > 99999 ? 99999 : updated);
      _replaceOnNextDigit = true;
    });
  }

  void _onResetZero() {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentField.value = 0;
      _replaceOnNextDigit = true;
    });
  }

  void _handleSave() {
    HapticFeedback.mediumImpact();
    final resultMap = <String, int>{
      for (final f in widget.fields) f.key: f.value,
    };
    widget.onSave(resultMap);
    Navigator.pop(context);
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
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
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 22),
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Daftar Pill Semua Kolom
              SizedBox(
                height: 40,
                child: ListView.separated(
                  controller: _pillScrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.fields.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final field = widget.fields[index];
                    final isSelected = index == _activeIndex;
                    return GestureDetector(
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
                          '${field.label}: ${field.value}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF334155),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              // Layar Angka Aktif + Stepper Cepat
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _CircleStepButton(
                          icon: Icons.remove_rounded,
                          onTap: () => _onAdjustDelta(-1),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              '${_currentField.value}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ),
                        _CircleStepButton(
                          icon: Icons.add_rounded,
                          onTap: () => _onAdjustDelta(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _QuickChip(label: '+5', onTap: () => _onAdjustDelta(5)),
                        const SizedBox(width: 8),
                        _QuickChip(label: '+10', onTap: () => _onAdjustDelta(10)),
                        const SizedBox(width: 8),
                        _QuickChip(
                          label: 'Reset 0',
                          isDanger: true,
                          onTap: _onResetZero,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Dial Keypad (0-9)
              _buildKeypadRow([1, 2, 3]),
              const SizedBox(height: 8),
              _buildKeypadRow([4, 5, 6]),
              const SizedBox(height: 8),
              _buildKeypadRow([7, 8, 9]),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DialResetKey(
                      label: 'C',
                      onTap: _onResetZero,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialDigitKey(
                      digit: 0,
                      onTap: () => _onDigitPress(0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialBackspaceKey(
                      onTap: _onBackspace,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Tombol Navigasi Antar Kolom & Simpan
              Row(
                children: [
                  if (_activeIndex > 0) ...[
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => _selectField(_activeIndex - 1),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0E2A47),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Icon(Icons.arrow_back_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (_activeIndex < widget.fields.length - 1) ...[
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () => _selectField(_activeIndex + 1),
                          style: OutlinedButton.styleFrom(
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
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _handleSave,
                        style: ElevatedButton.styleFrom(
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
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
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
        for (int i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _DialDigitKey(
              digit: digits[i],
              onTap: () => _onDigitPress(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _CircleStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleStepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFDBA74)),
        ),
        child: Icon(icon, size: 24, color: const Color(0xFFEA580C)),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final bool isDanger;
  final VoidCallback onTap;

  const _QuickChip({
    required this.label,
    this.isDanger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isDanger ? const Color(0xFFFEE2E2) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDanger
                ? const Color(0xFFFCA5A5)
                : const Color(0xFFFDBA74),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDanger
                ? const Color(0xFFDC2626)
                : const Color(0xFFEA580C),
          ),
        ),
      ),
    );
  }
}

class _DialDigitKey extends StatelessWidget {
  final int digit;
  final VoidCallback onTap;

  const _DialDigitKey({required this.digit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Text(
            '$digit',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialResetKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DialResetKey({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFEF2F2),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFFDC2626),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialBackspaceKey extends StatelessWidget {
  final VoidCallback onTap;

  const _DialBackspaceKey({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: const Icon(
            Icons.backspace_outlined,
            size: 22,
            color: Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}