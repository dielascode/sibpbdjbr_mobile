import 'package:flutter/material.dart';

import '../../controllers/detail_dampak/detail_dampak_controller.dart';
import '../../models/detail_dampak/detail_dampak_model.dart';
import '../../widgets/detail_dampak/dampak_input_section_card.dart';
import '../../widgets/detail_dampak/detail_dampak_app_bar.dart';
import '../../widgets/detail_dampak/dampak_numeric_input_sheet.dart';

class InputDampakScreen extends StatefulWidget {
  final DetailDampakController controller;

  const InputDampakScreen({super.key, required this.controller});

  @override
  State<InputDampakScreen> createState() => _InputDampakScreenState();
}

class _InputDampakScreenState extends State<InputDampakScreen> {
  // Draft state Dampak Rumah
  late int _rumahRingan;
  late int _rumahSedang;
  late int _rumahBerat;
  late TextEditingController _rumahKetCtrl;

  // Draft state Dampak Infrastruktur
  late String _jenisInfra;
  late int _infraRingan;
  late int _infraSedang;
  late int _infraBerat;
  late int _infraJumlah;
  late int _infraLuas;
  late TextEditingController _infraKetCtrl;

  @override
  void initState() {
    super.initState();
    final r = widget.controller.dampakRumah;
    _rumahRingan = r.rusakRingan;
    _rumahSedang = r.rusakSedang;
    _rumahBerat = r.rusakBerat;
    _rumahKetCtrl = TextEditingController(text: r.keterangan);

    final i = widget.controller.dampakInfrastruktur;
    _jenisInfra = i.jenisInfrastruktur;
    _infraRingan = i.rusakRingan;
    _infraSedang = i.rusakSedang;
    _infraBerat = i.rusakBerat;
    _infraJumlah = i.jumlah;
    _infraLuas = i.luasM2;
    _infraKetCtrl = TextEditingController(text: i.keterangan);
  }

  @override
  void dispose() {
    _rumahKetCtrl.dispose();
    _infraKetCtrl.dispose();
    super.dispose();
  }

  void _openRumahDial(int initialIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DampakNumericInputSheet(
        sectionTitle: 'Dampak Rumah',
        initialFieldIndex: initialIndex,
        fields: [
          DampakFieldItem(
            key: 'ringan',
            label: 'Rusak Ringan',
            value: _rumahRingan,
          ),
          DampakFieldItem(
            key: 'sedang',
            label: 'Rusak Sedang',
            value: _rumahSedang,
          ),
          DampakFieldItem(
            key: 'berat',
            label: 'Rusak Berat',
            value: _rumahBerat,
          ),
        ],
        onSave: (values) {
          setState(() {
            _rumahRingan = values['ringan'] ?? _rumahRingan;
            _rumahSedang = values['sedang'] ?? _rumahSedang;
            _rumahBerat = values['berat'] ?? _rumahBerat;
          });
        },
      ),
    );
  }

  void _openInfraDial(int initialIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DampakNumericInputSheet(
        sectionTitle: 'Dampak Infrastruktur',
        initialFieldIndex: initialIndex,
        fields: [
          DampakFieldItem(
            key: 'ringan',
            label: 'Rusak Ringan',
            value: _infraRingan,
          ),
          DampakFieldItem(
            key: 'sedang',
            label: 'Rusak Sedang',
            value: _infraSedang,
          ),
          DampakFieldItem(
            key: 'berat',
            label: 'Rusak Berat',
            value: _infraBerat,
          ),
          DampakFieldItem(key: 'jumlah', label: 'Jumlah', value: _infraJumlah),
          DampakFieldItem(
            key: 'luas',
            label: 'Luas (M2)',
            unitSuffix: ' m²',
            value: _infraLuas,
          ),
        ],
        onSave: (values) {
          setState(() {
            _infraRingan = values['ringan'] ?? _infraRingan;
            _infraSedang = values['sedang'] ?? _infraSedang;
            _infraBerat = values['berat'] ?? _infraBerat;
            _infraJumlah = values['jumlah'] ?? _infraJumlah;
            _infraLuas = values['luas'] ?? _infraLuas;
          });
        },
      ),
    );
  }

  void _saveChangesAndBack() {
    widget.controller.saveDampakRumah(
      DampakRumahModel(
        rusakRingan: _rumahRingan,
        rusakSedang: _rumahSedang,
        rusakBerat: _rumahBerat,
        keterangan: _rumahKetCtrl.text.trim(),
      ),
    );
    widget.controller.saveDampakInfrastruktur(
      DampakInfrastrukturModel(
        jenisInfrastruktur: _jenisInfra,
        rusakRingan: _infraRingan,
        rusakSedang: _infraSedang,
        rusakBerat: _infraBerat,
        jumlah: _infraJumlah,
        luasM2: _infraLuas,
        keterangan: _infraKetCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: DetailDampakAppBar(
        title: 'Detail Dampak',
        reportId: widget.controller.reportId,
        urgencyLabel: widget.controller.urgencyLabel,
        responseStatus: widget.controller.responseStatus,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          children: [
            DampakInputSectionCard(
              title: 'Dampak Rumah',
              onSaveChangesTap: _saveChangesAndBack,
              rusakRingan: _rumahRingan,
              rusakSedang: _rumahSedang,
              rusakBerat: _rumahBerat,
              onOpenDialForField: _openRumahDial,
              keteranganController: _rumahKetCtrl,
            ),
            const SizedBox(height: 16),
            DampakInputSectionCard(
              title: 'Dampak Infrastruktur',
              onSaveChangesTap: _saveChangesAndBack,
              jenisInfrastruktur: _jenisInfra,
              jenisOptions: widget.controller.jenisInfrastrukturOptions,
              onJenisChanged: (v) => setState(() => _jenisInfra = v),
              rusakRingan: _infraRingan,
              rusakSedang: _infraSedang,
              rusakBerat: _infraBerat,
              jumlah: _infraJumlah,
              luasM2: _infraLuas,
              onOpenDialForField: _openInfraDial,
              keteranganController: _infraKetCtrl,
            ),
          ],
        ),
      ),
    );
  }
}
