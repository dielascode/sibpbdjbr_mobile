import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaHistoryScreen extends StatefulWidget {
  const PrabencanaHistoryScreen({super.key});

  @override
  State<PrabencanaHistoryScreen> createState() =>
      _PrabencanaHistoryScreenState();
}

class _PrabencanaHistoryScreenState extends State<PrabencanaHistoryScreen> {
  final TextEditingController _query = TextEditingController();
  String _program = '';
  String _status = '';
  DateTime? _date;

  PrabencanaDataController get _dataController =>
      Get.find<PrabencanaDataController>();

  @override
  void initState() {
    super.initState();
    if (!_dataController.hasLoaded) {
      _dataController.loadAll();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = _dataController.activities.where((a) {
        final historyStatus =
            a.status == PrabencanaStatus.completed ||
            a.status == PrabencanaStatus.cancelled ||
            a.status == PrabencanaStatus.ongoing;
        return historyStatus &&
            a.name.toLowerCase().contains(_query.text.toLowerCase()) &&
            (_program.isEmpty || a.program == _program) &&
            (_status.isEmpty || a.status == _status) &&
            (_date == null || a.date == prabencanaDateIso(_date!));
      }).toList()..sort((a, b) => b.date.compareTo(a.date));

      return PrabencanaPage(
        children: <Widget>[
          const PrabencanaTopBar(
            title: 'Riwayat Kegiatan',
            subtitle: 'Catatan aktivitas operasional',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari nama kegiatan...',
                    hintStyle: const TextStyle(
                      color: Color(0xFFA0AEC0),
                      fontSize: 11,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: prabencanaMuted,
                      size: 19,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: prabencanaLine),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: prabencanaLine),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: prabencanaOrange),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                _filterLabel('Program'),
                _chipRow(
                  PrabencanaProgram.all,
                  _program,
                  (v) => setState(() => _program = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: PrabencanaSelect(
                        value: _status.isEmpty ? null : _status,
                        hint: 'Semua status',
                        options: const <String>[
                          PrabencanaStatus.ongoing,
                          PrabencanaStatus.completed,
                          PrabencanaStatus.cancelled,
                        ],
                        onChanged: (v) => setState(() => _status = v ?? ''),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: prabencanaLine),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.calendar_month_outlined,
                                size: 16,
                                color: prabencanaMuted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _date == null
                                      ? 'Semua tanggal'
                                      : PrabencanaStore.formatDate(
                                          prabencanaDateIso(_date!),
                                        ),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: prabencanaInk,
                                    fontSize: 9.5,
                                  ),
                                ),
                              ),
                              if (_date != null)
                                InkWell(
                                  onTap: () => setState(() => _date = null),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 14,
                                    color: prabencanaMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${list.length} aktivitas',
                  style: const TextStyle(
                    color: prabencanaMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (_dataController.isLoading.value && list.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: prabencanaOrange),
                    ),
                  )
                else if (list.isEmpty)
                  const PrabencanaEmpty(text: 'Belum ada aktivitas tercatat')
                else
                  ...list.map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PrabencanaActivityTile(activity: a),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _filterLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      label,
      style: const TextStyle(
        color: prabencanaInk,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _chipRow(
    List<String> values,
    String selected,
    ValueChanged<String> onChanged,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: <Widget>[
        _chip('Semua program', selected.isEmpty, () => onChanged('')),
        for (final value in values)
          _chip(value, selected == value, () => onChanged(value)),
      ],
    ),
  );

  Widget _chip(String label, bool active, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: ChoiceChip(
      selected: active,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: prabencanaNavy,
      backgroundColor: Colors.white,
      side: BorderSide(color: active ? prabencanaNavy : prabencanaLine),
      label: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : prabencanaMuted,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _date = picked);
  }
}
