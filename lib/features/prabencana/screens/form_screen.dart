import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/prabencana_auth_controller.dart';
import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class _MasterOption {
  final int id;
  final String label;
  const _MasterOption(this.id, this.label);
}

class PrabencanaFormScreen extends StatefulWidget {
  final String program;
  final int? refId;

  const PrabencanaFormScreen({super.key, required this.program, this.refId});

  @override
  State<PrabencanaFormScreen> createState() => _PrabencanaFormScreenState();
}

class _PrabencanaFormScreenState extends State<PrabencanaFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Map<String, String?> _selections = <String, String?>{};
  final ImagePicker _imagePicker = ImagePicker();

  int? _masterId;
  DateTime? _date;
  String? _selectedFilePath;
  String _selectedFileName = '';

  PrabencanaDataController get _dataController =>
      Get.find<PrabencanaDataController>();
  PrabencanaAuthController get _authController =>
      Get.find<PrabencanaAuthController>();

  @override
  void initState() {
    super.initState();
    for (final key in <String>[
      'name',
      'location',
      'participants',
      'volunteers',
      'desc',
      'result',
      'siswa',
      'guru',
      'tendik',
      'video',
    ]) {
      _controllers[key] = TextEditingController();
    }
    _masterId = widget.refId;
    _selections['status'] = PrabencanaStatus.scheduled;

    if (!_dataController.hasLoaded) {
      _dataController.loadAll().then((_) {
        if (mounted && _masterId != null) _prefillFromMaster(_masterId!);
      });
    } else if (_masterId != null) {
      _prefillFromMaster(_masterId!);
    }
  }

  void _prefillFromMaster(int id) {
    switch (widget.program) {
      case PrabencanaProgram.spab:
        final s = _dataController.spabs.firstWhereOrNull((e) => e.id == id);
        if (s != null) {
          _controllers['desc']!.text = s.description == '-'
              ? ''
              : s.description;
          _controllers['video']!.text = s.youtubeUrl ?? '';
          if (s.participants != null) {
            _controllers['siswa']!.text = s.participants!.siswa.toString();
            _controllers['guru']!.text = s.participants!.guru.toString();
            _controllers['tendik']!.text = s.participants!.tendik.toString();
          }
          if (s.implementationDate != null) {
            _date = DateTime.tryParse(s.implementationDate!);
          }
        }
        break;
      case PrabencanaProgram.kencana:
        final k = _dataController.kencanas.firstWhereOrNull((e) => e.id == id);
        if (k != null) {
          _controllers['name']!.text = k.activityName;
          _controllers['desc']!.text = k.description;
          _controllers['location']!.text =
              k.location ?? 'Kec. ${k.subdistrict}';
          if (PrabencanaStatus.all.contains(k.status)) {
            _selections['status'] = k.status;
          }
        }
        break;
      case PrabencanaProgram.pestana:
        final p = _dataController.pestanas.firstWhereOrNull((e) => e.id == id);
        if (p != null) {
          _controllers['location']!.text = p.address;
          _controllers['desc']!.text = p.description;
        }
        break;
      case PrabencanaProgram.destana:
        final d = _dataController.destanas.firstWhereOrNull((e) => e.id == id);
        if (d != null) {
          _controllers['location']!.text =
              '${d.village}, Kec. ${d.subdistrict}';
        }
        break;
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<_MasterOption> get _masters {
    switch (widget.program) {
      case PrabencanaProgram.destana:
        return _dataController.destanas
            .map(
              (d) =>
                  _MasterOption(d.id, '${d.village} • Kec. ${d.subdistrict}'),
            )
            .toList();
      case PrabencanaProgram.kencana:
        return _dataController.kencanas
            .map(
              (k) => _MasterOption(
                k.id,
                'Kec. ${k.subdistrict} • ${k.activityName}',
              ),
            )
            .toList();
      case PrabencanaProgram.pestana:
        return _dataController.pestanas
            .map((p) => _MasterOption(p.id, p.name))
            .toList();
      default:
        return _dataController.spabs
            .map((s) => _MasterOption(s.id, s.name))
            .toList();
    }
  }

  String get _masterLabel {
    switch (widget.program) {
      case PrabencanaProgram.destana:
        return 'Destana terdaftar';
      case PrabencanaProgram.kencana:
        return 'Data Kencana / kecamatan';
      case PrabencanaProgram.pestana:
        return 'Pesantren terdaftar';
      default:
        return 'Sekolah / satuan pendidikan SPAB';
    }
  }

  List<String> get _hazards {
    if (widget.program != PrabencanaProgram.destana || _masterId == null) {
      return <String>[];
    }
    final values = _dataController.destanas.where((d) => d.id == _masterId);
    return values.isEmpty
        ? <String>[]
        : values.first.hazards.map((h) => h.type).toList();
  }

  bool get _supportsServerFileUpload =>
      widget.program == PrabencanaProgram.destana ||
      widget.program == PrabencanaProgram.spab;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final masters = _masters;
      final busy = _dataController.isSubmitting.value;

      return PrabencanaPage(
        children: <Widget>[
          const PrabencanaTopBar(
            title: 'Input Data Operasional',
            subtitle: 'Pencatatan aktivitas program Prabencana',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8EEF7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          PrabencanaProgram.icon(widget.program),
                          color: prabencanaNavy,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                widget.program,
                                style: const TextStyle(
                                  color: prabencanaNavy,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                PrabencanaProgram.fullName(widget.program),
                                style: const TextStyle(
                                  color: prabencanaMuted,
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _sectionTitle('Data Program'),
                  _fieldLabel(_masterLabel, requiredField: true),
                  DropdownButtonFormField<int>(
                    value: masters.any((m) => m.id == _masterId)
                        ? _masterId
                        : null,
                    isExpanded: true,
                    decoration: _decoration(),
                    hint: Text(
                      _dataController.isLoading.value
                          ? 'Memuat data dari server...'
                          : '-- Pilih data terdaftar --',
                      style: const TextStyle(
                        color: Color(0xFFA0AEC0),
                        fontSize: 11,
                      ),
                    ),
                    items: masters
                        .map(
                          (m) => DropdownMenuItem<int>(
                            value: m.id,
                            child: Text(
                              m.label,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        )
                        .toList(),
                    validator: (value) =>
                        value == null ? 'Data program wajib dipilih' : null,
                    onChanged: (value) {
                      setState(() {
                        _masterId = value;
                        _selections.remove('hazard');
                      });
                      if (value != null) _prefillFromMaster(value);
                    },
                  ),
                  const SizedBox(height: 17),
                  _sectionTitle('Kegiatan'),
                  _fieldLabel('Tanggal kegiatan', requiredField: true),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: _decoration(),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.calendar_month_outlined,
                            size: 17,
                            color: prabencanaMuted,
                          ),
                          const SizedBox(width: 9),
                          Text(
                            _date == null
                                ? 'Pilih tanggal kegiatan'
                                : PrabencanaStore.formatDate(
                                    prabencanaDateIso(_date!),
                                  ),
                            style: TextStyle(
                              color: _date == null
                                  ? const Color(0xFFA0AEC0)
                                  : prabencanaInk,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_date == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 4, left: 10),
                      child: Text(
                        'Tanggal kegiatan wajib dipilih.',
                        style: TextStyle(color: prabencanaRed, fontSize: 9),
                      ),
                    ),
                  const SizedBox(height: 13),
                  if (widget.program != PrabencanaProgram.spab) ...<Widget>[
                    _textField(
                      'name',
                      widget.program == PrabencanaProgram.kencana
                          ? 'Nama aktivitas'
                          : widget.program == PrabencanaProgram.destana
                              ? 'Jenis / nama kegiatan'
                              : 'Nama kegiatan',
                      requiredField: true,
                      hint: 'Masukkan nama kegiatan',
                    ),
                  ] else ...<Widget>[
                    _selectField(
                      'kind',
                      'Jenis kegiatan SPAB',
                      const <String>[
                        'Simulasi',
                        'Sosialisasi',
                        'Pelatihan',
                        'Pembentukan tim siaga',
                        'Lainnya',
                      ],
                      requiredField: true,
                      hint: '-- Pilih jenis --',
                    ),
                  ],
                  if (widget.program == PrabencanaProgram.destana &&
                      _masterId != null &&
                      _hazards.isNotEmpty)
                    _selectField(
                      'hazard',
                      'Ancaman bencana terkait',
                      _hazards,
                      requiredField: false,
                      hint: '-- Pilih ancaman --',
                    ),
                  if (widget.program == PrabencanaProgram.kencana)
                    _selectField(
                      'kind',
                      'Jenis kegiatan',
                      const <String>[
                        'Simulasi',
                        'Sosialisasi',
                        'Pelatihan',
                        'Koordinasi',
                        'Lainnya',
                      ],
                      requiredField: true,
                      hint: '-- Pilih jenis --',
                    ),
                  if (widget.program == PrabencanaProgram.pestana)
                    _selectField(
                      'kind',
                      'Jenis kegiatan',
                      const <String>[
                        'Simulasi',
                        'Sosialisasi',
                        'Pelatihan',
                        'Latihan evakuasi',
                        'Lainnya',
                      ],
                      requiredField: true,
                      hint: '-- Pilih jenis --',
                    ),
                  if (widget.program != PrabencanaProgram.spab)
                    _textField(
                      'location',
                      'Lokasi kegiatan',
                      requiredField: true,
                      hint: 'Contoh: Balai Desa',
                    ),
                  if (widget.program == PrabencanaProgram.spab) ...<Widget>[
                    const SizedBox(height: 15),
                    _sectionTitle('Peserta'),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _textField(
                            'siswa',
                            'Jumlah siswa',
                            requiredField: true,
                            numeric: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _textField(
                            'guru',
                            'Jumlah guru',
                            requiredField: true,
                            numeric: true,
                          ),
                        ),
                      ],
                    ),
                    _textField(
                      'tendik',
                      'Jumlah tenaga kependidikan',
                      requiredField: true,
                      numeric: true,
                    ),
                    _totalParticipants(),
                  ] else ...<Widget>[
                    const SizedBox(height: 15),
                    _sectionTitle('Peserta'),
                    _textField('participants', 'Jumlah peserta', numeric: true),
                    if (widget.program == PrabencanaProgram.destana)
                      _textField(
                        'volunteers',
                        'Jumlah relawan terlibat',
                        numeric: true,
                      ),
                  ],
                  const SizedBox(height: 15),
                  _sectionTitle('Hasil'),
                  _textField(
                    'desc',
                    'Deskripsi kegiatan',
                    requiredField: true,
                    multiline: true,
                    hint: 'Jelaskan kegiatan yang dilaksanakan...',
                  ),
                  _textField(
                    'result',
                    widget.program == PrabencanaProgram.pestana
                        ? 'Hasil pelaksanaan'
                        : 'Hasil / catatan pelaksanaan',
                    multiline: true,
                    hint: 'Catatan hasil kegiatan (opsional)',
                  ),
                  _selectField(
                    'status',
                    'Status kegiatan',
                    PrabencanaStatus.all,
                    requiredField: true,
                    hint: '-- Pilih status --',
                  ),
                  const SizedBox(height: 15),
                  _sectionTitle('Dokumentasi'),
                  if (widget.program == PrabencanaProgram.spab)
                    _textField(
                      'video',
                      'Link video kegiatan',
                      hint: 'https://youtube.com/...',
                    ),
                  _fileField(),
                  const SizedBox(height: 20),
                  PrabencanaButton(
                    label: busy ? 'Menyimpan...' : 'Simpan Aktivitas',
                    icon: Icons.save_outlined,
                    onPressed: busy ? null : _save,
                  ),
                  const SizedBox(height: 9),
                  PrabencanaButton(
                    label: 'Batal',
                    outline: true,
                    onPressed: busy ? null : _cancel,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title,
          style: const TextStyle(
            color: prabencanaNavy,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
      );

  Widget _fieldLabel(String label, {bool requiredField = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              color: prabencanaInk,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
            children: <TextSpan>[
              TextSpan(text: label),
              if (requiredField)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: prabencanaRed),
                ),
            ],
          ),
        ),
      );

  InputDecoration _decoration({String? errorText}) => InputDecoration(
        errorText: errorText,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: prabencanaRed),
        ),
      );

  Widget _textField(
    String key,
    String label, {
    bool requiredField = false,
    bool numeric = false,
    bool multiline = false,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _fieldLabel(label, requiredField: requiredField),
          TextFormField(
            controller: _controllers[key],
            keyboardType: numeric
                ? TextInputType.number
                : multiline
                    ? TextInputType.multiline
                    : TextInputType.text,
            minLines: multiline ? 3 : 1,
            maxLines: multiline ? 4 : 1,
            style: const TextStyle(color: prabencanaInk, fontSize: 11),
            decoration: _decoration().copyWith(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFFA0AEC0),
                fontSize: 10.5,
              ),
            ),
            validator: requiredField
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Wajib diisi';
                    }
                    if (numeric && int.tryParse(value) == null) {
                      return 'Masukkan angka yang valid';
                    }
                    return null;
                  }
                : (numeric
                    ? (value) {
                        if (value != null &&
                            value.isNotEmpty &&
                            int.tryParse(value) == null) {
                          return 'Masukkan angka yang valid';
                        }
                        return null;
                      }
                    : null),
          ),
        ],
      ),
    );
  }

  Widget _selectField(
    String key,
    String label,
    List<String> options, {
    bool requiredField = false,
    String? hint,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _fieldLabel(label, requiredField: requiredField),
            DropdownButtonFormField<String>(
              value:
                  options.contains(_selections[key]) ? _selections[key] : null,
              isExpanded: true,
              decoration: _decoration(),
              hint: Text(
                hint ?? 'Pilih pilihan',
                style:
                    const TextStyle(color: Color(0xFFA0AEC0), fontSize: 10.5),
              ),
              items: options
                  .map(
                    (option) => DropdownMenuItem<String>(
                      value: option,
                      child: Text(
                        option,
                        style: const TextStyle(fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selections[key] = value),
              validator: requiredField
                  ? (value) =>
                      value == null || value.isEmpty ? 'Wajib dipilih' : null
                  : null,
            ),
          ],
        ),
      );

  Widget _totalParticipants() {
    int count(String key) => int.tryParse(_controllers[key]!.text) ?? 0;
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _controllers['siswa']!,
        _controllers['guru']!,
        _controllers['tendik']!,
      ]),
      builder: (context, child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: prabencanaBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.groups_outlined, color: prabencanaNavy, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Total peserta (otomatis)',
                style: TextStyle(color: prabencanaMuted, fontSize: 10.5),
              ),
            ),
            Text(
              '${count('siswa') + count('guru') + count('tendik')} peserta',
              style: const TextStyle(
                color: prabencanaNavy,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fileField() {
    final hasFile = _selectedFilePath != null && _selectedFileName.isNotEmpty;
    final isPdf = _selectedFileName.toLowerCase().endsWith('.pdf');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _fieldLabel(
            widget.program == PrabencanaProgram.destana
                ? 'Dokumen SK Ketua Destana (PDF / Foto)'
                : widget.program == PrabencanaProgram.spab
                    ? 'Dokumen SPAB / Kegiatan (PDF / Foto)'
                    : 'Lampiran dokumentasi (PDF / Foto)',
          ),
          InkWell(
            onTap: _pickAttachment,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasFile ? prabencanaNavy : const Color(0xFFCBD5E0),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    !hasFile
                        ? Icons.attach_file_rounded
                        : isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.image_outlined,
                    color: !hasFile
                        ? prabencanaMuted
                        : isPdf
                            ? prabencanaRed
                            : prabencanaNavy,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      !hasFile
                          ? 'Pilih foto / dokumen PDF...'
                          : _selectedFileName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: hasFile ? prabencanaInk : prabencanaMuted,
                        fontSize: 10.5,
                        fontWeight:
                            hasFile ? FontWeight.w700 : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (hasFile) ...<Widget>[
                    IconButton(
                      tooltip: 'Hapus file',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: prabencanaMuted,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedFilePath = null;
                          _selectedFileName = '';
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    hasFile ? 'Ganti' : 'Pilih',
                    style: const TextStyle(
                      color: prabencanaOrange,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _supportsServerFileUpload
                ? 'Format JPG, PNG, atau PDF (maks. 5 MB) • Tersinkron ke server.'
                : 'Format JPG, PNG, atau PDF (maks. 5 MB) • Tercatat di riwayat aktivitas.',
            style: const TextStyle(color: prabencanaMuted, fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context)
              .colorScheme
              .copyWith(primary: prabencanaNavy, secondary: prabencanaOrange),
        ),
        child: child!,
      ),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _pickAttachment() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Pilih Lampiran Dokumentasi',
                  style: TextStyle(
                    color: prabencanaNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Format yang didukung: JPG, PNG, atau PDF (maks. 5 MB).',
                  style: TextStyle(color: prabencanaMuted, fontSize: 10.5),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF1DE),
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: prabencanaOrange,
                    ),
                  ),
                  title: const Text(
                    'Ambil Foto dari Kamera',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Foto langsung dokumentasi di lapangan',
                    style: TextStyle(fontSize: 10),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8EEF7),
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: prabencanaNavy,
                    ),
                  ),
                  title: const Text(
                    'Pilih Foto dari Galeri',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Pilih gambar JPG/PNG tersimpan',
                    style: TextStyle(fontSize: 10),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFDECEC),
                    child: Icon(
                      Icons.picture_as_pdf_outlined,
                      color: prabencanaRed,
                    ),
                  ),
                  title: const Text(
                    'Pilih Dokumen PDF / File',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Pilih surat SK atau laporan PDF',
                    style: TextStyle(fontSize: 10),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickPdfOrFile();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;
      _applyPickedFile(picked.path, picked.name);
    } catch (e) {
      prabencanaMessage('Gagal membuka kamera/galeri: $e', error: true);
    }
  }

  Future<void> _pickPdfOrFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const <String>['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (files.isEmpty) return;
      final file = files.single;
      if (file.path == null || file.path!.isEmpty) {
        prabencanaMessage(
          'Path file tidak dapat dibaca perangkat.',
          error: true,
        );
        return;
      }
      _applyPickedFile(file.path!, file.name);
    } catch (e) {
      prabencanaMessage('Gagal memilih dokumen: $e', error: true);
    }
  }

  void _applyPickedFile(String path, String name) {
    final file = File(path);
    if (!file.existsSync()) {
      prabencanaMessage(
        'File tidak ditemukan di penyimpanan perangkat.',
        error: true,
      );
      return;
    }
    const maxBytes = 5 * 1024 * 1024; // 5 MB (sesuai batas max:5120 Laravel)
    if (file.lengthSync() > maxBytes) {
      prabencanaMessage(
        'Ukuran file melebihi batas maksimal 5 MB.',
        error: true,
      );
      return;
    }
    setState(() {
      _selectedFilePath = path;
      _selectedFileName = name;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      prabencanaMessage('Lengkapi data yang wajib diisi.', error: true);
      return;
    }
    if (_date == null) {
      prabencanaMessage('Tanggal kegiatan wajib dipilih.', error: true);
      return;
    }
    if (_masterId == null) {
      prabencanaMessage('Pilih data program yang terdaftar.', error: true);
      return;
    }
    if (_controllers['video']!.text.trim().isNotEmpty &&
        !RegExp(r'^https?://').hasMatch(_controllers['video']!.text.trim())) {
      prabencanaMessage(
        'Link video harus diawali http:// atau https://.',
        error: true,
      );
      return;
    }

    final selectedMaster = _masters.where((m) => m.id == _masterId);
    if (selectedMaster.isEmpty) {
      prabencanaMessage('Data master tidak ditemukan.', error: true);
      return;
    }

    String location = _controllers['location']!.text.trim();
    if (widget.program == PrabencanaProgram.spab) {
      final spab = _dataController.spabs.firstWhere((s) => s.id == _masterId);
      location = spab.name;
    } else if (location.isEmpty) {
      location = selectedMaster.first.label;
    }

    final siswa = int.tryParse(_controllers['siswa']!.text) ?? 0;
    final guru = int.tryParse(_controllers['guru']!.text) ?? 0;
    final tendik = int.tryParse(_controllers['tendik']!.text) ?? 0;
    final name = _controllers['name']!.text.trim().isNotEmpty
        ? _controllers['name']!.text.trim()
        : _selections['kind'] ?? 'Aktivitas ${widget.program}';

    final success = await _dataController.submitOperationalForm(
      program: widget.program,
      refId: _masterId!,
      name: name,
      date: prabencanaDateIso(_date!),
      status: _selections['status'] ?? PrabencanaStatus.scheduled,
      location: location,
      description: _controllers['desc']!.text.trim(),
      result: _controllers['result']!.text.trim().isEmpty
          ? null
          : _controllers['result']!.text.trim(),
      participants: int.tryParse(_controllers['participants']!.text),
      volunteers: int.tryParse(_controllers['volunteers']!.text),
      type: _selections['kind'] ?? _selections['hazard'],
      siswa: siswa,
      guru: guru,
      tendik: tendik,
      youtubeUrl: _controllers['video']!.text.trim(),
      filePathOrName: _selectedFilePath,
      officerName: _authController.displayName,
    );

    if (success) {
      Get.back<void>();
      prabencanaMessage('Data aktivitas berhasil disinkronkan ke server.');
    }
  }

  void _cancel() {
    final dirty = _date != null ||
        _selectedFilePath != null ||
        _selections.values.any((v) => v != null) ||
        _controllers.values.any((c) => c.text.isNotEmpty);
    if (dirty) {
      Get.dialog<void>(
        AlertDialog(
          title: const Text('Batalkan pengisian?'),
          content: const Text('Data yang belum disimpan akan hilang.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Get.back<void>(),
              child: const Text('Lanjut mengisi'),
            ),
            FilledButton(
              onPressed: () {
                Get.back<void>();
                Get.back<void>();
              },
              child: const Text('Ya, batalkan'),
            ),
          ],
        ),
      );
    } else {
      Get.back<void>();
    }
  }
}