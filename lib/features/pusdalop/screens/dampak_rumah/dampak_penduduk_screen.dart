import 'package:flutter/material.dart';
import '../../controllers/dampak_rumah/dampak_penduduk_controller.dart';
import '../../models/dampak_rumah/dampak_penduduk_model.dart';
import '../../widgets/dampak_rumah/dampak_korban_card.dart';
import '../../widgets/dampak_rumah/dampak_penduduk_app_bar.dart';
import '../../widgets/dampak_rumah/dampak_penduduk_card.dart';
import '../../widgets/dampak_rumah/penduduk_tally_dial_sheet.dart';

class DampakPendudukScreen extends StatefulWidget {
  /// ID angka laporan dari database Laravel, mis. '1'
  final String laporanId;

  const DampakPendudukScreen({super.key, required this.laporanId});

  @override
  State<DampakPendudukScreen> createState() => _DampakPendudukScreenState();
}

class _DampakPendudukScreenState extends State<DampakPendudukScreen> {
  late final DampakPendudukController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DampakPendudukController(laporanId: widget.laporanId)
      ..load(); // ambil data dari Laravel saat halaman dibuka
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Simpan ke API, lalu tampilkan pesan kalau gagal
  Future<void> _simpan(Future<bool> Function() aksi) async {
    final ok = await aksi();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_controller.error ?? 'Gagal menyimpan')),
      );
    }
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
        onSave: (values) =>
            _simpan(() => _controller.updateDampakPenduduk(values)),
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
            key: 'luka',
            label: 'Luka-luka',
            value: k.luka,
          ),
          PendudukDialField(
            key: 'meninggal',
            label: 'Meninggal',
            value: k.meninggal,
          ),
          PendudukDialField(
            key: 'hilang',
            label: 'Hilang',
            value: k.hilang,
          ),
        ],
        onSave: (values) =>
            _simpan(() => _controller.updateDampakKorban(values)),
      ),
    );
  }

  Widget _buildBody() {
    // 1. Sedang memuat
    if (_controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Gagal memuat (hanya tampil kalau load gagal, bukan saat simpan gagal)
    if (_controller.error != null && _controller.loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_controller.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _controller.load,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Data siap
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        children: [
          DampakPendudukCard(
            data: _controller.dampakPenduduk,
            onEditTap: () => _openPendudukDialSheet(initialFieldIndex: 0),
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
          body: _buildBody(),
        );
      },
    );
  }
}