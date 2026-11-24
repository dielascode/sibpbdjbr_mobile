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

  static const List<String> actionOptions = <String>['Asesmen', 'Evakuasi', 'Pengamanan', 'Pertolongan', 'Koordinasi', 'Lainnya'];
  static const List<String> needOptions = <String>['Tambahan personel', 'Logistik', 'Kendaraan', 'Peralatan', 'Kendala akses', 'Kendala komunikasi', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    store = Get.find<TrcStore>();
    task = store.task(_currentTaskNo());
    final Map<String, dynamic> saved = store.readDraft('upd-${task.no}');
    fields = <String, TextEditingController>{
      'situasi': TextEditingController(text: saved['situasi']?.toString() ?? ''),
      'perkembangan': TextEditingController(text: saved['perkembangan']?.toString() ?? ''),
      'lingkungan': TextEditingController(text: saved['lingkungan']?.toString() ?? ''),
      'cuaca': TextEditingController(text: saved['cuaca']?.toString() ?? task.initialCondition['weather']?.toString() ?? ''),
      'akses': TextEditingController(text: saved['akses']?.toString() ?? ''),
      'tindakanDetail': TextEditingController(text: saved['tindakanDetail']?.toString() ?? ''),
      'korban': TextEditingController(text: saved['korban']?.toString() ?? ''),
      'pengungsi': TextEditingController(text: saved['pengungsi']?.toString() ?? ''),
      'terdampak': TextEditingController(text: saved['terdampak']?.toString() ?? ''),
      'kerusakan': TextEditingController(text: saved['kerusakan']?.toString() ?? ''),
      'fasum': TextEditingController(text: saved['fasum']?.toString() ?? ''),
      'butuhDetail': TextEditingController(text: saved['butuhDetail']?.toString() ?? ''),
      'catatan': TextEditingController(text: saved['catatan']?.toString() ?? ''),
    };
    actions = List<String>.from(saved['actions'] as List? ?? <String>[]);
    needs = List<String>.from(saved['needs'] as List? ?? <String>[]);
    photos = (saved['photos'] as List? ?? <dynamic>[]).whereType<Map>().map((Map e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  void dispose() {
    for (final TextEditingController controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _saveDraft() {
    store.saveDraft('upd-${task.no}', <String, dynamic>{
      for (final MapEntry<String, TextEditingController> e in fields.entries) e.key: e.value.text,
      'actions': actions,
      'needs': needs,
      'photos': photos,
    });
    store.showMessage('Draft disimpan di perangkat.');
  }

  void _submit() {
    final String summary = fields['situasi']!.text.trim();
    if (summary.isEmpty) {
      store.showMessage('Isi situasi lapangan terlebih dahulu.');
      return;
    }
    final String outboxId = store.send('Update lapangan ${task.no}', task.no);
    store.addUpdate(task.no, <String, dynamic>{
      'id': outboxId,
      'at': DateTime.now().toIso8601String(),
      'by': trcOperatorName,
      'summary': summary,
      'outbox': outboxId,
      'photos': photos.length,
      'attachments': photos,
      'details': <String, dynamic>{for (final MapEntry<String, TextEditingController> e in fields.entries) e.key: e.value.text, 'actions': actions, 'needs': needs},
    });
    store.removeDraft('upd-${task.no}');
    store.showMessage(store.online.value ? 'Update masuk antrean pengiriman prototipe.' : 'Offline: update disimpan, menunggu sinkronisasi.');
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) => TrcPage(
        title: 'Laporan Situasi / Update Lapangan',
        subtitle: task.no,
        onBack: () => Get.back<void>(),
        footer: Row(children: <Widget>[
          Expanded(child: TrcButton(label: 'Simpan Draft', variant: TrcButtonVariant.ghost, onPressed: _saveDraft)),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: TrcButton(label: 'Kirim ke Pusdalops', icon: Icons.send_rounded, variant: TrcButtonVariant.orange, onPressed: _submit)),
        ]),
        children: <Widget>[
          Obx(() => TrcNotice(tone: store.online.value ? 'green' : 'amber', child: Text(store.online.value ? 'Online: update masuk antrean pengiriman prototipe. Status sinkronisasi yang terlihat merupakan simulasi lokal sampai API BPBD dihubungkan.' : 'Offline: update masuk antrean lokal dan tidak dianggap diterima server sampai tersinkronisasi.'))),
          TrcFormSection(number: 1, title: 'Informasi umum', children: <Widget>[
            TrcKeyValue(label: 'Nomor laporan', value: task.no),
            TrcKeyValue(label: 'Nomor penugasan', value: task.assignmentNo),
            TrcKeyValue(label: 'Jenis kejadian', value: task.type),
            TrcKeyValue(label: 'Lokasi', value: '${task.village}, ${task.district}'),
            TrcKeyValue(label: 'Waktu update', value: store.formatDateTime(DateTime.now().toIso8601String())),
            const TrcKeyValue(label: 'Petugas pelapor', value: trcOperatorName),
          ]),
          TrcFormSection(number: 2, title: 'Kondisi terkini', children: <Widget>[
            TrcFormField(label: 'Situasi lapangan *', controller: fields['situasi']!, hint: 'Gambaran situasi saat ini', maxLines: 3),
            TrcFormField(label: 'Perkembangan kejadian', controller: fields['perkembangan']!, maxLines: 2),
            TrcFormField(label: 'Kondisi lingkungan', controller: fields['lingkungan']!),
            TrcFormField(label: 'Kondisi cuaca', controller: fields['cuaca']!),
            TrcFormField(label: 'Kondisi akses', controller: fields['akses']!),
          ]),
          TrcFormSection(number: 3, title: 'Tindakan yang dilakukan', children: <Widget>[
            TrcChoiceChips(options: actionOptions, selected: actions, onChanged: (List<String> value) => setState(() => actions = value), multi: true),
            TrcFormField(label: 'Rincian tindakan', controller: fields['tindakanDetail']!, maxLines: 2),
          ]),
          TrcFormSection(number: 4, title: 'Perkembangan dampak', children: <Widget>[
            TrcFormField(label: 'Korban', controller: fields['korban']!, hint: 'mis. meninggal 0, luka 2, hilang 0'),
            TrcFormField(label: 'Pengungsi', controller: fields['pengungsi']!),
            TrcFormField(label: 'Masyarakat terdampak', controller: fields['terdampak']!),
            TrcFormField(label: 'Kerusakan', controller: fields['kerusakan']!),
            TrcFormField(label: 'Fasilitas terdampak', controller: fields['fasum']!),
          ]),
          TrcFormSection(number: 5, title: 'Kebutuhan dan kendala', children: <Widget>[
            TrcChoiceChips(options: needOptions, selected: needs, onChanged: (List<String> value) => setState(() => needs = value), multi: true),
            TrcFormField(label: 'Rincian', controller: fields['butuhDetail']!, maxLines: 2),
            Text('Untuk pengajuan resmi gunakan menu Ajukan Kebutuhan.', style: trcText(size: 10.5, color: TrcPalette.muted)),
          ]),
          TrcFormSection(number: 6, title: 'Dokumentasi', children: <Widget>[
            TrcPhotoPicker(photos: photos, gpsText: store.currentPosition.value == null ? null : '${store.currentPosition.value!.latitude.toStringAsFixed(5)}, ${store.currentPosition.value!.longitude.toStringAsFixed(5)}', onChanged: (List<Map<String, dynamic>> value) => setState(() => photos = value)),
          ]),
          TrcFormSection(number: 7, title: 'Catatan untuk Pusdalops', children: <Widget>[
            TrcFormField(label: 'Informasi yang perlu segera diketahui', controller: fields['catatan']!, maxLines: 3),
          ]),
        ],
      );
}

class TrcRequestScreen extends StatefulWidget {
  const TrcRequestScreen({super.key});
  @override
  State<TrcRequestScreen> createState() => _TrcRequestScreenState();
}

class _TrcRequestScreenState extends State<TrcRequestScreen> {
  late final TrcStore store;
  late final TrcTask task;
  final List<String> categories = <String>['Logistik', 'Peralatan', 'Kendaraan', 'Personel', 'Komunikasi', 'Lainnya'];
  final List<String> units = <String>['unit', 'buah', 'set', 'paket', 'orang', 'liter', 'lembar'];
  final TextEditingController name = TextEditingController();
  final TextEditingController quantity = TextEditingController();
  final TextEditingController reason = TextEditingController();
  final TextEditingController location = TextEditingController();
  final TextEditingController when = TextEditingController();
  final TextEditingController note = TextEditingController();
  String category = 'Peralatan';
  String unit = 'unit';
  String priority = 'Tinggi';
  List<Map<String, dynamic>> photos = <Map<String, dynamic>>[];
  TrcNeed? created;

  @override
  void initState() {
    super.initState();
    store = Get.find<TrcStore>();
    task = store.task(_currentTaskNo());
    location.text = '${task.village}, ${task.district}';
  }

  @override
  void dispose() {
    name.dispose(); quantity.dispose(); reason.dispose(); location.dispose(); when.dispose(); note.dispose();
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

  void submit() {
    final int? amount = int.tryParse(quantity.text.trim());
    if (name.text.trim().isEmpty || amount == null || amount <= 0 || reason.text.trim().isEmpty) {
      store.showMessage('Nama, jumlah, dan alasan kebutuhan wajib diisi dengan benar.');
      return;
    }
    final String now = DateTime.now().toIso8601String();
    final TrcNeed need = TrcNeed(
      id: 'n-${DateTime.now().microsecondsSinceEpoch}', category: category, name: name.text.trim(), quantity: amount, unit: unit,
      reason: reason.text.trim(), priority: priority, status: TrcNeedStatus.submitted,
      followUp: 'Menunggu proses tindak lanjut. Belum ada alokasi barang.',
      note: note.text.trim().isEmpty ? null : note.text.trim(),
      location: location.text.trim().isEmpty ? null : location.text.trim(),
      neededAt: when.text.trim().isEmpty ? null : when.text.trim(),
      attachments: photos,
      logs: <Map<String, dynamic>>[<String, dynamic>{'status': TrcNeedStatus.submitted, 'at': now, 'note': 'Diajukan oleh $trcOperatorName'}],
    );
    store.addNeed(task.no, need);
    store.send('Pengajuan kebutuhan: ${need.name}', task.no);
    setState(() => created = need);
  }

  @override
  Widget build(BuildContext context) {
    if (created != null) {
      return TrcPage(title: 'Pengajuan Terkirim', subtitle: task.no, onBack: () => Get.back<void>(), footer: TrcButton(label: 'Kembali ke Kebutuhan Tim', onPressed: () => Get.back<void>()), children: <Widget>[
        Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFFEAF8F1), borderRadius: BorderRadius.circular(17)), child: Column(children: <Widget>[
          Container(width: 48, height: 48, decoration: const BoxDecoration(color: TrcPalette.green, shape: BoxShape.circle), child: const Icon(Icons.check_rounded, color: Colors.white)),
          const SizedBox(height: 10), Text('Menunggu proses tindak lanjut', style: trcText(size: 15, weight: FontWeight.w900, color: TrcPalette.navy)),
          const SizedBox(height: 5), Text('Pengajuan belum berarti barang disetujui atau diberikan. Stok tidak berubah.', textAlign: TextAlign.center, style: trcText(size: 11.5, color: TrcPalette.muted, height: 1.4)),
        ])),
        const TrcSectionTitle('Riwayat status'),
        TrcCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('${created!.name} • ${created!.quantity} ${created!.unit}', style: trcText(size: 13, weight: FontWeight.w900, color: TrcPalette.navy)),
          const SizedBox(height: 8), TrcStatusPill(label: created!.status, tone: trcNeedTone(created!.status)),
          const SizedBox(height: 8),
          TrcKeyValue(label: 'Kategori', value: created!.category),
          TrcKeyValue(label: 'Prioritas', value: created!.priority),
          TrcKeyValue(label: 'Alasan', value: created!.reason),
          TrcKeyValue(label: 'Lokasi penggunaan', value: created!.location),
          TrcKeyValue(label: 'Waktu kebutuhan', value: created!.neededAt),
          TrcKeyValue(label: 'Dokumentasi', value: '${created!.attachments.length} foto'),
          ...created!.logs.map((Map<String, dynamic> log) => Padding(padding: const EdgeInsets.only(top: 7), child: Text('• ${log['status']} — ${store.formatDateTime(log['at']?.toString())} ${log['note'] ?? ''}', style: trcText(size: 10.5, color: TrcPalette.muted)))),
        ])),
      ]);
    }

    return TrcPage(title: 'Ajukan Kebutuhan', subtitle: '${task.no} • ${task.type}', onBack: () => Get.back<void>(), footer: TrcButton(label: 'Kirim Pengajuan', icon: Icons.send_rounded, variant: TrcButtonVariant.orange, onPressed: submit), children: <Widget>[
      const TrcNotice(tone: 'navy', child: Text('Pengajuan diproses bagian Logistik. Tim Lapangan tidak dapat menyetujui atau mengubah stok. Pengajuan ini belum berarti barang sudah dialokasikan.')),
      TrcFormSection(number: 1, title: 'Informasi kebutuhan', children: <Widget>[
        TrcChoiceChips(label: 'Jenis kebutuhan', options: categories, selected: <String>[category], onChanged: (List<String> v) => setState(() => category = v.first)),
        TrcFormField(label: 'Nama barang / peralatan *', controller: name, hint: 'mis. Tenda pengungsian'),
        Row(children: <Widget>[
          Expanded(child: TrcFormField(label: 'Jumlah *', controller: quantity, keyboardType: TextInputType.number)),
          const SizedBox(width: 9), Expanded(child: TrcSelectField(label: 'Satuan', value: unit, options: units, onChanged: (String v) => setState(() => unit = v))),
        ]),
        TrcSelectField(label: 'Prioritas kebutuhan', value: priority, options: const <String>['Tinggi', 'Sedang', 'Rendah'], onChanged: (String v) => setState(() => priority = v)),
        TrcFormField(label: 'Alasan kebutuhan *', controller: reason, maxLines: 3),
        TrcFormField(label: 'Lokasi penggunaan', controller: location),
        TrcFormField(label: 'Waktu kebutuhan', controller: when, hint: 'Pilih tanggal dan waktu kebutuhan', readOnly: true, onTap: _pickNeededAt, suffixIcon: const Icon(Icons.calendar_month_outlined, color: TrcPalette.muted)),
        TrcFormField(label: 'Catatan tambahan', controller: note, maxLines: 2),
      ]),
      TrcFormSection(number: 2, title: 'Dokumentasi (opsional)', children: <Widget>[
        TrcPhotoPicker(photos: photos, gpsText: store.currentPosition.value == null ? null : '${store.currentPosition.value!.latitude.toStringAsFixed(5)}, ${store.currentPosition.value!.longitude.toStringAsFixed(5)}', onChanged: (List<Map<String, dynamic>> value) => setState(() => photos = value)),
      ]),
    ]);
  }
}

