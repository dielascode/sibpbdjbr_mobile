import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/detail_dampak_controller.dart';
import '../widgets/pusdalop_ui.dart';

class DetailDampakScreen extends StatelessWidget {
  const DetailDampakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(DetailDampakController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            PdHeader(
              title: 'Detail Dampak',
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
                          title: 'Dampak Lainnya',
                          buttonLabel:
                              edit ? 'Simpan Perubahan' : 'Tambah/ubah data',
                          buttonColor:
                              edit ? PdColors.navyDark : PdColors.orange,
                          loading: c.isSaving.value,
                          onPressed: c.tombolUtama,
                        ),
                        const SizedBox(height: 16),
                        const PdFieldLabel('Nama Dampak'),
                        PdTextInput(controller: c.namaC, editable: edit),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _AngkaField(
                                label: 'Rusak ringan',
                                nilai: c.rusakRingan,
                                edit: edit,
                                controller: c,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _AngkaField(
                                label: 'Rusak sedang',
                                nilai: c.rusakSedang,
                                edit: edit,
                                controller: c,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _AngkaField(
                                label: 'Rusak berat',
                                nilai: c.rusakBerat,
                                edit: edit,
                                controller: c,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _AngkaField(
                                label: 'Jumlah',
                                nilai: c.jumlah,
                                edit: edit,
                                controller: c,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const PdFieldLabel('Luas (M2)'),
                                  PdTextInput(
                                    controller: c.luasC,
                                    editable: edit,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const PdFieldLabel('Keterangan'),
                        PdTextInput(
                          controller: c.ketC,
                          editable: edit,
                          maxLines: 4,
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

/// Mode lihat: kotak angka. Mode ubah: stepper [-] n [+].
class _AngkaField extends StatelessWidget {
  final String label;
  final RxInt nilai;
  final bool edit;
  final DetailDampakController controller;

  const _AngkaField({
    required this.label,
    required this.nilai,
    required this.edit,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    // Obx sendiri di sini karena nilai.value dibaca di dalam widget ini.
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PdFieldLabel(label),
          edit
              ? PdStepper(
                  value: nilai.value,
                  onMinus: () => controller.ubahAngka(nilai, -1),
                  onPlus: () => controller.ubahAngka(nilai, 1),
                )
              : PdBox(child: Text('${nilai.value}', style: PdText.inter(13))),
        ],
      ),
    );
  }
}
