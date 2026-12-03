import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/trc_models.dart';
import '../services/trc_store.dart';
import '../widgets/trc_widgets.dart';

String _currentTaskNo() {
  final dynamic args = Get.arguments;
  return args is Map ? (args['taskNo']?.toString() ?? args['id']?.toString() ?? '') : '';
}


class TrcUpdateScreen extends StatefulWidget {
  const TrcUpdateScreen({super.key});

  @override
  State<TrcUpdateScreen> createState() => _TrcUpdateScreenState();
}

class _TrcUpdateScreenState extends State<TrcUpdateScreen> {
  late final TrcStore store;
  late final TrcTask task;
  late final Map<String, TextEditingController> fields;

  List<String> actions = <String>[];
  List<String> needs = <String>[];
  List<Map<String, dynamic>> photos = <Map<String, dynamic>>[];

  bool draftLoaded = false;

  static const List<String> actionOptions = <String>[
    'Asesmen',
    'Evakuasi',
    'Pengamanan',
    'Pertolongan',
    'Koordinasi',
    'Lainnya',
  ];

  static const List<String> needOptions = <String>[
    'Tambahan personel',
    'Logistik',
    'Kendaraan',
    'Peralatan',
    'Kendala akses',
    'Kendala komunikasi',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();

    store = Get.find<TrcStore>();
    task = store.task(_currentTaskNo());

    fields = <String, TextEditingController>{
      'situasi': TextEditingController(),
      'perkembangan': TextEditingController(),
      'lingkungan': TextEditingController(),
      'cuaca': TextEditingController(
        text: task.initialCondition['weather']?.toString() ?? '',
      ),
      'akses': TextEditingController(),
      'tindakanDetail': TextEditingController(),
      'korban': TextEditingController(),
      'pengungsi': TextEditingController(),
      'terdampak': TextEditingController(),
      'kerusakan': TextEditingController(),
      'fasum': TextEditingController(),
      'butuhDetail': TextEditingController(),
      'catatan': TextEditingController(),
    };

    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final Map<String, dynamic> saved =
        await store.readDraft('upd-${task.no}');

    if (!mounted) return;

    for (final MapEntry<String, TextEditingController> entry
        in fields.entries) {
      if (saved.containsKey(entry.key)) {
        entry.value.text = saved[entry.key]?.toString() ?? '';
      }
    }

    setState(() {
      actions = List<String>.from(
        saved['actions'] as List? ?? <String>[],
      );

      needs = List<String>.from(
        saved['needs'] as List? ?? <String>[],
      );

      photos = (saved['photos'] as List? ?? <dynamic>[])
          .whereType<Map>()
          .map((Map e) => Map<String, dynamic>.from(e))
          .toList();

      draftLoaded = true;
    });
  }