class TrcFinalReportScreen extends StatefulWidget {
  const TrcFinalReportScreen({super.key});
  @override
  State<TrcFinalReportScreen> createState() => _TrcFinalReportScreenState();
}

class _TrcFinalReportScreenState extends State<TrcFinalReportScreen> {
  late final TrcStore store;
  late final TrcTask task;
  late final Map<String, TextEditingController> fields;
  List<String> checklist = <String>['ya', 'ya', 'ya', 'ya', 'tr'];
  List<Map<String, dynamic>> photos = <Map<String, dynamic>>[];
  static const List<String> checks = <String>['Penanganan selesai', 'Dokumentasi tersedia', 'Peralatan sudah diperiksa', 'Informasi sudah disampaikan kepada Pusdalops', 'Serah terima sudah dilakukan'];
  late final String draftKey;

  @override
  void initState() {
    super.initState();
    store = Get.find<TrcStore>();
    task = store.task(_currentTaskNo());
    draftKey = 'final-${task.no}';
    final Map<String, dynamic> saved = store.readDraft(draftKey);
    fields = <String, TextEditingController>{
      for (final String key in <String>['ringkas', 'kaji', 'tindakan', 'warga', 'evak', 'akhir', 'kendala', 'lanjut', 'terima', 'guna', 'kembali', 'belum', 'kondAlat', 'penerima', 'serah'])
        key: TextEditingController(text: saved[key]?.toString() ?? ''),
    };
    checklist = List<String>.from(saved['checklist'] as List? ?? checklist);
    photos = (saved['photos'] as List? ?? <dynamic>[]).whereType<Map>().map((Map e) => Map<String, dynamic>.from(e)).toList();
    final Map<String, dynamic>? report = task.report;
    if (report != null && fields['ringkas']!.text.isEmpty) fields['ringkas']!.text = report['summary']?.toString() ?? '';
  }

