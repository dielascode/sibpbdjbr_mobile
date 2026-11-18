import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes.dart';
import '../controllers/riwayat_penanganan_controller.dart';
import '../models/pusdalop_models.dart';
import '../widgets/pusdalop_ui.dart';

class RiwayatPenangananScreen extends StatelessWidget {
  final LaporanRef? laporan;

  const RiwayatPenangananScreen({super.key, this.laporan});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(RiwayatPenangananController(laporan: laporan));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Obx(() => PdHeader(
                  title: 'Riwayat Penanganan',
                  subtitle: c.subtitle,
                  boldTitle: false,
                )),
            Expanded(
              child: Obx(() {
                final r = c.riwayat.value;
                if (c.isLoading.value || r == null) {
                  return const Center(
                    child: CircularProgressIndicator(color: PdColors.orange),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _DurasiBanner(durasi: r.durasi, status: r.statusLabel),
                    const SizedBox(height: 22),
                    Text('Linimasa',
                        style: PdText.inter(16, weight: FontWeight.w500)),
                    const SizedBox(height: 12),
                    _Linimasa(steps: r.steps),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Umpan balik lapangan',
                              style:
                                  PdText.inter(16, weight: FontWeight.w500)),
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(
                            AppRoutes.pusdalopDokumentasi,
                            arguments: c.laporan,
                          ),
                          child: Text(
                            'Lihat detail',
                            style: PdText.inter(13,
                                weight: FontWeight.w700,
                                color: PdColors.orange),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _UmpanBalikCard(data: r.umpanBalik),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurasiBanner extends StatelessWidget {
  final String durasi;
  final String status;
  const _DurasiBanner({required this.durasi, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: PdColors.orange,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DURASI PENANGANAN',
                  style: PdText.inter(10,
                      weight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.4),
                ),
                const SizedBox(height: 4),
                Text(
                  durasi,
                  style: PdText.inter(24,
                      weight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: PdColors.orangeSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: PdText.inter(10,
                  weight: FontWeight.w500, color: PdColors.orange),
            ),
          ),
        ],
      ),
    );
  }
}

class _Linimasa extends StatelessWidget {
  final List<RiwayatStep> steps;
  const _Linimasa({required this.steps});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: PdColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _LinimasaItem(
              step: steps[i],
              aktif: i == 0,
              terakhir: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _LinimasaItem extends StatelessWidget {
  final RiwayatStep step;
  final bool aktif;
  final bool terakhir;

  const _LinimasaItem({
    required this.step,
    required this.aktif,
    required this.terakhir,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 14,
            child: Column(
              children: [
                const SizedBox(height: 5),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: aktif ? PdColors.orange : PdColors.navyDark,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!terakhir)
                  Expanded(
                    child: Container(width: 2, color: const Color(0xFFCBD5E1)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: terakhir ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.judul,
                      style: PdText.inter(14, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(step.subtitle,
                      style: PdText.inter(12, color: PdColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UmpanBalikCard extends StatelessWidget {
  final UmpanBalik data;
  const _UmpanBalikCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PdColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.judul, style: PdText.inter(14, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(data.deskripsi,
              style: PdText.inter(12, color: PdColors.muted, height: 1.45)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: PdColors.blueSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${data.jumlahFoto} FOTO LAPANGAN',
              style: PdText.inter(10,
                  weight: FontWeight.w600, color: PdColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
