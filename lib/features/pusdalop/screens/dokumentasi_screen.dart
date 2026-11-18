import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dokumentasi_controller.dart';
import '../widgets/pusdalop_ui.dart';

class DokumentasiScreen extends StatelessWidget {
  const DokumentasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(DokumentasiController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            PdHeader(
              title: 'Dokumentasi',
              subtitle: c.laporan.subtitle,
              trailing: const PdStatusChip(label: 'Respon\nAktif'),
            ),
            Expanded(
              child: Obx(() {
                if (c.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: PdColors.orange),
                  );
                }
                final edit = c.isEditing.value;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: PdCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PdCardHeader(
                          title: 'Dokumentasi Lainnya',
                          buttonLabel:
                              edit ? 'Simpan Perubahan' : 'Tambah/ubah data',
                          buttonColor:
                              edit ? PdColors.navyDark : PdColors.orange,
                          loading: c.isSaving.value,
                          onPressed: c.tombolUtama,
                        ),
                        const SizedBox(height: 16),
                        if (edit) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Dokumentasi Foto / Kerusakan',
                              style:
                                  PdText.inter(13, weight: FontWeight.w700),
                            ),
                          ),
                          _UploadBox(onTap: c.ambilFoto),
                          const SizedBox(height: 16),
                        ],
                        PdFieldLabel(
                          'Dokumentasi Foto Lapangan (${c.fotos.length} Foto)',
                        ),
                        if (c.fotos.isEmpty)
                          const PdBox(
                            child: Text('Belum ada foto'),
                          )
                        else
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.62,
                            children: [
                              for (final f in c.fotos)
                                PdFotoTile(
                                  foto: f,
                                  onDelete:
                                      edit ? () => c.hapusFoto(f.id) : null,
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadBox extends StatelessWidget {
  final VoidCallback onTap;
  const _UploadBox({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: PdColors.chip,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFE2E8F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_photo_alternate_outlined,
                  size: 22, color: PdColors.navyDark),
            ),
            const SizedBox(height: 12),
            Text(
              'Ketuk untuk mengambil / unggah foto',
              textAlign: TextAlign.center,
              style: PdText.inter(13, weight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              'Maksimal 3 foto pendukung atau video pendek (10MB)',
              textAlign: TextAlign.center,
              style: PdText.inter(12, color: PdColors.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
