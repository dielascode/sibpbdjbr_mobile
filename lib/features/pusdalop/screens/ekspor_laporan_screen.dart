import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/ekspor_laporan_controller.dart';
import '../widgets/pusdalop_ui.dart';

class EksporLaporanScreen extends StatelessWidget {
  const EksporLaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(EksporLaporanController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const PdHeader(
              title: 'Ekspor Laporan',
              subtitle: 'Unduh laporan untuk kebutuhan dinas',
              boldTitle: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rentang data',
                          style: PdText.inter(16, weight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      _SelectField(
                        label: 'Periode',
                        icon: Icons.calendar_month_outlined,
                        value: c.periodeLabel,
                        onTap: () => c.pilihPeriode(context),
                      ),
                      _SelectField(
                        label: 'Jenis bencana',
                        icon: Icons.warning_amber_rounded,
                        value: c.jenis.value,
                        onTap: () => c.pilih(
                          judul: 'Jenis bencana',
                          opsi: EksporLaporanController.daftarJenis,
                          target: c.jenis,
                        ),
                      ),
                      _SelectField(
                        label: 'Kecamatan',
                        icon: Icons.location_on_outlined,
                        value: c.kecamatan.value,
                        onTap: () => c.pilih(
                          judul: 'Kecamatan',
                          opsi: EksporLaporanController.daftarKecamatan,
                          target: c.kecamatan,
                        ),
                      ),
                      _SelectField(
                        label: 'Status',
                        icon: Icons.check_circle_outline,
                        value: c.status.value,
                        onTap: () => c.pilih(
                          judul: 'Status',
                          opsi: EksporLaporanController.daftarStatus,
                          target: c.status,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Format ekspor',
                          style: PdText.inter(16, weight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _FormatCard(
                              icon: Icons.description_outlined,
                              iconColor: const Color(0xFFDC2626),
                              title: 'PDF',
                              subtitle: 'Siap cetak dengan kop dinas',
                              selected: c.format.value == FormatEkspor.pdf,
                              onTap: () => c.format.value = FormatEkspor.pdf,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _FormatCard(
                              icon: Icons.table_chart_outlined,
                              iconColor: const Color(0xFF16A34A),
                              title: 'Excel',
                              subtitle: 'Data tabular untuk analisis',
                              selected: c.format.value == FormatEkspor.excel,
                              onTap: () => c.format.value = FormatEkspor.excel,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _RingkasanFile(
                        jumlah: c.jumlah.value,
                        formatLabel: c.formatLabel,
                        ukuran: c.ukuranLabel,
                        namaFile: c.namaFile,
                        loading: c.isCounting.value,
                      ),
                      const SizedBox(height: 16),
                      PdPrimaryButton(
                        label: 'Buat & Unduh File',
                        icon: Icons.file_download_outlined,
                        loading: c.isDownloading.value,
                        onPressed: c.unduh,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final VoidCallback onTap;

  const _SelectField({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: PdText.inter(13, color: PdColors.ink)),
          const SizedBox(height: 6),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PdColors.border),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: PdColors.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      value,
                      overflow: TextOverflow.ellipsis,
                      style: PdText.inter(14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _FormatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? PdColors.orange : PdColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: iconColor),
            const SizedBox(height: 12),
            Text(title, style: PdText.inter(14, weight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: PdText.inter(10.5, color: PdColors.muted, height: 1.3)),
          ],
        ),
      ),
    );
  }
}

class _RingkasanFile extends StatelessWidget {
  final int jumlah;
  final String formatLabel;
  final String ukuran;
  final String namaFile;
  final bool loading;

  const _RingkasanFile({
    required this.jumlah,
    required this.formatLabel,
    required this.ukuran,
    required this.namaFile,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PdColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan file',
              style: PdText.inter(13, weight: FontWeight.w500)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: PdColors.blueSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.file_copy_outlined,
                    size: 20, color: PdColors.navy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loading ? 'Menghitung…' : '$jumlah laporan',
                      style: PdText.inter(15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text('$formatLabel • $ukuran',
                        style: PdText.inter(12, color: PdColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: PdColors.muted),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: PdColors.border),
          const SizedBox(height: 10),
          Text(namaFile, style: PdText.inter(11, color: PdColors.muted)),
        ],
      ),
    );
  }
}
