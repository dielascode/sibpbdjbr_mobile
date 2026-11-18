import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  final Map<String, TextEditingController> _controllers = <String, TextEditingController>{};
  final Map<String, String?> _selections = <String, String?>{};
  int? _masterId;
  DateTime? _date;
  String _fileName = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final key in <String>['name', 'location', 'participants', 'volunteers', 'desc', 'result', 'siswa', 'guru', 'tendik', 'video']) {
      _controllers[key] = TextEditingController();
    }
    _masterId = widget.refId;
    _selections['status'] = PrabencanaStatus.scheduled;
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
        return PrabencanaStore.destanas.map((d) => _MasterOption(d.id, '${d.village} • Kec. ${d.subdistrict}')).toList();
      case PrabencanaProgram.kencana:
        return PrabencanaStore.kencanas.map((k) => _MasterOption(k.id, 'Kec. ${k.subdistrict} • ${k.activityName}')).toList();
      case PrabencanaProgram.pestana:
        return PrabencanaStore.pestanas.map((p) => _MasterOption(p.id, p.name)).toList();
      default:
        return PrabencanaStore.spabs.map((s) => _MasterOption(s.id, s.name)).toList();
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

  String? get _selectedMasterLabel {
    final values = _masters.where((m) => m.id == _masterId);
    return values.isEmpty ? null : values.first.label;
  }

  List<String> get _hazards {
    if (widget.program != PrabencanaProgram.destana || _masterId == null) return <String>[];
    final values = PrabencanaStore.destanas.where((d) => d.id == _masterId);
    return values.isEmpty ? <String>[] : values.first.hazards.map((h) => h.type).toList();
  }

  @override
  Widget build(BuildContext context) {
    return PrabencanaPage(
      children: <Widget>[
        const PrabencanaTopBar(title: 'Input Data Operasional', subtitle: 'Pencatatan aktivitas program Prabencana'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFE8EEF7), borderRadius: BorderRadius.circular(14)),
                child: Row(children: <Widget>[
                  Icon(PrabencanaProgram.icon(widget.program), color: prabencanaNavy, size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(widget.program, style: const TextStyle(color: prabencanaNavy, fontSize: 12, fontWeight: FontWeight.w900)),
                    Text(PrabencanaProgram.fullName(widget.program), style: const TextStyle(color: prabencanaMuted, fontSize: 9.5)),
                  ])),
                ]),
              ),
              const SizedBox(height: 18),
              _sectionTitle('Data Program'),
              _fieldLabel(_masterLabel, requiredField: true),
              DropdownButtonFormField<int>(
                value: _masterId,
                isExpanded: true,
                decoration: _decoration(),
                hint: const Text('-- Pilih data terdaftar --', style: TextStyle(color: Color(0xFFA0AEC0), fontSize: 11)),
                items: _masters.map((m) => DropdownMenuItem<int>(value: m.id, child: Text(m.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)))).toList(),
                validator: (value) => value == null ? 'Data program wajib dipilih' : null,
                onChanged: (value) => setState(() {
                  _masterId = value;
                  _selections.remove('hazard');
                }),
              ),
              const SizedBox(height: 17),
              _sectionTitle('Kegiatan'),
              _fieldLabel('Tanggal kegiatan', requiredField: true),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: _decoration(errorText: _date == null ? null : null),
                  child: Row(children: <Widget>[
                    const Icon(Icons.calendar_month_outlined, size: 17, color: prabencanaMuted),
                    const SizedBox(width: 9),
                    Text(_date == null ? 'Pilih tanggal kegiatan' : PrabencanaStore.formatDate(prabencanaDateIso(_date!)), style: TextStyle(color: _date == null ? const Color(0xFFA0AEC0) : prabencanaInk, fontSize: 11)),
                  ]),
                ),
              ),
              if (_date == null) const Padding(padding: EdgeInsets.only(top: 4, left: 10), child: Text('Tanggal kegiatan wajib dipilih.', style: TextStyle(color: prabencanaRed, fontSize: 9))),
              const SizedBox(height: 13),
              if (widget.program != PrabencanaProgram.spab) ...<Widget>[
                _textField('name', widget.program == PrabencanaProgram.kencana ? 'Nama aktivitas' : widget.program == PrabencanaProgram.destana ? 'Jenis / nama kegiatan' : 'Nama kegiatan', requiredField: true, hint: 'Masukkan nama kegiatan'),
              ] else ...<Widget>[
                _selectField('kind', 'Jenis kegiatan SPAB', const <String>['Simulasi', 'Sosialisasi', 'Pelatihan', 'Pembentukan tim siaga', 'Lainnya'], requiredField: true, hint: '-- Pilih jenis --'),
              ],
              if (widget.program == PrabencanaProgram.destana && _masterId != null)
                _selectField('hazard', 'Ancaman bencana terkait', _hazards, requiredField: false, hint: '-- Pilih ancaman --'),
              if (widget.program == PrabencanaProgram.kencana)
                _selectField('kind', 'Jenis kegiatan', const <String>['Simulasi', 'Sosialisasi', 'Pelatihan', 'Koordinasi', 'Lainnya'], requiredField: true, hint: '-- Pilih jenis --'),
              if (widget.program == PrabencanaProgram.pestana)
                _selectField('kind', 'Jenis kegiatan', const <String>['Simulasi', 'Sosialisasi', 'Pelatihan', 'Latihan evakuasi', 'Lainnya'], requiredField: true, hint: '-- Pilih jenis --'),
              if (widget.program != PrabencanaProgram.spab)
                _textField('location', 'Lokasi kegiatan', requiredField: true, hint: 'Contoh: Balai Desa'),
              if (widget.program == PrabencanaProgram.spab)
                const Padding(padding: EdgeInsets.only(top: 2, bottom: 8), child: Text('Data sekolah dipilih dari daftar SPAB yang sudah terdaftar.', style: TextStyle(color: prabencanaMuted, fontSize: 9.5))),
              if (widget.program == PrabencanaProgram.spab) ...<Widget>[
                const SizedBox(height: 15),
                _sectionTitle('Peserta'),
                Row(children: <Widget>[
                  Expanded(child: _textField('siswa', 'Jumlah siswa', requiredField: true, numeric: true)),
                  const SizedBox(width: 8),
                  Expanded(child: _textField('guru', 'Jumlah guru', requiredField: true, numeric: true)),
                ]),
                _textField('tendik', 'Jumlah tenaga kependidikan', requiredField: true, numeric: true),
                _totalParticipants(),
              ] else ...<Widget>[
                const SizedBox(height: 15),
                _sectionTitle('Peserta'),
                _textField('participants', 'Jumlah peserta', numeric: true),
                if (widget.program == PrabencanaProgram.destana) _textField('volunteers', 'Jumlah relawan terlibat', numeric: true),
              ],
              const SizedBox(height: 15),
              _sectionTitle('Hasil'),
              _textField('desc', 'Deskripsi kegiatan', requiredField: true, multiline: true, hint: 'Jelaskan kegiatan yang dilaksanakan...'),
              _textField('result', widget.program == PrabencanaProgram.pestana ? 'Hasil pelaksanaan' : 'Hasil / catatan pelaksanaan', multiline: true, hint: 'Catatan hasil kegiatan (opsional)'),
              _selectField('status', 'Status kegiatan', PrabencanaStatus.all, requiredField: true, hint: '-- Pilih status --'),
              if (widget.program == PrabencanaProgram.spab) ...<Widget>[
                const SizedBox(height: 15),
                _sectionTitle('Dokumentasi'),
                _textField('video', 'Link video kegiatan', hint: 'https://youtube.com/...'),
              ],
              if (widget.program != PrabencanaProgram.spab) ...<Widget>[
                const SizedBox(height: 15),
                _sectionTitle('Dokumentasi'),
              ],
              _fileField(),
              const SizedBox(height: 10),
              const Text('Catatan: formulir ini hanya mencatat aktivitas operasional. Identitas dan data master program tetap dikelola melalui website administrasi.', style: TextStyle(color: prabencanaMuted, fontSize: 9.5, height: 1.45)),
              const SizedBox(height: 20),
              PrabencanaButton(label: _busy ? 'Menyimpan...' : 'Simpan Aktivitas', icon: Icons.save_outlined, onPressed: _busy ? null : _save),
              const SizedBox(height: 9),
              PrabencanaButton(label: 'Batal', outline: true, onPressed: _busy ? null : _cancel),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(title, style: const TextStyle(color: prabencanaNavy, fontSize: 13, fontWeight: FontWeight.w900)),
      );

  Widget _fieldLabel(String label, {bool requiredField = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(text: TextSpan(style: const TextStyle(color: prabencanaInk, fontSize: 10.5, fontWeight: FontWeight.w700), children: <TextSpan>[
          TextSpan(text: label),
          if (requiredField) const TextSpan(text: ' *', style: TextStyle(color: prabencanaRed)),
        ])),
      );

  InputDecoration _decoration({String? errorText}) => InputDecoration(
        errorText: errorText,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaLine)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaLine)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaOrange)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: prabencanaRed)),
      );

  Widget _textField(String key, String label, {bool requiredField = false, bool numeric = false, bool multiline = false, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        _fieldLabel(label, requiredField: requiredField),
        TextFormField(
          controller: _controllers[key],
          keyboardType: numeric ? TextInputType.number : multiline ? TextInputType.multiline : TextInputType.text,
          minLines: multiline ? 3 : 1,
          maxLines: multiline ? 4 : 1,
          style: const TextStyle(color: prabencanaInk, fontSize: 11),
          decoration: _decoration().copyWith(hintText: hint, hintStyle: const TextStyle(color: Color(0xFFA0AEC0), fontSize: 10.5)),
          validator: requiredField ? (value) {
            if (value == null || value.trim().isEmpty) return 'Wajib diisi';
            if (numeric && int.tryParse(value) == null) return 'Masukkan angka yang valid';
            return null;
          } : (numeric ? (value) {
            if (value != null && value.isNotEmpty && int.tryParse(value) == null) return 'Masukkan angka yang valid';
            return null;
          } : null),
        ),
      ]),
    );
  }

  Widget _selectField(String key, String label, List<String> options, {bool requiredField = false, String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          _fieldLabel(label, requiredField: requiredField),
          DropdownButtonFormField<String>(
            value: _selections[key],
            isExpanded: true,
            decoration: _decoration(),
            hint: Text(hint ?? 'Pilih pilihan', style: const TextStyle(color: Color(0xFFA0AEC0), fontSize: 10.5)),
            items: options.map((option) => DropdownMenuItem<String>(value: option, child: Text(option, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (value) => setState(() => _selections[key] = value),
            validator: requiredField ? (value) => value == null || value.isEmpty ? 'Wajib dipilih' : null : null,
          ),
        ]),
      );

  Widget _totalParticipants() {
    int count(String key) => int.tryParse(_controllers[key]!.text) ?? 0;
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_controllers['siswa']!, _controllers['guru']!, _controllers['tendik']!]),
      builder: (context, child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: prabencanaBg, borderRadius: BorderRadius.circular(12)),
        child: Row(children: <Widget>[
          const Icon(Icons.groups_outlined, color: prabencanaNavy, size: 18),
          const SizedBox(width: 8),
          const Expanded(child: Text('Total peserta (otomatis)', style: TextStyle(color: prabencanaMuted, fontSize: 10.5))),
          Text('${count('siswa') + count('guru') + count('tendik')} peserta', style: const TextStyle(color: prabencanaNavy, fontSize: 12, fontWeight: FontWeight.w900)),
        ]),
      ),
    );
  }

  Widget _fileField() => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          _fieldLabel(widget.program == PrabencanaProgram.destana ? 'Dokumentasi kegiatan' : widget.program == PrabencanaProgram.spab ? 'Dokumentasi kegiatan' : 'Lampiran dokumentasi'),
          InkWell(
            onTap: _chooseFileName,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E0), style: BorderStyle.solid)),
              child: Row(children: <Widget>[
                const Icon(Icons.attach_file_rounded, color: prabencanaMuted, size: 17),
                const SizedBox(width: 8),
                Expanded(child: Text(_fileName.isEmpty ? 'Pilih foto / dokumen...' : _fileName, overflow: TextOverflow.ellipsis, style: const TextStyle(color: prabencanaMuted, fontSize: 10.5))),
                const Text('Pilih', style: TextStyle(color: prabencanaOrange, fontSize: 10, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
          const SizedBox(height: 4),
          const Text('Prototype: nama file dicatat sebagai simulasi, belum mengunggah file fisik.', style: TextStyle(color: prabencanaMuted, fontSize: 9)),
        ]),
      );

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: prabencanaNavy, secondary: prabencanaOrange)), child: child!),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _chooseFileName() async {
    final controller = TextEditingController(text: _fileName);
    await Get.dialog<void>(AlertDialog(
      title: const Text('Pilih dokumentasi'),
      content: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        const Text('Pemilih file belum dihubungkan pada prototype ini. Masukkan nama file sebagai simulasi.', style: TextStyle(color: prabencanaMuted, fontSize: 11)),
        const SizedBox(height: 12),
        TextField(controller: controller, decoration: const InputDecoration(hintText: 'contoh-dokumentasi.jpg', labelText: 'Nama file')),
      ]),
      actions: <Widget>[
        TextButton(onPressed: () => Get.back<void>(), child: const Text('Batal')),
        FilledButton(onPressed: () {
          setState(() => _fileName = controller.text.trim());
          Get.back<void>();
        }, child: const Text('Simpan')),
      ],
    ));
    controller.dispose();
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
    if (widget.program == PrabencanaProgram.spab && _fileName.isEmpty) {
      prabencanaMessage('Pilih dokumentasi kegiatan SPAB terlebih dahulu.', error: true);
      return;
    }
    if (_controllers['video']!.text.trim().isNotEmpty && !RegExp(r'^https?://').hasMatch(_controllers['video']!.text.trim())) {
      prabencanaMessage('Link video harus diawali http:// atau https://.', error: true);
      return;
    }

    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final selectedMaster = _masters.where((m) => m.id == _masterId);
    if (selectedMaster.isEmpty) {
      setState(() => _busy = false);
      prabencanaMessage('Data master tidak ditemukan.', error: true);
      return;
    }

    String location = _controllers['location']!.text.trim();
    if (widget.program == PrabencanaProgram.spab) {
      final spab = PrabencanaStore.spabs.firstWhere((s) => s.id == _masterId);
      location = spab.name;
    } else if (location.isEmpty) {
      location = selectedMaster.first.label;
    }

    final siswa = int.tryParse(_controllers['siswa']!.text) ?? 0;
    final guru = int.tryParse(_controllers['guru']!.text) ?? 0;
    final tendik = int.tryParse(_controllers['tendik']!.text) ?? 0;
    final participants = widget.program == PrabencanaProgram.spab
        ? siswa + guru + tendik
        : int.tryParse(_controllers['participants']!.text);
    final spabParticipants = widget.program == PrabencanaProgram.spab
        ? PrabencanaParticipants(siswa: siswa, guru: guru, tendik: tendik)
        : null;
    final name = _controllers['name']!.text.trim().isNotEmpty
        ? _controllers['name']!.text.trim()
        : _selections['kind'] ?? 'Aktivitas ${widget.program}';

    PrabencanaStore.addActivity(
      program: widget.program,
      refId: _masterId!,
      name: name,
      date: prabencanaDateIso(_date!),
      time: null,
      status: _selections['status'] ?? PrabencanaStatus.scheduled,
      location: location,
      description: _controllers['desc']!.text.trim(),
      result: _controllers['result']!.text.trim().isEmpty ? null : _controllers['result']!.text.trim(),
      participants: participants,
      volunteers: int.tryParse(_controllers['volunteers']!.text),
      documents: _fileName.isEmpty ? 0 : 1,
      type: _selections['kind'] ?? _selections['hazard'],
      spabParticipants: spabParticipants,
    );
    setState(() => _busy = false);
    Get.back<void>();
    prabencanaMessage('Aktivitas berhasil disimpan pada prototype lokal.');
  }

  void _cancel() {
    final dirty = _date != null || _fileName.isNotEmpty || _selections.values.any((v) => v != null) || _controllers.values.any((c) => c.text.isNotEmpty);
    if (dirty) {
      Get.dialog<void>(AlertDialog(
        title: const Text('Batalkan pengisian?'),
        content: const Text('Data yang belum disimpan akan hilang.'),
        actions: <Widget>[
          TextButton(onPressed: () => Get.back<void>(), child: const Text('Lanjut mengisi')),
          FilledButton(onPressed: () { Get.back<void>(); Get.back<void>(); }, child: const Text('Ya, batalkan')),
        ],
      ));
    } else {
      Get.back<void>();
    }
  }
}