  @override
  void dispose() {
    for (final TextEditingController controller in fields.values) { controller.dispose(); }
    super.dispose();
  }

  bool get _handover => checklist.isNotEmpty && checklist[0] == 'belum';
  bool get _missingChecklist => checklist.asMap().entries.any((MapEntry<int, String> e) => e.value == 'belum' && e.key > 0 && e.key < 4);
  bool get _showForm => task.report == null || task.report!['status'] == TrcReportStatus.draft || task.report!['status'] == TrcReportStatus.revision;

  void _saveDraft() {
    store.saveDraft(draftKey, <String, dynamic>{for (final MapEntry<String, TextEditingController> e in fields.entries) e.key: e.value.text, 'checklist': checklist, 'photos': photos});
    if (task.report == null) store.setReport(task.no, <String, dynamic>{'status': TrcReportStatus.draft, 'at': DateTime.now().toIso8601String()});
    store.showMessage('Draft laporan disimpan.');
  }

  Future<void> _submit() async {
    if (fields['ringkas']!.text.trim().isEmpty) { store.showMessage('Ringkasan kegiatan wajib diisi.'); return; }
    if (_handover && fields['lanjut']!.text.trim().isEmpty) { store.showMessage('Penanganan belum selesai: isi tindak lanjut / serah terima.'); return; }
    if (_missingChecklist) { store.showMessage('Selesaikan checklist atau pilih Tidak Relevan.'); return; }
    final Map<String, dynamic>? previous = task.report;
    store.setReport(task.no, <String, dynamic>{
      ...?previous,
      'status': TrcReportStatus.waiting,
      'handover': _handover,
      'summary': fields['ringkas']!.text.trim(),
      'fields': <String, dynamic>{for (final MapEntry<String, TextEditingController> e in fields.entries) e.key: e.value.text},
      'checklist': checklist,
      'photos': photos,
      'revision': (previous?['revision'] as int? ?? 0) + ((previous?['status'] == TrcReportStatus.revision) ? 1 : 0),
      'at': DateTime.now().toIso8601String(),
    });
    store.removeDraft(draftKey);
    if (task.state < 4) await store.advance(task.no, 4);
    if (task.state < 5) await store.advance(task.no, 5);
    store.showMessage('Laporan akhir dikirim. Menunggu verifikasi.');
    setState(() {});
  }

