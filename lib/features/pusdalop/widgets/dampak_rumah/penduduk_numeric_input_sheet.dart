import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/dampak_rumah/dampak_penduduk_model.dart';

class PendudukNumericInputSheet extends StatefulWidget {
  final String sectionTitle;
  final List<PendudukDialField> fields;
  final int initialFieldIndex;
  final ValueChanged<Map<String, int>> onSave;

  const PendudukNumericInputSheet({
    super.key,
    required this.sectionTitle,
    required this.fields,
    this.initialFieldIndex = 0,
    required this.onSave,
  });

  @override
  State<PendudukNumericInputSheet> createState() =>
      _PendudukNumericInputSheetState();
}

class _PendudukNumericInputSheetState extends State<PendudukNumericInputSheet> {
  late int _activeIndex;
  late final TextEditingController _valueController;
  late final FocusNode _valueFocusNode;
  final ScrollController _pillScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.initialFieldIndex
        .clamp(0, widget.fields.length - 1)
        .toInt();
    _valueController = TextEditingController(
      text: _currentField.value.toString(),
    );
    _valueFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _pillScrollController.dispose();
    _valueController.dispose();
    _valueFocusNode.dispose();
    super.dispose();
  }

  PendudukDialField get _currentField => widget.fields[_activeIndex];

  void _selectField(int index) {
    HapticFeedback.selectionClick();
    final text = widget.fields[index].value.toString();
    setState(() {
      _activeIndex = index;
      _setControllerText(text);
    });
    _valueFocusNode.requestFocus();
  }

  void _setControllerText(String text) {
    _valueController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onValueChanged(String value) {
    setState(() {
      _currentField.value = int.tryParse(value) ?? 0;
    });
  }

  void _onAdjustDelta(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      final updated = _currentField.value + delta;
      _currentField.value = updated.clamp(0, 99999).toInt();
      _setControllerText(_currentField.value.toString());
    });
  }

  void _onResetZero() {
    HapticFeedback.mediumImpact();
    setState(() {
      _currentField.value = 0;
      _setControllerText('0');
    });
    _valueFocusNode.requestFocus();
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
              // Input angka aktif dan kontrol perubahan cepat.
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
                          child: TextField(
                            controller: _valueController,
                            focusNode: _valueFocusNode,
                            autofocus: true,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: false,
                              signed: false,
                            ),
                            textInputAction:
                                _activeIndex < widget.fields.length - 1
                                ? TextInputAction.next
                                : TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              TextInputFormatter.withFunction((
                                oldValue,
                                newValue,
                              ) {
                                final value = int.tryParse(newValue.text);
                                return newValue.text.isEmpty ||
                                        (value != null && value <= 99999)
                                    ? newValue
                                    : oldValue;
                              }),
                            ],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '0',
                              isDense: true,
                            ),
                            onChanged: _onValueChanged,
                            onSubmitted: (_) {
                              if (_activeIndex < widget.fields.length - 1) {
                                _selectField(_activeIndex + 1);
                              } else {
                                _valueFocusNode.unfocus();
                              }
                            },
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
                        _QuickChip(
                          label: '+10',
                          onTap: () => _onAdjustDelta(10),
                        ),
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
              const SizedBox(height: 8),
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
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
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
            color: isDanger ? const Color(0xFFFCA5A5) : const Color(0xFFFDBA74),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDanger ? const Color(0xFFDC2626) : const Color(0xFFEA580C),
          ),
        ),
      ),
    );
  }
}