  @override
  void dispose() {
    for (final TextEditingController controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveDraft() async {
    await store.saveDraft('upd-${task.no}', <String, dynamic>{
      for (final MapEntry<String, TextEditingController> e
          in fields.entries)
        e.key: e.value.text,
      'actions': actions,
      'needs': needs,
      'photos': photos,
    });

    if (!mounted) return;

    store.showMessage('Draft disimpan di perangkat.');
  }

  Future<void> _submit() async {
    final String summary = fields['situasi']!.text.trim();

    if (summary.isEmpty) {
      store.showMessage('Isi situasi lapangan terlebih dahulu.');
      return;
    }

    final List<String> impactDetails = <String>[
      if (fields['korban']!.text.trim().isNotEmpty)
        'Korban: ${fields['korban']!.text.trim()}',
      if (fields['pengungsi']!.text.trim().isNotEmpty)
        'Pengungsi: ${fields['pengungsi']!.text.trim()}',
      if (fields['terdampak']!.text.trim().isNotEmpty)
        'Masyarakat terdampak: ${fields['terdampak']!.text.trim()}',
      if (fields['kerusakan']!.text.trim().isNotEmpty)
        'Kerusakan: ${fields['kerusakan']!.text.trim()}',
      if (fields['fasum']!.text.trim().isNotEmpty)
        'Fasilitas terdampak: ${fields['fasum']!.text.trim()}',
    ];

    final List<String> handlingDetails = <String>[
      if (actions.isNotEmpty)
        'Jenis tindakan: ${actions.join(', ')}',
      if (fields['tindakanDetail']!.text.trim().isNotEmpty)
        'Rincian tindakan: ${fields['tindakanDetail']!.text.trim()}',
    ];

    final List<String> obstacleDetails = <String>[
      if (fields['akses']!.text.trim().isNotEmpty)
        'Kondisi akses: ${fields['akses']!.text.trim()}',
      if (needs.isNotEmpty)
        'Kebutuhan/kendala: ${needs.join(', ')}',
    ];

    final Map<String, dynamic> reportData = <String, dynamic>{
      'perkembangan': fields['perkembangan']!.text.trim(),
      'lingkungan': fields['lingkungan']!.text.trim(),
      'cuaca': fields['cuaca']!.text.trim(),
      'akses': fields['akses']!.text.trim(),
      'tindakanDetail': fields['tindakanDetail']!.text.trim(),
      'korban': fields['korban']!.text.trim(),
      'pengungsi': fields['pengungsi']!.text.trim(),
      'terdampak': fields['terdampak']!.text.trim(),
      'kerusakan': fields['kerusakan']!.text.trim(),
      'fasum': fields['fasum']!.text.trim(),
      'butuhDetail': fields['butuhDetail']!.text.trim(),
      'catatan': fields['catatan']!.text.trim(),
      'actions': actions,
      'needs': needs,
    };

    final bool submitted = await store.submitSituationReport(
      taskNo: task.no,
      situation: summary,
      impactUpdate: impactDetails.join('\n'),
      handlingUpdate: handlingDetails.join('\n'),
      obstacles: <String>[
        ...obstacleDetails,
        if (fields['catatan']!.text.trim().isNotEmpty)
          'Catatan Pusdalops: ${fields['catatan']!.text.trim()}',
        if (fields['butuhDetail']!.text.trim().isNotEmpty)
          'Rincian kebutuhan: ${fields['butuhDetail']!.text.trim()}',
      ].join('\n'),
      reportData: reportData,
      photos: photos,
    );

    if (!submitted || !mounted) return;

    await store.removeDraft('upd-${task.no}');

    if (!mounted) return;

    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    if (!draftLoaded) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return TrcPage(
      title: 'Laporan Situasi / Update Lapangan',
      subtitle: task.no,
      onBack: () => Get.back<void>(),
      footer: Row(
        children: <Widget>[
          Expanded(
            child: TrcButton(
              label: 'Simpan Draft',
              variant: TrcButtonVariant.ghost,
              onPressed: _saveDraft,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TrcButton(
              label: 'Kirim ke Pusdalops',
              icon: Icons.send_rounded,
              variant: TrcButtonVariant.orange,
              onPressed: _submit,
            ),
          ),
        ],
      ),
      children: <Widget>[
        const TrcNotice(
          tone: 'navy',
          child: Text(
            'Update lapangan dikirim langsung ke server BPBD. '
            'Pastikan koneksi internet tersedia saat mengirim laporan.',
          ),
        ),
        TrcFormSection(
          number: 1,
          title: 'Informasi umum',
          children: <Widget>[
            TrcKeyValue(label: 'Nomor laporan', value: task.no),
            TrcKeyValue(label: 'Nomor penugasan', value: task.assignmentNo),
            TrcKeyValue(label: 'Jenis kejadian', value: task.type),
            TrcKeyValue(
              label: 'Lokasi',
              value: '${task.village}, ${task.district}',
            ),
            TrcKeyValue(
              label: 'Waktu update',
              value: store.formatDateTime(
                DateTime.now().toIso8601String(),
              ),
            ),
            const TrcKeyValue(
              label: 'Petugas pelapor',
              value: trcOperatorName,
            ),
          ],
        ),
        TrcFormSection(
          number: 2,
          title: 'Kondisi terkini',
          children: <Widget>[
            TrcFormField(
              label: 'Situasi lapangan *',
              controller: fields['situasi']!,
              hint: 'Gambaran situasi saat ini',
              maxLines: 3,
            ),
            TrcFormField(
              label: 'Perkembangan kejadian',
              controller: fields['perkembangan']!,
              maxLines: 2,
            ),
            TrcFormField(
              label: 'Kondisi lingkungan',
              controller: fields['lingkungan']!,
            ),
            TrcFormField(
              label: 'Kondisi cuaca',
              controller: fields['cuaca']!,
            ),
            TrcFormField(
              label: 'Kondisi akses',
              controller: fields['akses']!,
            ),
          ],
        ),
        TrcFormSection(
          number: 3,
          title: 'Tindakan yang dilakukan',
          children: <Widget>[
            TrcChoiceChips(
              options: actionOptions,
              selected: actions,
              onChanged: (List<String> value) {
                setState(() => actions = value);
              },
              multi: true,
            ),
            TrcFormField(
              label: 'Rincian tindakan',
              controller: fields['tindakanDetail']!,
              maxLines: 2,
            ),
          ],
        ),
        TrcFormSection(
          number: 4,
          title: 'Perkembangan dampak',
          children: <Widget>[
            TrcFormField(
              label: 'Korban',
              controller: fields['korban']!,
              hint: 'mis. meninggal 0, luka 2, hilang 0',
            ),
            TrcFormField(
              label: 'Pengungsi',
              controller: fields['pengungsi']!,
            ),
            TrcFormField(
              label: 'Masyarakat terdampak',
              controller: fields['terdampak']!,
            ),
            TrcFormField(
              label: 'Kerusakan',
              controller: fields['kerusakan']!,
            ),
            TrcFormField(
              label: 'Fasilitas terdampak',
              controller: fields['fasum']!,
            ),
          ],
        ),
        TrcFormSection(
          number: 5,
          title: 'Kebutuhan dan kendala',
          children: <Widget>[
            TrcChoiceChips(
              options: needOptions,
              selected: needs,
              onChanged: (List<String> value) {
                setState(() => needs = value);
              },
              multi: true,
            ),
            TrcFormField(
              label: 'Rincian',
              controller: fields['butuhDetail']!,
              maxLines: 2,
            ),
            Text(
              'Untuk pengajuan resmi gunakan menu Ajukan Kebutuhan.',
              style: trcText(size: 10.5, color: TrcPalette.muted),
            ),
          ],
        ),
        TrcFormSection(
          number: 6,
          title: 'Dokumentasi',
          children: <Widget>[
            TrcPhotoPicker(
              photos: photos,
              gpsText: store.currentPosition.value == null
                  ? null
                  : '${store.currentPosition.value!.latitude.toStringAsFixed(5)}, '
                      '${store.currentPosition.value!.longitude.toStringAsFixed(5)}',
              onChanged: (List<Map<String, dynamic>> value) {
                setState(() => photos = value);
              },
            ),
          ],
        ),
        TrcFormSection(
          number: 7,
          title: 'Catatan untuk Pusdalops',
          children: <Widget>[
            TrcFormField(
              label: 'Informasi yang perlu segera diketahui',
              controller: fields['catatan']!,
              maxLines: 3,
            ),
          ],
        ),
      ],
    );
  }
}


class TrcRequestScreen extends StatefulWidget {
  const TrcRequestScreen({super.key});
  @override
  State<TrcRequestScreen> createState() => _TrcRequestScreenState();
}

class _TrcRequestScreenState extends State<TrcRequestScreen> {
  late final TrcStore store;
  late final TrcTask task;

  final List<String> categories = <String>[
    'Logistik',
    'Peralatan',
  ];

  final TextEditingController quantity = TextEditingController();
  final TextEditingController reason = TextEditingController();
  final TextEditingController location = TextEditingController();
  final TextEditingController when = TextEditingController();
  final TextEditingController note = TextEditingController();

  String category = 'Peralatan';
  String priority = 'Tinggi';

  List<Map<String, dynamic>> availableItems = <Map<String, dynamic>>[];
  int? selectedItemId;
  bool loadingItems = false;

  List<Map<String, dynamic>> photos = <Map<String, dynamic>>[];
  TrcNeed? created;


 
@override
void initState() {
  super.initState();

  store = Get.find<TrcStore>();
  task = store.task(_currentTaskNo());

  location.text = '${task.village}, ${task.district}';

  _loadAvailableItems();
}

Future<void> _loadAvailableItems() async {
  if (!mounted) return;

  setState(() {
    loadingItems = true;
  });

  final List<Map<String, dynamic>> result =
      await store.loadAvailableTrcItems(
    category: category,
  );

  if (!mounted) return;

  setState(() {
    availableItems = result;
    loadingItems = false;

    if (selectedItemId != null &&
        !availableItems.any(
          (item) =>
              int.tryParse(item['id'].toString()) == selectedItemId,
        )) {
      selectedItemId = null;
    }
  });
}

Map<String, dynamic>? get selectedItem {
  if (selectedItemId == null) return null;

  for (final Map<String, dynamic> item in availableItems) {
    if (int.tryParse(item['id'].toString()) == selectedItemId) {
      return item;
    }
  }

  return null;
}

 @override
void dispose() {
  quantity.dispose();
  reason.dispose();
  location.dispose();
  when.dispose();
  note.dispose();

  super.dispose();
}

  Future<void> _pickNeededAt() async {
    final DateTime now = DateTime.now();
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
      helpText: 'Pilih tanggal kebutuhan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (date == null || !mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
      helpText: 'Pilih waktu kebutuhan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (time == null || !mounted) return;
    final DateTime selected = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final String day = selected.day.toString().padLeft(2, '0');
    final String month = selected.month.toString().padLeft(2, '0');
    final String hour = selected.hour.toString().padLeft(2, '0');
    final String minute = selected.minute.toString().padLeft(2, '0');
    when.text = '$day/$month/${selected.year} $hour:$minute WIB';
  }

 
  
  Future<void> submit() async {
  final int? amount = int.tryParse(quantity.text.trim());
  final Map<String, dynamic>? item = selectedItem;

  if (item == null) {
    store.showMessage('Pilih barang dari katalog terlebih dahulu.');
    return;
  }

  if (amount == null || amount <= 0) {
    store.showMessage('Jumlah kebutuhan harus lebih dari 0.');
    return;
  }

  final int availableQty =
      num.tryParse(item['available_qty'].toString())?.toInt() ?? 0;

  if (amount > availableQty) {
    store.showMessage(
      'Jumlah melebihi stok tersedia ($availableQty).',
    );
    return;
  }

  if (reason.text.trim().isEmpty) {
    store.showMessage('Alasan kebutuhan wajib diisi.');
    return;
  }

  final bool submitted = await store.submitResourceRequest(
    taskNo: task.no,
    category: category,
    itemId: selectedItemId!,
    itemName: item['name'].toString(),
    quantity: amount.toString(),
    unit: item['unit']?.toString() ?? '-',
    priority: priority,
    purpose: reason.text.trim(),
    location: location.text.trim(),
    neededAt: when.text.trim().isEmpty ? null : when.text.trim(),
    note: note.text.trim(),
    photos: photos,
  );

  if (!submitted || !mounted) return;

  final TrcTask refreshedTask = store.task(task.no);

  TrcNeed? submittedNeed;

  for (final TrcNeed need in refreshedTask.needs.reversed) {
    if (need.name == item['name'].toString() &&
        need.quantity == amount) {
      submittedNeed = need;
      break;
    }
  }

  if (submittedNeed == null) {
    store.showMessage(
      'Pengajuan terkirim, tetapi data belum ditemukan pada daftar kebutuhan.',
    );
    return;
  }

  setState(() {
    created = submittedNeed;
  });
}


 
@override
Widget build(BuildContext context) {
  if (created != null) {
    return TrcPage(
      title: 'Pengajuan Terkirim',
      subtitle: task.no,
      onBack: () => Get.back<void>(),
      footer: TrcButton(
        label: 'Kembali ke Kebutuhan Tim',
        onPressed: () => Get.back<void>(),
      ),
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF8F1),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: TrcPalette.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Menunggu proses tindak lanjut',
                style: trcText(
                  size: 15,
                  weight: FontWeight.w900,
                  color: TrcPalette.navy,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Pengajuan belum berarti barang disetujui atau diberikan. '
                'Stok tidak berubah.',
                textAlign: TextAlign.center,
                style: trcText(
                  size: 11.5,
                  color: TrcPalette.muted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const TrcSectionTitle('Riwayat status'),
        TrcCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${created!.name} • ${created!.quantity} ${created!.unit}',
                style: trcText(
                  size: 13,
                  weight: FontWeight.w900,
                  color: TrcPalette.navy,
                ),
              ),
              const SizedBox(height: 8),
              TrcStatusPill(
                label: created!.status,
                tone: trcNeedTone(created!.status),
              ),
              const SizedBox(height: 8),
              TrcKeyValue(
                label: 'Kategori',
                value: created!.category,
              ),
              TrcKeyValue(
                label: 'Prioritas',
                value: created!.priority,
              ),
              TrcKeyValue(
                label: 'Alasan',
                value: created!.reason,
              ),
              TrcKeyValue(
                label: 'Lokasi penggunaan',
                value: created!.location,
              ),
              TrcKeyValue(
                label: 'Waktu kebutuhan',
                value: created!.neededAt,
              ),
              TrcKeyValue(
                label: 'Dokumentasi',
                value: '${created!.attachments.length} foto',
              ),
              ...created!.logs.map(
                (Map<String, dynamic> log) => Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Text(
                    '• ${log['status']} — '
                    '${store.formatDateTime(log['at']?.toString())} '
                    '${log['note'] ?? ''}',
                    style: trcText(
                      size: 10.5,
                      color: TrcPalette.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  return TrcPage(
    title: 'Ajukan Kebutuhan',
    subtitle: '${task.no} • ${task.type}',
    onBack: () => Get.back<void>(),
    footer: TrcButton(
      label: 'Kirim Pengajuan',
      icon: Icons.send_rounded,
      variant: TrcButtonVariant.orange,
      onPressed: submit,
    ),
    children: <Widget>[
      const TrcNotice(
        tone: 'navy',
        child: Text(
          'Pengajuan diproses bagian Logistik. Tim Lapangan tidak dapat '
          'menyetujui atau mengubah stok. Pengajuan ini belum berarti '
          'barang sudah dialokasikan.',
        ),
      ),
      TrcFormSection(
        number: 1,
        title: 'Informasi kebutuhan',
        children: <Widget>[
          TrcChoiceChips(
            label: 'Jenis kebutuhan',
            options: categories,
            selected: <String>[category],
            onChanged: (List<String> value) {
              if (value.isNotEmpty && value.first != category) {
                setState(() {
                  category = value.first;
                  selectedItemId = null;
                  availableItems.clear();
                });

                _loadAvailableItems();
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Pilih barang dari katalog *',
                style: trcText(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: TrcPalette.navy,
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang katalog',
                onPressed: loadingItems ? null : _loadAvailableItems,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          if (loadingItems)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (availableItems.isEmpty)
            const TrcNotice(
              tone: 'amber',
              child: Text(
                'Belum ada barang dengan stok tersedia. '
                'Periksa kembali data stok di bagian Logistik.',
              ),
            )
          else
            DropdownButtonFormField<int>(
              initialValue: selectedItemId,
              isExpanded: true,
              decoration: const InputDecoration(
                hintText: 'Pilih barang',
                border: OutlineInputBorder(),
              ),
              items: availableItems.map((Map<String, dynamic> item) {
                final int? id = int.tryParse(item['id'].toString());
                final String itemName =
                    item['name']?.toString() ?? '-';
                final String itemUnit =
                    item['unit']?.toString() ?? '-';
                final String stock =
                    item['available_qty']?.toString() ?? '0';

                return DropdownMenuItem<int>(
                  value: id,
                  child: Text(
                    '$itemName • Stok $stock $itemUnit',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).where(
                (DropdownMenuItem<int> item) => item.value != null,
              ).toList(),
              onChanged: (int? value) {
                setState(() {
                  selectedItemId = value;
                });
              },
            ),
          if (selectedItem != null) ...<Widget>[
            const SizedBox(height: 8),
            TrcCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    selectedItem!['name']?.toString() ?? '-',
                    style: trcText(
                      size: 12,
                      weight: FontWeight.w900,
                      color: TrcPalette.navy,
                    ),
                  ),
                  const SizedBox(height: 5),
                  TrcKeyValue(
                    label: 'Satuan',
                    value: selectedItem!['unit']?.toString() ?? '-',
                  ),
                  TrcKeyValue(
                    label: 'Stok tersedia',
                    value:
                        '${selectedItem!['available_qty'] ?? 0} '
                        '${selectedItem!['unit'] ?? ''}',
                  ),
                  if (selectedItem!['category'] != null)
                    TrcKeyValue(
                      label: 'Kategori master barang',
                      value: selectedItem!['category'].toString(),
                    ),
                ],
              ),
            ),
          ],
          TrcFormField(
            label: 'Jumlah *',
            controller: quantity,
            keyboardType: TextInputType.number,
          ),
          TrcSelectField(
            label: 'Prioritas kebutuhan',
            value: priority,
            options: const <String>['Tinggi', 'Sedang', 'Rendah'],
            onChanged: (String value) {
              setState(() {
                priority = value;
              });
            },
          ),
          TrcFormField(
            label: 'Alasan kebutuhan *',
            controller: reason,
            maxLines: 3,
          ),
          TrcFormField(
            label: 'Lokasi penggunaan',
            controller: location,
          ),
          TrcFormField(
            label: 'Waktu kebutuhan',
            controller: when,
            hint: 'Pilih tanggal dan waktu kebutuhan',
            readOnly: true,
            onTap: _pickNeededAt,
            suffixIcon: const Icon(
              Icons.calendar_month_outlined,
              color: TrcPalette.muted,
            ),
          ),
          TrcFormField(
            label: 'Catatan tambahan',
            controller: note,
            maxLines: 2,
          ),
        ],
      ),
      TrcFormSection(
        number: 2,
        title: 'Dokumentasi (opsional)',
        children: <Widget>[
          TrcPhotoPicker(
            photos: photos,
            gpsText: store.currentPosition.value == null
                ? null
                : '${store.currentPosition.value!.latitude.toStringAsFixed(5)}, '
                    '${store.currentPosition.value!.longitude.toStringAsFixed(5)}',
            onChanged: (List<Map<String, dynamic>> value) {
              setState(() => photos = value);
            },
          ),
        ],
      ),
    ]    
  );
}

}

// ============================================================
// LAPORAN AKHIR TRC
// ============================================================

class TrcFinalReportScreen extends StatefulWidget {
  const TrcFinalReportScreen({super.key});

  @override
  State<TrcFinalReportScreen> createState() =>
      _TrcFinalReportScreenState();
}

class _TrcFinalReportScreenState
    extends State<TrcFinalReportScreen> {
  late final TrcStore store;
  late final TrcTask task;
  late final Map<String, TextEditingController> fields;
  late final String draftKey;

  List<String> checklist = <String>[
    'ya',
    'ya',
    'ya',
    'ya',
    'tr',
  ];

  List<Map<String, dynamic>> photos = <Map<String, dynamic>>[];

  bool draftLoaded = false;
  bool isSubmitting = false;

  static const List<String> checks = <String>[
    'Penanganan selesai',
    'Dokumentasi tersedia',
    'Peralatan sudah diperiksa',
    'Informasi sudah disampaikan kepada Pusdalops',
    'Serah terima sudah dilakukan',
  ];

  @override
  void initState() {
    super.initState();

    store = Get.find<TrcStore>();
    task = store.task(_currentTaskNo());
    draftKey = 'final-${task.no}';

    fields = <String, TextEditingController>{
      for (final String key in <String>[
        'ringkas',
        'kaji',
        'tindakan',
        'warga',
        'evak',
        'akhir',
        'kendala',
        'lanjut',
        'terima',
        'guna',
        'kembali',
        'belum',
        'kondAlat',
        'penerima',
        'serah',
      ])
        key: TextEditingController(),
    };

    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final Map<String, dynamic> saved =
        await store.readDraft(draftKey);

    if (!mounted) return;

    for (final MapEntry<String, TextEditingController> entry
        in fields.entries) {
      entry.value.text = saved[entry.key]?.toString() ?? '';
    }

    final dynamic savedChecklist = saved['checklist'];

    if (savedChecklist is List && savedChecklist.length == 5) {
      checklist = savedChecklist
          .map((dynamic item) => item.toString())
          .toList();
    }

    final dynamic savedPhotos = saved['photos'];

    if (savedPhotos is List) {
      photos = savedPhotos
          .whereType<Map>()
          .map((Map item) => Map<String, dynamic>.from(item))
          .toList();
    }

    final Map<String, dynamic>? report = task.report;

    if (report != null) {
      if (fields['ringkas']!.text.isEmpty) {
        fields['ringkas']!.text =
            report['summary']?.toString() ?? '';
      }

      final dynamic reportFields = report['fields'];

      if (reportFields is Map) {
        for (final String key in fields.keys) {
          if (fields[key]!.text.isEmpty) {
            fields[key]!.text =
                reportFields[key]?.toString() ?? '';
          }
        }
      }

      if (checklist.every((String value) => value == 'ya') &&
          report['checklist'] is List &&
          (report['checklist'] as List).length == 5) {
        checklist = (report['checklist'] as List)
            .map((dynamic item) => item.toString())
            .toList();
      }

      if (photos.isEmpty && report['photos'] is List) {
        photos = (report['photos'] as List)
            .whereType<Map>()
            .map((Map item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    setState(() {
      draftLoaded = true;
    });
  }

  @override
  void dispose() {
    for (final TextEditingController controller in fields.values) {
      controller.dispose();
    }

    super.dispose();
  }

  bool get _handover =>
      checklist.length == 5 && checklist[0] == 'belum';

  bool get _missingChecklist =>
      checklist.length != 5 ||
      checklist.asMap().entries.any(
        (MapEntry<int, String> entry) =>
            entry.value == 'belum' &&
            entry.key > 0 &&
            entry.key < 4,
      );

  bool get _showForm =>
      task.report == null ||
      task.report!['status'] == TrcReportStatus.draft ||
      task.report!['status'] == TrcReportStatus.revision;

  Future<void> _saveDraft() async {
    await store.saveDraft(draftKey, <String, dynamic>{
      for (final MapEntry<String, TextEditingController> entry
          in fields.entries)
        entry.key: entry.value.text,
      'checklist': checklist,
      'photos': photos,
    });

    if (task.report == null) {
      store.setReport(task.no, <String, dynamic>{
        'status': TrcReportStatus.draft,
      });
    }

    if (!mounted) return;

    store.showMessage('Draft laporan disimpan.');
  }

  Future<void> _submit() async {
    if (isSubmitting) return;

    if (fields['ringkas']!.text.trim().isEmpty) {
      store.showMessage('Ringkasan kegiatan wajib diisi.');
      return;
    }

    if (_handover && fields['lanjut']!.text.trim().isEmpty) {
      store.showMessage(
        'Penanganan belum selesai: isi tindak lanjut / serah terima.',
      );
      return;
    }

    if (_missingChecklist) {
      store.showMessage(
        'Selesaikan checklist atau pilih Tidak Relevan.',
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final Map<String, dynamic> reportFields =
          <String, dynamic>{
        for (final MapEntry<String, TextEditingController> entry
            in fields.entries)
          entry.key: entry.value.text.trim(),
      };

      final String handlingResult = <String>[
        if (fields['kaji']!.text.trim().isNotEmpty)
          'Hasil kaji cepat: ${fields['kaji']!.text.trim()}',
        if (fields['tindakan']!.text.trim().isNotEmpty)
          'Tindakan: ${fields['tindakan']!.text.trim()}',
        if (fields['warga']!.text.trim().isNotEmpty)
          'Jumlah warga ditangani: ${fields['warga']!.text.trim()}',
        if (fields['evak']!.text.trim().isNotEmpty)
          'Hasil evakuasi: ${fields['evak']!.text.trim()}',
      ].join('\n');

      final String remainingImpact = <String>[
        if (fields['warga']!.text.trim().isNotEmpty)
          'Warga ditangani: ${fields['warga']!.text.trim()}',
        if (fields['evak']!.text.trim().isNotEmpty)
          'Hasil evakuasi: ${fields['evak']!.text.trim()}',
      ].join('\n');

      final String recommendation = <String>[
        if (fields['kendala']!.text.trim().isNotEmpty)
          'Kendala: ${fields['kendala']!.text.trim()}',
        if (fields['lanjut']!.text.trim().isNotEmpty)
          'Tindak lanjut: ${fields['lanjut']!.text.trim()}',
      ].join('\n');

      final String handoverNote = <String>[
        if (fields['penerima']!.text.trim().isNotEmpty)
          'Pihak penerima: ${fields['penerima']!.text.trim()}',
        if (fields['serah']!.text.trim().isNotEmpty)
          'Catatan serah terima: ${fields['serah']!.text.trim()}',
        if (_handover && fields['lanjut']!.text.trim().isNotEmpty)
          'Tindak lanjut: ${fields['lanjut']!.text.trim()}',
      ].join('\n');

      final bool submitted = await store.submitFinalReport(
        taskNo: task.no,
        summary: fields['ringkas']!.text.trim(),
        finalCondition: fields['akhir']!.text.trim(),
        handlingResult: handlingResult,
        remainingImpact: remainingImpact,
        recommendation: recommendation,
        handoverNote: handoverNote,
        handover: _handover,
        checklist: checklist,
        reportData: <String, dynamic>{
          'fields': reportFields,
          'checklist': checklist,
        },
        photos: photos,
      );

      if (!mounted || !submitted) return;

      final TrcTask refreshedTask = store.task(task.no);
      task.report = refreshedTask.report;

      await store.removeDraft(draftKey);

      if (!mounted) return;

      setState(() {});
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!draftLoaded) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final Map<String, dynamic>? report = task.report;
    final String status =
        report?['status']?.toString() ?? TrcReportStatus.draft;
    final String? note = report?['note']?.toString();
    final List<String> states = TrcReportStatus.all;
    final bool showForm = _showForm;
    final String statusDescription = report?['handover'] == true
    ? 'Tugas belum dinyatakan selesai; menunggu tindak lanjut/serah terima.'
    : 'Penyelesaian tugas ditentukan setelah verifikasi sesuai mekanisme BPBD.';

    return TrcPage(
      title: 'Penyelesaian Tugas',
      subtitle: '${task.no} • Laporan akhir',
      onBack: () => Get.back<void>(),
      footer: showForm
          ? Row(
              children: <Widget>[
                Expanded(
                  child: TrcButton(
                    label: 'Simpan Draft',
                    variant: TrcButtonVariant.ghost,
                    onPressed: isSubmitting ? null : _saveDraft,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TrcButton(
                    label: isSubmitting
                        ? 'Mengirim...'
                        : status == TrcReportStatus.revision
                            ? 'Kirim Revisi'
                            : _handover
                                ? 'Ajukan Serah Terima'
                                : 'Ajukan Penyelesaian',
                    icon: Icons.send_rounded,
                    variant: TrcButtonVariant.orange,
                    onPressed: isSubmitting ? null : _submit,
                  ),
                ),
              ],
            )
          : null,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: states.map((String item) {
              return Padding(
                padding: const EdgeInsets.only(right: 5),
                child: TrcStatusPill(
                  label: item,
                  tone: item == status ? 'navy' : 'gray',
                ),
              );
            }).toList(),
          ),
        ),
        if (status == TrcReportStatus.revision && note != null)
          TrcNotice(
            tone: 'amber',
            child: Text('Catatan verifikator: $note'),
          ),
        if (!showForm && report != null) ...<Widget>[
          TrcNotice(
            tone: status == TrcReportStatus.accepted
                ? 'green'
                : 'navy',
            child: Text(
              'Status laporan: $status. $statusDescription',
            ),
          ),
          _assignmentInfo(store, task),
          TrcFormSection(
            number: 2,
            title: 'Ringkasan terkirim',
            children: <Widget>[
              Text(
                report['summary']?.toString() ?? '-',
                style: trcText(
                  size: 12.5,
                  color: TrcPalette.navy,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ] else ...<Widget>[
          _assignmentInfo(store, task),
          TrcFormSection(
            number: 2,
            title: 'Hasil penanganan',
            children: <Widget>[
              TrcFormField(
                label: 'Ringkasan kegiatan *',
                controller: fields['ringkas']!,
                maxLines: 3,
              ),
              TrcFormField(
                label: 'Hasil kaji cepat',
                controller: fields['kaji']!,
                maxLines: 2,
              ),
              TrcFormField(
                label: 'Tindakan yang dilakukan',
                controller: fields['tindakan']!,
                maxLines: 2,
              ),
              TrcFormField(
                label: 'Jumlah warga ditangani',
                controller: fields['warga']!,
              ),
              TrcFormField(
                label: 'Hasil evakuasi',
                controller: fields['evak']!,
              ),
              TrcFormField(
                label: 'Kondisi akhir',
                controller: fields['akhir']!,
              ),
              TrcFormField(
                label: 'Kendala yang dihadapi',
                controller: fields['kendala']!,
                maxLines: 2,
              ),
              TrcFormField(
                label: 'Tindak lanjut yang diperlukan${_handover ? ' *' : ''}',
                controller: fields['lanjut']!,
                maxLines: 2,
              ),
            ],
          ),
          TrcFormSection(
            number: 3,
            title: 'Logistik dan peralatan',
            children: <Widget>[
              TrcFormField(
                label: 'Barang diterima',
                controller: fields['terima']!,
                hint: 'Hanya barang yang benar-benar diterima.',
              ),
              TrcFormField(
                label: 'Barang digunakan',
                controller: fields['guna']!,
              ),
              TrcFormField(
                label: 'Barang dikembalikan',
                controller: fields['kembali']!,
              ),
              TrcFormField(
                label: 'Barang belum dikembalikan',
                controller: fields['belum']!,
              ),
              TrcFormField(
                label: 'Catatan kondisi peralatan',
                controller: fields['kondAlat']!,
                maxLines: 2,
              ),
            ],
          ),
          TrcFormSection(
            number: 4,
            title: 'Dokumentasi',
            children: <Widget>[
              TrcPhotoPicker(
                photos: photos,
                onChanged: (List<Map<String, dynamic>> value) {
                  setState(() => photos = value);
                },
              ),
            ],
          ),
          TrcFormSection(
            number: 5,
            title: 'Serah terima',
            children: <Widget>[
              TrcFormField(
                label: 'Pihak penerima laporan',
                controller: fields['penerima']!,
              ),
              TrcFormField(
                label: 'Catatan serah terima',
                controller: fields['serah']!,
                maxLines: 2,
              ),
            ],
          ),
          TrcFormSection(
            number: 6,
            title: 'Checklist',
            children: <Widget>[
              ...checks.asMap().entries.map(
                (MapEntry<int, String> entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            entry.value,
                            style: trcText(
                              size: 11.5,
                              weight: FontWeight.w700,
                              color: TrcPalette.navy,
                            ),
                          ),
                        ),
                        TrcSegmented(
                          value: checklist[entry.key],
                          options: const <(String, String)>[
                            ('ya', 'Ya'),
                            ('belum', 'Belum'),
                            ('tr', 'Tidak relevan'),
                          ],
                          onChanged: (String value) {
                            setState(() {
                              checklist[entry.key] = value;
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          if (_handover)
            const TrcNotice(
              tone: 'amber',
              child: Text(
                'Penanganan belum selesai. Tugas tidak akan ditandai selesai; '
                'laporan diajukan sebagai serah terima / tindak lanjut.',
              ),
            ),
        ],
      ],
    );
  }

  Widget _assignmentInfo(TrcStore store, TrcTask task) {
    final List<String> memberNames = task.members
        .map(
          (Map<String, dynamic> member) =>
              member['name']?.toString().trim() ?? '',
        )
        .where((String name) => name.isNotEmpty)
        .toList();

    final String teamValue = memberNames.isEmpty
        ? 'Data anggota belum tersedia'
        : memberNames.join(', ');

    final String assignmentNumber =
        task.assignmentNo.trim().isEmpty ? '-' : task.assignmentNo;

    final Map<String, dynamic>? report = task.report;

    final String startedAt =
        report?['started_at']?.toString() ?? '';

    final String verifiedAt =
        report?['verified_at']?.toString() ?? '';

    return TrcFormSection(
      number: 1,
      title: 'Informasi penugasan',
      children: <Widget>[
        TrcKeyValue(
          label: 'Nomor laporan',
          value: task.no,
        ),
        TrcKeyValue(
          label: 'Nomor tugas',
          value: assignmentNumber,
        ),
        TrcKeyValue(
          label: 'Jenis kejadian',
          value: task.type,
        ),
        TrcKeyValue(
          label: 'Lokasi',
          value: '${task.village}, ${task.district}',
        ),
        TrcKeyValue(
          label: 'Anggota regu',
          value: teamValue,
        ),
        TrcKeyValue(
          label: 'Mulai pengisian laporan akhir',
          value: startedAt.isEmpty
              ? '-'
              : store.formatDateTime(startedAt),
        ),
        TrcKeyValue(
          label: 'Selesai dan diverifikasi',
          value: verifiedAt.isEmpty
              ? '-'
              : store.formatDateTime(verifiedAt),
        ),
      ],
    );
  }
}
