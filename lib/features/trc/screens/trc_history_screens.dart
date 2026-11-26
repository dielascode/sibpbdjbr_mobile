import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../models/trc_models.dart';
import '../services/trc_store.dart';
import '../widgets/trc_widgets.dart';

class TrcHistoryScreen extends StatefulWidget {
  const TrcHistoryScreen({super.key});

  @override
  State<TrcHistoryScreen> createState() => _TrcHistoryScreenState();
}

class _TrcHistoryScreenState extends State<TrcHistoryScreen> {
  final TextEditingController _search = TextEditingController();
  bool _showFilters = false;
  String _type = 'Semua';
  String _status = 'Semua';
  String _district = 'Semua';
  DateTime? _fromDate;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final DateTime now = DateTime.now();
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      helpText: 'Tampilkan tugas sejak tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (selected != null) setState(() => _fromDate = selected);
  }

  void _resetFilters() {
    setState(() {
      _type = 'Semua';
      _status = 'Semua';
      _district = 'Semua';
      _fromDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    return TrcPage(
      title: 'Riwayat Tugas',
      subtitle: 'Arsip penugasan dan hasil kegiatan',
      bottomNavigation: true,
      trailing: IconButton(
        tooltip: 'Filter',
        onPressed: () => setState(() => _showFilters = !_showFilters),
        icon: Icon(
          Icons.filter_list_rounded,
          color: _showFilters ? TrcPalette.brand : TrcPalette.navy,
        ),
        style: IconButton.styleFrom(
          backgroundColor: TrcPalette.soft,
          fixedSize: const Size(43, 43),
        ),
      ),
      children: <Widget>[
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari nomor laporan, mis. LP-260930',
            hintStyle: trcText(size: 11.5, color: TrcPalette.muted),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 19,
              color: TrcPalette.muted,
            ),
            filled: true,
            fillColor: TrcPalette.soft,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: TrcPalette.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: TrcPalette.line),
            ),
          ),
          style: trcText(size: 12.5, color: TrcPalette.navy),
        ),
        if (_showFilters) ...<Widget>[
          const SizedBox(height: 12),
          TrcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Filter riwayat',
                        style: trcText(
                          size: 13,
                          weight: FontWeight.w800,
                          color: TrcPalette.navy,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: Text(
                        'Atur ulang',
                        style: trcText(
                          size: 11,
                          weight: FontWeight.w800,
                          color: TrcPalette.brand,
                        ),
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: _chooseDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: TrcPalette.soft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: TrcPalette.line),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: TrcPalette.navy,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _fromDate == null
                                ? 'Sejak tanggal'
                                : store.formatDate(
                                    _fromDate!.toIso8601String(),
                                  ),
                            style: trcText(
                              size: 12,
                              color: _fromDate == null
                                  ? TrcPalette.muted
                                  : TrcPalette.navy,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: TrcPalette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                Obx(() {
                  final List<TrcHistory> all = store.allHistory;
                  final List<String> types = <String>[
                    'Semua',
                    ...{for (final TrcHistory item in all) item.type},
                  ];
                  final List<String> statuses = <String>[
                    'Semua',
                    ...{for (final TrcHistory item in all) item.status},
                  ];
                  final List<String> districts = <String>[
                    'Semua',
                    ...{for (final TrcHistory item in all) item.district},
                  ];
                  if (!types.contains(_type)) _type = 'Semua';
                  if (!statuses.contains(_status)) _status = 'Semua';
                  if (!districts.contains(_district)) _district = 'Semua';
                  return Column(
                    children: <Widget>[
                      TrcSelectField(
                        label: 'Jenis bencana',
                        value: _type,
                        options: types,
                        onChanged: (String value) =>
                            setState(() => _type = value),
                      ),
                      TrcSelectField(
                        label: 'Status',
                        value: _status,
                        options: statuses,
                        onChanged: (String value) =>
                            setState(() => _status = value),
                      ),
                      TrcSelectField(
                        label: 'Lokasi (kecamatan)',
                        value: _district,
                        options: districts,
                        onChanged: (String value) =>
                            setState(() => _district = value),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
        const SizedBox(height: 13),
        Obx(() {
          final List<TrcHistory> all = store.allHistory;
          final String query = _search.text.trim().toLowerCase();
          final List<TrcHistory> filtered =
              all.where((TrcHistory h) {
                final bool matchQuery =
                    query.isEmpty ||
                    h.no.toLowerCase().contains(query) ||
                    h.type.toLowerCase().contains(query) ||
                    h.place.toLowerCase().contains(query) ||
                    h.district.toLowerCase().contains(query);
                final bool matchType = _type == 'Semua' || h.type == _type;
                final bool matchStatus =
                    _status == 'Semua' || h.status == _status;
                final bool matchDistrict =
                    _district == 'Semua' || h.district == _district;
                final bool matchDate =
                    _fromDate == null ||
                    h.date.compareTo(
                          _fromDate!.toIso8601String().substring(0, 10),
                        ) >=
                        0;
                return matchQuery &&
                    matchType &&
                    matchStatus &&
                    matchDistrict &&
                    matchDate;
              }).toList()..sort(
                (TrcHistory a, TrcHistory b) => b.date.compareTo(a.date),
              );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TrcSectionTitle(
                'Tugas tercatat',
                top: 5,
                trailing: Text(
                  '${filtered.length} dari ${all.length}',
                  style: trcText(
                    size: 10.5,
                    weight: FontWeight.w800,
                    color: TrcPalette.brand,
                  ),
                ),
              ),
              if (filtered.isEmpty)
                const TrcCard(
                  child: Center(
                    child: Text(
                      'Tidak ada tugas yang cocok dengan pencarian atau filter.',
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (TrcHistory h) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: TrcCard(
                      onTap: () => Get.toNamed<void>(
                        TrcRoutes.historyDetail,
                        arguments: <String, dynamic>{'no': h.no},
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            width: 43,
                            height: 43,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4FB),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              trcTypeIcon(h.type),
                              color: TrcPalette.navy,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${h.type} • ${h.place}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: trcText(
                                    size: 12.5,
                                    weight: FontWeight.w900,
                                    color: TrcPalette.navy,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  h.no,
                                  style: trcText(
                                    size: 10.5,
                                    color: TrcPalette.muted,
                                  ),
                                ),
                                Text(
                                  '${store.formatDate(h.date)} • Durasi ${h.duration}',
                                  style: trcText(
                                    size: 10.5,
                                    color: TrcPalette.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          TrcStatusPill(
                            label: h.status == TrcReportStatus.completed
                                ? 'Selesai'
                                : h.status,
                            tone: _historyTone(h.status),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        }),
        const TrcNotice(
          tone: 'navy',
          child: Text(
            'Riwayat bersifat dapat ditelusuri. Catatan perubahan status dan laporan yang sudah dikirim tidak dihapus dari arsip perangkat prototipe.',
          ),
        ),
      ],
    );
  }
}

class TrcHistoryDetailScreen extends StatelessWidget {
  const TrcHistoryDetailScreen({super.key});

  Future<void> _export(
    TrcHistory history,
    TrcTask? task,
    TrcStore store,
  ) async {
    final StringBuffer text = StringBuffer()
      ..writeln('LAPORAN KEGIATAN TRC (DATA DEMONSTRASI)')
      ..writeln('Nomor laporan: ${history.no}')
      ..writeln('Jenis kejadian: ${history.type}')
      ..writeln('Lokasi: ${history.place}, ${history.district}')
      ..writeln('Tanggal: ${store.formatDate(history.date)}')
      ..writeln('Durasi: ${history.duration}')
      ..writeln('Status: ${history.status}')
      ..writeln();
    if (task != null) {
      text
        ..writeln('NOMOR PENUGASAN: ${task.assignmentNo}')
        ..writeln('Pemberi tugas: ${task.assigner}')
        ..writeln('Instruksi: ${task.instruction}')
        ..writeln('\nKRONOLOGI STATUS');
      for (final Map<String, dynamic> log in task.logs) {
        final int step = int.tryParse('${log['step']}') ?? -1;
        final String label = step >= 0 && step < TrcTaskSteps.all.length
            ? TrcTaskSteps.all[step]
            : 'Pembaruan status';
        text.writeln(
          '- $label | ${store.formatDateTime(log['at']?.toString())} | ${log['by'] ?? trcOperatorName}',
        );
      }
      text
        ..writeln('\nUPDATE LAPANGAN')
        ..writeln('Jumlah update: ${task.updates.length}');
      for (final Map<String, dynamic> update in task.updates) {
        text.writeln(
          '- ${store.formatDateTime(update['at']?.toString())}: ${update['summary'] ?? '-'}',
        );
      }
      text
        ..writeln('\nKEBUTUHAN')
        ..writeln('Jumlah item: ${task.needs.length}');
      for (final TrcNeed need in task.needs) {
        text.writeln(
          '- ${need.name}: ${need.quantity} ${need.unit}; status ${need.status}; lokasi ${need.location ?? '-'}; waktu ${need.neededAt ?? '-'}; dokumentasi ${need.attachments.length} foto',
        );
      }
      text
        ..writeln('\nLAPORAN AKHIR')
        ..writeln(task.report?['summary']?.toString() ?? 'Belum tersedia');
    }
    text.writeln(
      '\nCatatan: seluruh data pada paket ini merupakan data demonstrasi, bukan data resmi BPBD.',
    );
    try {
      final Directory directory = Directory.systemTemp;
      final File file = File('${directory.path}/Laporan-TRC-${history.no}.txt');
      await file.writeAsString(text.toString(), flush: true);
      await Share.shareXFiles(<XFile>[
        XFile(file.path),
      ], subject: 'Laporan TRC ${history.no}');
    } catch (error) {
      store.showMessage('Tidak dapat menyiapkan berkas laporan: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final dynamic args = Get.arguments;
    final String no = args is Map
        ? (args['no']?.toString() ?? args['taskNo']?.toString() ?? '')
        : '';
    TrcHistory? history;
    for (final TrcHistory item in store.allHistory) {
      if (item.no == no) {
        history = item;
        break;
      }
    }
    if (history == null) {
      return TrcPage(
        title: 'Detail Riwayat',
        subtitle: no,
        onBack: () => Get.back<void>(),
        children: <Widget>[
          const TrcNotice(
            tone: 'amber',
            child: Text(
              'Data riwayat tidak ditemukan pada penyimpanan perangkat ini.',
            ),
          ),
          TrcButton(label: 'Kembali', onPressed: () => Get.back<void>()),
        ],
      );
    }
    final TrcHistory foundHistory = history;
    TrcTask? task;
    for (final TrcTask item in store.tasks) {
      if (item.no == foundHistory.no) {
        task = item;
        break;
      }
    }
    final TrcTask? liveTask = task;
    // Arsip contoh dari Figma Make tetap menampilkan kronologi demonstrasi
    // ketika detail tugas live memang tidak tersimpan di perangkat.
    final List<Map<String, dynamic>> logs = liveTask != null
        ? liveTask.logs
        : <Map<String, dynamic>>[
            <String, dynamic>{
              'step': 0,
              'at': '${foundHistory.date}T08:10:00',
              'by': 'Petugas TRC (contoh)',
            },
            <String, dynamic>{
              'step': 1,
              'at': '${foundHistory.date}T08:25:00',
              'by': 'Petugas TRC (contoh)',
            },
            <String, dynamic>{
              'step': 2,
              'at': '${foundHistory.date}T09:05:00',
              'by': 'Petugas TRC (contoh)',
            },
            <String, dynamic>{
              'step': 3,
              'at': '${foundHistory.date}T09:20:00',
              'by': 'Petugas TRC (contoh)',
            },
            <String, dynamic>{
              'step': 4,
              'at': '${foundHistory.date}T11:30:00',
              'by': 'Petugas TRC (contoh)',
            },
            <String, dynamic>{
              'step': 6,
              'at': '${foundHistory.date}T12:10:00',
              'by': 'Verifikator (contoh)',
            },
          ];
    return TrcPage(
      title: 'Detail Riwayat',
      subtitle: foundHistory.no,
      onBack: () => Get.back<void>(),
      footer: Row(
        children: <Widget>[
          Expanded(
            child: TrcButton(
              label: 'Lihat Laporan',
              icon: Icons.description_outlined,
              variant: TrcButtonVariant.ghost,
              onPressed: liveTask == null
                  ? () => store.showMessage(
                      'Menampilkan ringkasan laporan akhir (contoh).',
                    )
                  : () => Get.toNamed<void>(
                      TrcRoutes.finalReport,
                      arguments: <String, dynamic>{'taskNo': foundHistory.no},
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TrcButton(
              label: 'Unduh',
              icon: Icons.download_outlined,
              onPressed: () => _export(foundHistory, liveTask, store),
            ),
          ),
        ],
      ),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: TrcPalette.navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TrcStatusPill(
                label: foundHistory.status,
                tone: _historyTone(foundHistory.status),
              ),
              const SizedBox(height: 8),
              Text(
                foundHistory.type,
                style: trcText(
                  size: 21,
                  weight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                '${foundHistory.place}, Kec. ${foundHistory.district} • ${store.formatDate(foundHistory.date)} • ${foundHistory.duration}',
                style: trcText(size: 11.5, color: Colors.white70),
              ),
            ],
          ),
        ),
        TrcFormSection(
          number: 1,
          title: 'Laporan awal & penugasan',
          children: <Widget>[
            TrcKeyValue(label: 'Nomor laporan', value: foundHistory.no),
            TrcKeyValue(
              label: 'Pemberi tugas',
              value: liveTask?.assigner ?? 'Pusdalops BPBD (contoh)',
            ),
            TrcKeyValue(
              label: 'Nomor surat tugas',
              value: liveTask?.assignmentNo,
            ),
            TrcKeyValue(
              label: 'Sumber informasi',
              value:
                  liveTask?.initialCondition['source']?.toString() ??
                  'Laporan warga',
            ),
          ],
        ),
        TrcFormSection(
          number: 2,
          title: 'Personel',
          children: const <Widget>[
            TrcKeyValue(label: 'Regu', value: 'Regu Alpha (contoh)'),
            TrcKeyValue(label: 'Anggota', value: 'Data personel contoh'),
          ],
        ),
        TrcSectionTitle('Kronologi perubahan status'),
        TrcCard(
          child: logs.isEmpty
              ? Text(
                  'Belum ada catatan perubahan status yang tersimpan.',
                  style: trcText(size: 11.5, color: TrcPalette.muted),
                )
              : Column(
                  children: logs.map((Map<String, dynamic> log) {
                    final int step = int.tryParse('${log['step']}') ?? -1;
                    final String label =
                        step >= 0 && step < TrcTaskSteps.all.length
                        ? TrcTaskSteps.all[step]
                        : 'Pembaruan status';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.circle,
                            size: 8,
                            color: TrcPalette.brand,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  label,
                                  style: trcText(
                                    size: 12.5,
                                    weight: FontWeight.w800,
                                    color: TrcPalette.navy,
                                  ),
                                ),
                                Text(
                                  '${store.formatDateTime(log['at']?.toString())} • ${log['by'] ?? trcOperatorName}',
                                  style: trcText(
                                    size: 10.5,
                                    color: TrcPalette.muted,
                                  ),
                                ),
                                if (log['gps'] != null)
                                  Text(
                                    'GPS: ${log['gps']}',
                                    style: trcText(
                                      size: 10,
                                      color: TrcPalette.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
        TrcFormSection(
          number: 3,
          title: 'Catatan komunikasi',
          children: <Widget>[
            TrcKeyValue(
              label: 'Pusdalops',
              value:
                  liveTask?.instruction ??
                  'Instruksi penugasan dicatat (contoh).',
            ),
            TrcKeyValue(
              label: 'Jumlah update lapangan',
              value:
                  liveTask?.updates.length.toString() ??
                  '2 update terkirim (contoh)',
            ),
          ],
        ),
        TrcFormSection(
          number: 4,
          title: 'Update lapangan',
          children: liveTask == null || liveTask.updates.isEmpty
              ? <Widget>[
                  const TrcKeyValue(
                    label: 'Jumlah update',
                    value: '2 update terkirim (contoh)',
                  ),
                ]
              : liveTask.updates
                    .map(
                      (Map<String, dynamic> update) => TrcKeyValue(
                        label: store.formatDateTime(update['at']?.toString()),
                        value: update['summary']?.toString(),
                      ),
                    )
                    .toList(),
        ),
        TrcFormSection(
          number: 5,
          title: 'Permintaan kebutuhan & distribusi',
          children: liveTask == null || liveTask.needs.isEmpty
              ? <Widget>[
                  const TrcKeyValue(
                    label: 'Kebutuhan',
                    value: 'Perahu karet • DITERIMA (contoh)',
                  ),
                ]
              : liveTask.needs
                    .map(
                      (TrcNeed need) => TrcKeyValue(
                        label: '${need.name} (${need.quantity} ${need.unit})',
                        value: need.status,
                      ),
                    )
                    .toList(),
        ),
        TrcFormSection(
          number: 6,
          title: 'Hasil penanganan & dokumentasi',
          children: <Widget>[
            TrcKeyValue(
              label: 'Hasil',
              value:
                  liveTask?.report?['summary']?.toString() ??
                  'Penanganan dilaksanakan sesuai prosedur (contoh).',
            ),
            TrcKeyValue(
              label: 'Jumlah update',
              value: liveTask?.updates.length.toString(),
            ),
            TrcKeyValue(
              label: 'Dokumentasi',
              value: liveTask?.report?['photos'] is List
                  ? '${(liveTask!.report!['photos'] as List).length} foto'
                  : liveTask == null
                  ? '6 foto (contoh)'
                  : 'Lihat berkas yang tersimpan',
            ),
          ],
        ),
        TrcFormSection(
          number: 7,
          title: 'Status verifikasi',
          children: <Widget>[
            TrcKeyValue(label: 'Laporan akhir', value: foundHistory.status),
            TrcKeyValue(
              label: 'Status laporan',
              value: liveTask?.report?['status']?.toString(),
            ),
          ],
        ),
        const TrcNotice(
          tone: 'navy',
          child: Text(
            'Arsip yang tidak memiliki detail live hanya menampilkan ringkasan riwayat yang tersimpan. Data demonstrasi, bukan data resmi BPBD.',
          ),
        ),
      ],
    );
  }
}

String _historyTone(String status) {
  if (status == TrcReportStatus.completed) return 'green';
  if (status == TrcReportStatus.revision) return 'red';
  if (status == 'Diserahterimakan') return 'blue';
  return 'amber';
}
