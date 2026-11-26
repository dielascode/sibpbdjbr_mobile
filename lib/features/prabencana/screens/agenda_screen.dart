import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaAgendaScreen extends StatefulWidget {
  const PrabencanaAgendaScreen({super.key});

  @override
  State<PrabencanaAgendaScreen> createState() => _PrabencanaAgendaScreenState();
}

class _PrabencanaAgendaScreenState extends State<PrabencanaAgendaScreen> {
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
  Widget build(BuildContext context) {
    return Obx(() {
      final today = PrabencanaStore.dateKey(DateTime.now());
      final list = _dataController.activities.where((a) {
        final dateOk =
            _date == null || a.date == PrabencanaStore.dateKey(_date!);
        final programOk = _program.isEmpty || a.program == _program;
        final statusOk = _status.isEmpty || a.status == _status;
        final upcomingOrOngoing =
            a.date.compareTo(today) >= 0 &&
            (a.status == PrabencanaStatus.scheduled ||
                a.status == PrabencanaStatus.ongoing);
        final includeCompletedByFilter =
            _status == PrabencanaStatus.completed &&
            a.status == PrabencanaStatus.completed;
        return dateOk &&
            programOk &&
            statusOk &&
            (upcomingOrOngoing || includeCompletedByFilter);
      }).toList()..sort((a, b) => a.date.compareTo(b.date));

      return PrabencanaPage(
        children: <Widget>[
          const PrabencanaTopBar(
            title: 'Agenda Kegiatan',
            subtitle: 'Jadwal berdasarkan tanggal kegiatan',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                InkWell(
                  onTap: _pickDate,
                  child: Container(
                    height: 47,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: prabencanaLine),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: prabencanaOrange,
                          size: 19,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _date == null
                                ? 'Pilih tanggal kegiatan'
                                : PrabencanaStore.formatDate(
                                    prabencanaDateIso(_date!),
                                  ),
                            style: const TextStyle(
                              color: prabencanaInk,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (_date != null)
                          TextButton(
                            onPressed: () => setState(() => _date = null),
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                color: prabencanaOrange,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                _filterLabel('Program'),
                _chips(
                  PrabencanaProgram.all,
                  _program,
                  (value) => setState(() => _program = value),
                ),
                const SizedBox(height: 12),
                _filterLabel('Status kegiatan'),
                _chips(
                  PrabencanaStatus.all,
                  _status,
                  (value) => setState(() => _status = value),
                ),
                const SizedBox(height: 14),
                Text(
                  '${list.length} agenda',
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
                  const PrabencanaEmpty(
                    text: 'Belum ada jadwal kegiatan yang tersedia.',
                  )
                else
                  ...list.map(
                    (activity) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _agendaCard(activity),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _filterLabel(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      value,
      style: const TextStyle(
        color: prabencanaInk,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _chips(
    List<String> items,
    String value,
    ValueChanged<String> onSelected,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: <Widget>[
        _chip('Semua', value.isEmpty, () => onSelected('')),
        for (final item in items)
          _chip(item, value == item, () => onSelected(item)),
      ],
    ),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 7),
    child: ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : prabencanaMuted,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: prabencanaNavy,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? prabencanaNavy : prabencanaLine),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    ),
  );

  Widget _agendaCard(PrabencanaActivity activity) => PrabencanaCard(
    onTap: () => Get.toNamed<void>(
      PrabencanaRoutes.activity,
      arguments: <String, dynamic>{'id': activity.id},
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PrabencanaBadge.program(activity.program),
            const Spacer(),
            PrabencanaBadge.status(activity.status),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          activity.name,
          style: const TextStyle(
            color: prabencanaInk,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          _dataController.programName(activity.program, activity.refId),
          style: const TextStyle(color: prabencanaMuted, fontSize: 9.5),
        ),
        const SizedBox(height: 9),
        Row(
          children: <Widget>[
            const Icon(
              Icons.access_time_rounded,
              color: prabencanaMuted,
              size: 13,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '${PrabencanaStore.formatDate(activity.date)}${activity.time == null ? '' : ', ${activity.time} WIB'}',
                style: const TextStyle(color: prabencanaMuted, fontSize: 9.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            const Icon(
              Icons.location_on_outlined,
              color: prabencanaMuted,
              size: 13,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                activity.location,
                style: const TextStyle(color: prabencanaMuted, fontSize: 9.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        const Divider(height: 1, color: prabencanaLine),
        const SizedBox(height: 8),
        const Row(
          children: <Widget>[
            Text(
              'Buka detail aktivitas',
              style: TextStyle(
                color: prabencanaOrange,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 4),
            Icon(
              Icons.arrow_forward_rounded,
              color: prabencanaOrange,
              size: 13,
            ),
          ],
        ),
      ],
    ),
  );

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date != null) setState(() => _date = date);
  }
}
