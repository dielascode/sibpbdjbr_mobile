import 'package:flutter/material.dart';

import '../../controllers/detail_dampak/detail_dampak_controller.dart';
import '../../widgets/detail_dampak/dampak_readonly_section_card.dart';
import '../../widgets/detail_dampak/detail_dampak_app_bar.dart';
import 'input_dampak_screen.dart';

class DetailDampakScreen extends StatefulWidget {
  const DetailDampakScreen({super.key});

  @override
  State<DetailDampakScreen> createState() => _DetailDampakScreenState();
}

class _DetailDampakScreenState extends State<DetailDampakScreen> {
  final DetailDampakController _controller = DetailDampakController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openInputScreen() {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InputDampakScreen(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final rumah = _controller.dampakRumah;
        final infrastruktur = _controller.dampakInfrastruktur;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: DetailDampakAppBar(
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
                DampakReadonlySectionCard(
                  title: 'Dampak Rumah',
                  onEditTap: _openInputScreen,
                  rusakRingan: rumah.rusakRingan,
                  rusakSedang: rumah.rusakSedang,
                  rusakBerat: rumah.rusakBerat,
                  keterangan: rumah.keterangan,
                ),
                const SizedBox(height: 16),
                DampakReadonlySectionCard(
                  title: 'Dampak Infrastruktur',
                  onEditTap: _openInputScreen,
                  jenisInfrastruktur: infrastruktur.jenisInfrastruktur,
                  rusakRingan: infrastruktur.rusakRingan,
                  rusakSedang: infrastruktur.rusakSedang,
                  rusakBerat: infrastruktur.rusakBerat,
                  jumlah: infrastruktur.jumlah,
                  luasM2: infrastruktur.luasM2,
                  keterangan: infrastruktur.keterangan,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
