import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../widgets/widgets.dart';

class _PortalRow {
  final int id;
  final String title;
  final String subtitle;
  final String subdistrict;
  final String village;
  final String status;
  final bool isLevel;

  const _PortalRow({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.subdistrict,
    required this.village,
    required this.status,
    this.isLevel = false,
  });
}

class PrabencanaPortalScreen extends StatefulWidget {
  const PrabencanaPortalScreen({super.key});

  @override
  State<PrabencanaPortalScreen> createState() => _PrabencanaPortalScreenState();
}

class _PrabencanaPortalScreenState extends State<PrabencanaPortalScreen> {
  late String _tab;
  String _query = '';
  String _subdistrict = '';
  String _village = '';
  String _status = '';

  PrabencanaDataController get _dataController =>
      Get.find<PrabencanaDataController>();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    final initial = args is Map ? args['program']?.toString() : null;
    _tab = PrabencanaProgram.all.contains(initial)
        ? initial!
        : PrabencanaProgram.destana;
    if (!_dataController.hasLoaded) {
      _dataController.loadAll();
    }
  }

  List<_PortalRow> _rows() {
    switch (_tab) {
      case PrabencanaProgram.destana:
        return _dataController.destanas
            .map(
              (_d) => _PortalRow(
                id: _d.id,
                title: _d.village,
                subtitle: 'Kec. ${_d.subdistrict} • ${_d.leader}',
                subdistrict: _d.subdistrict,
                village: _d.village,
                status:
                    _d.classification ??
                    (_d.sk.available ? 'SK Tersedia' : 'Belum ada SK'),
              ),
            )
            .toList();
      case PrabencanaProgram.kencana:
        return _dataController.kencanas
            .map(
              (_k) => _PortalRow(
                id: _k.id,
                title: _k.activityName,
                subtitle: 'Kec. ${_k.subdistrict}',
                subdistrict: _k.subdistrict,
                village: '',
                status: _k.status,
              ),
            )
            .toList();
      case PrabencanaProgram.pestana:
        return _dataController.pestanas
            .map(
              (_p) => _PortalRow(
                id: _p.id,
                title: _p.name,
                subtitle: '${_p.village}, Kec. ${_p.subdistrict}',
                subdistrict: _p.subdistrict,
                village: _p.village,
                status: _p.status,
              ),
            )
            .toList();
      default:
        return _dataController.spabs
            .map(
              (_s) => _PortalRow(
                id: _s.id,
                title: _s.name,
                subtitle: '${_s.village}, Kec. ${_s.subdistrict}',
                subdistrict: _s.subdistrict,
                village: _s.village,
                status: _s.level,
                isLevel: true,
              ),
            )
            .toList();
    }
  }

  void _changeTab(String program) {
    setState(() {
      _tab = program;
      _query = '';
      _subdistrict = '';
      _village = '';
      _status = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final all = _rows();
      final isLoading = _dataController.isLoading.value;
      final subdistricts =
          all
              .map((e) => e.subdistrict)
              .where((e) => e.isNotEmpty && e != '-')
              .toSet()
              .toList()
            ..sort();
      final villages =
          all
              .where(
                (e) => _subdistrict.isEmpty || e.subdistrict == _subdistrict,
              )
              .map((e) => e.village)
              .where((e) => e.isNotEmpty && e != '-')
              .toSet()
              .toList()
            ..sort();
      final statuses =
          all
              .map((e) => e.status)
              .where((e) => e.isNotEmpty && e != '-')
              .toSet()
              .toList()
            ..sort();
      final filtered = all.where((_PortalRow row) {
        final queryOk =
            row.title.toLowerCase().contains(_query.toLowerCase()) ||
            row.subtitle.toLowerCase().contains(_query.toLowerCase());
        return queryOk &&
            (_subdistrict.isEmpty || row.subdistrict == _subdistrict) &&
            (_village.isEmpty || row.village == _village) &&
            (_status.isEmpty || row.status == _status);
      }).toList();

      return PrabencanaPage(
        showBottomNav: true,
        children: <Widget>[
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Program Prabencana',
                            style: TextStyle(
                              color: prabencanaNavy,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Lihat dan pilih data program terdaftar',
                            style: TextStyle(
                              color: prabencanaMuted,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: isLoading
                          ? null
                          : () => _dataController.loadAll(),
                      icon: Icon(
                        Icons.refresh_rounded,
                        color: isLoading ? prabencanaMuted : prabencanaNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: prabencanaBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: PrabencanaProgram.all.map((program) {
                      final active = _tab == program;
                      return Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(9),
                          onTap: () => _changeTab(program),
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: active
                                  ? prabencanaNavy
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                              boxShadow: active
                                  ? const <BoxShadow>[
                                      BoxShadow(
                                        color: Color(0x1A000000),
                                        blurRadius: 5,
                                        offset: Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              program,
                              style: TextStyle(
                                color: active ? Colors.white : prabencanaMuted,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Cari nama...',
                    hintStyle: const TextStyle(
                      color: Color(0xFFA0AEC0),
                      fontSize: 12,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 19,
                      color: prabencanaMuted,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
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
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: PrabencanaSelect(
                        value: _subdistrict.isEmpty ? null : _subdistrict,
                        hint: 'Semua kecamatan',
                        options: subdistricts,
                        onChanged: (value) => setState(() {
                          _subdistrict = value ?? '';
                          _village = '';
                        }),
                      ),
                    ),
                    if (_tab != PrabencanaProgram.kencana) ...<Widget>[
                      const SizedBox(width: 8),
                      Expanded(
                        child: PrabencanaSelect(
                          value: _village.isEmpty ? null : _village,
                          hint: 'Semua desa',
                          options: villages,
                          onChanged: (value) =>
                              setState(() => _village = value ?? ''),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                PrabencanaSelect(
                  value: _status.isEmpty ? null : _status,
                  hint: _tab == PrabencanaProgram.spab
                      ? 'Semua tingkat'
                      : 'Semua status',
                  options: statuses,
                  onChanged: (value) => setState(() => _status = value ?? ''),
                ),
                const SizedBox(height: 13),
                Text(
                  '${filtered.length} data ditemukan • $_tab',
                  style: const TextStyle(
                    color: prabencanaMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (isLoading && all.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: prabencanaOrange),
                    ),
                  )
                else if (filtered.isEmpty)
                  const PrabencanaEmpty(
                    text: 'Data tidak ditemukan',
                    subtitle: 'Ubah kata kunci atau filter pencarian.',
                  )
                else
                  ...filtered.map(
                    (row) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PrabencanaCard(
                        onTap: () => Get.toNamed<void>(
                          PrabencanaRoutes.detail,
                          arguments: <String, dynamic>{
                            'program': _tab,
                            'id': row.id,
                          },
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: PrabencanaProgram.color(_tab),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                PrabencanaProgram.icon(_tab),
                                color: PrabencanaProgram.foreground(_tab),
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    row.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: prabencanaInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    row.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: prabencanaMuted,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  if (row.isLevel)
                                    PrabencanaBadge.level(row.status)
                                  else
                                    PrabencanaBadge(label: row.status),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFFA0AEC0),
                              size: 21,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
