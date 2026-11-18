import 'package:flutter/material.dart';
import '../../controllers/dampak_rumah/dampak_penduduk_controller.dart';
import '../../models/dampak_rumah/dampak_penduduk_model.dart';
import '../../widgets/dampak_rumah/dampak_korban_card.dart';
import '../../widgets/dampak_rumah/dampak_penduduk_app_bar.dart';
import '../../widgets/dampak_rumah/dampak_penduduk_card.dart';
import '../../widgets/dampak_rumah/penduduk_tally_dial_sheet.dart';

class DampakPendudukScreen extends StatefulWidget {
  const DampakPendudukScreen({super.key});

  @override
  State<DampakPendudukScreen> createState() => _DampakPendudukScreenState();
}

class _DampakPendudukScreenState extends State<DampakPendudukScreen> {
  final DampakPendudukController _controller = DampakPendudukController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openPendudukDialSheet({int initialFieldIndex = 0}) {
    final p = _controller.dampakPenduduk;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PendudukTallyDialSheet(
        sectionTitle: 'Dampak Penduduk',
        initialFieldIndex: initialFieldIndex,
        fields: [
          PendudukDialField(
            key: 'kk_terdampak',
            label: 'KK Terdampak',
            value: p.kkTerdampak,
          ),
          PendudukDialField(
            key: 'kk_beresiko',
            label: 'KK Beresiko',
            value: p.kkBeresiko,
          ),
          PendudukDialField(
            key: 'kk_mengungsi',
            label: 'KK Mengungsi',
            value: p.kkMengungsi,
          ),
          PendudukDialField(
            key: 'kk_tertangani',
            label: 'KK Tertangani',
            value: p.kkTertangani,
          ),
          PendudukDialField(
            key: 'jiwa_terdampak',
            label: 'Jiwa Terdampak',
            value: p.jiwaTerdampak,
          ),
          PendudukDialField(
            key: 'jiwa_mengungsi',
            label: 'Jiwa Mengungsi',
            value: p.jiwaMengungsi,
          ),
          PendudukDialField(
            key: 'jiwa_tertangani',
            label: 'Jiwa Tertangani',
            value: p.jiwaTertangani,
          ),
          PendudukDialField(
            key: 'lansia',
            label: 'Lansia',
            value: p.lansia,
          ),
          PendudukDialField(
            key: 'balita',
            label: 'Balita',
            value: p.balita,
          ),
          PendudukDialField(
            key: 'ibu_hamil',
            label: 'Ibu hamil',
            value: p.ibuHamil,
          ),
        ],
        onSave: _controller.updateDampakPenduduk,
      ),
    );
  }

  void _openKorbanDialSheet({int initialFieldIndex = 0}) {
    final k = _controller.dampakKorban;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PendudukTallyDialSheet(
        sectionTitle: 'Dampak Korban',
        initialFieldIndex: initialFieldIndex,
        fields: [
          PendudukDialField(
            key: 'rusak_ringan',
            label: 'Rusak ringan',
            value: k.rusakRingan,
          ),
          PendudukDialField(
            key: 'rusak_sedang',
            label: 'Rusak sedang',
            value: k.rusakSedang,
          ),
          PendudukDialField(
            key: 'rusak_berat',
            label: 'Rusak berat',
            value: k.rusakBerat,
          ),
        ],
        onSave: _controller.updateDampakKorban,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: DampakPendudukAppBar(
            title: 'Detail Dampak',
            reportId: _controller.reportId,
            urgencyLabel: _controller.urgencyLabel,
            responseStatus: _controller.responseStatus,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              children: [
                DampakPendudukCard(
                  data: _controller.dampakPenduduk,
                  onEditTap: () =>
                      _openPendudukDialSheet(initialFieldIndex: 0),
                  onFieldTap: (index) =>
                      _openPendudukDialSheet(initialFieldIndex: index),
                ),
                const SizedBox(height: 16),
                DampakKorbanCard(
                  data: _controller.dampakKorban,
                  onEditTap: () => _openKorbanDialSheet(initialFieldIndex: 0),
                  onFieldTap: (index) =>
                      _openKorbanDialSheet(initialFieldIndex: index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}