  void _simulate(String status) {
    store.simulateReportStatus(task.no, status);
    store.showMessage('Simulasi status laporan: $status.');
    setState(() {});
    if (status == TrcReportStatus.completed) Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? report = task.report;
    final String status = report?['status']?.toString() ?? TrcReportStatus.draft;
    final String? note = report?['note']?.toString();
    final List<String> states = TrcReportStatus.all;
    final bool showForm = _showForm;
    return TrcPage(
      title: 'Penyelesaian Tugas', subtitle: '${task.no} • Laporan akhir', onBack: () => Get.back<void>(),
      footer: showForm ? Row(children: <Widget>[
        Expanded(child: TrcButton(label: 'Simpan Draft', variant: TrcButtonVariant.ghost, onPressed: _saveDraft)),
        const SizedBox(width: 8),
        Expanded(flex: 2, child: TrcButton(label: status == TrcReportStatus.revision ? 'Kirim Revisi' : _handover ? 'Ajukan Serah Terima' : 'Ajukan Penyelesaian', icon: Icons.send_rounded, variant: TrcButtonVariant.orange, onPressed: _submit)),
      ]) : null,
      children: <Widget>[
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: states.map((String item) => Padding(padding: const EdgeInsets.only(right: 5), child: TrcStatusPill(label: item, tone: item == status ? 'navy' : 'gray'))).toList())),
        if (status == TrcReportStatus.revision && note != null) TrcNotice(tone: 'amber', child: Text('Catatan verifikator: $note')),
        if (!showForm && report != null) ...<Widget>[
          TrcNotice(tone: status == TrcReportStatus.accepted ? 'green' : 'navy', child: Text('Status laporan: $status. ${report['handover'] == true ? 'Tugas belum dinyatakan selesai; menunggu tindak lanjut/serah terima.' : 'Penyelesaian tugas ditentukan setelah verifikasi sesuai mekanisme BPBD.'}')),
          _assignmentInfo(store, task),
          TrcFormSection(number: 2, title: 'Ringkasan terkirim', children: <Widget>[Text(report['summary']?.toString() ?? '-', style: trcText(size: 12.5, color: TrcPalette.navy, height: 1.5))]),
          TrcNotice(tone: 'amber', child: const Text('SIMULASI PROTOTIPE — kontrol berikut hanya untuk menguji respons pihak verifikator. Bukan fitur persetujuan milik Tim Lapangan dan belum terhubung ke sistem BPBD.')),
          TrcButton(label: TrcReportStatus.revision, variant: TrcButtonVariant.ghost, onPressed: () => _simulate(TrcReportStatus.revision)),
          const SizedBox(height: 8),
          TrcButton(label: TrcReportStatus.accepted, variant: TrcButtonVariant.ghost, onPressed: () => _simulate(TrcReportStatus.accepted)),
          if (report['handover'] != true) ...<Widget>[const SizedBox(height: 8), TrcButton(label: TrcReportStatus.completed, variant: TrcButtonVariant.orange, onPressed: () => _simulate(TrcReportStatus.completed))],
        ] else ...<Widget>[
          _assignmentInfo(store, task),
          TrcFormSection(number: 2, title: 'Hasil penanganan', children: <Widget>[
            TrcFormField(label: 'Ringkasan kegiatan *', controller: fields['ringkas']!, maxLines: 3),
            TrcFormField(label: 'Hasil kaji cepat', controller: fields['kaji']!, maxLines: 2),
            TrcFormField(label: 'Tindakan yang dilakukan', controller: fields['tindakan']!, maxLines: 2),
            TrcFormField(label: 'Jumlah warga ditangani', controller: fields['warga']!),
            TrcFormField(label: 'Hasil evakuasi', controller: fields['evak']!),
            TrcFormField(label: 'Kondisi akhir', controller: fields['akhir']!),
            TrcFormField(label: 'Kendala yang dihadapi', controller: fields['kendala']!, maxLines: 2),
            TrcFormField(label: 'Tindak lanjut yang diperlukan${_handover ? ' *' : ''}', controller: fields['lanjut']!, maxLines: 2),
          ]),
          TrcFormSection(number: 3, title: 'Logistik dan peralatan', children: <Widget>[
            TrcFormField(label: 'Barang diterima', controller: fields['terima']!, hint: 'Hanya barang yang benar-benar diterima.'),
            TrcFormField(label: 'Barang digunakan', controller: fields['guna']!),
            TrcFormField(label: 'Barang dikembalikan', controller: fields['kembali']!),
            TrcFormField(label: 'Barang belum dikembalikan', controller: fields['belum']!),
            TrcFormField(label: 'Catatan kondisi peralatan', controller: fields['kondAlat']!, maxLines: 2),
          ]),
          TrcFormSection(number: 4, title: 'Dokumentasi', children: <Widget>[TrcPhotoPicker(photos: photos, onChanged: (List<Map<String, dynamic>> value) => setState(() => photos = value))]),
          TrcFormSection(number: 5, title: 'Serah terima', children: <Widget>[
            TrcFormField(label: 'Pihak penerima laporan', controller: fields['penerima']!),
            TrcFormField(label: 'Catatan serah terima', controller: fields['serah']!, maxLines: 2),
          ]),
          TrcFormSection(number: 6, title: 'Checklist', children: <Widget>[
            ...checks.asMap().entries.map((MapEntry<int, String> entry) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(entry.value, style: trcText(size: 11.5, weight: FontWeight.w700, color: TrcPalette.navy))),
              TrcSegmented(value: checklist[entry.key], options: const <(String, String)>[('ya', 'Ya'), ('belum', 'Belum'), ('tr', 'Tidak relevan')], onChanged: (String value) => setState(() => checklist[entry.key] = value)),
            ]))),
          ]),
          if (_handover) const TrcNotice(tone: 'amber', child: Text('Penanganan belum selesai. Tugas tidak akan ditandai selesai; laporan diajukan sebagai serah terima / tindak lanjut.')),
        ],
      ],
    );
  }

  Widget _assignmentInfo(TrcStore store, TrcTask task) => TrcFormSection(number: 1, title: 'Informasi penugasan', children: <Widget>[
        TrcKeyValue(label: 'Nomor laporan', value: task.no),
        TrcKeyValue(label: 'Nomor tugas', value: task.assignmentNo),
        TrcKeyValue(label: 'Jenis kejadian', value: task.type),
        TrcKeyValue(label: 'Lokasi', value: '${task.village}, ${task.district}'),
        const TrcKeyValue(label: 'Regu bertugas', value: 'Regu Alpha'),
        TrcKeyValue(label: 'Mulai', value: task.logs.isNotEmpty ? store.formatDateTime(task.logs.first['at']?.toString()) : null),
        TrcKeyValue(label: 'Selesai', value: store.formatDateTime(DateTime.now().toIso8601String())),
      ]);
}
