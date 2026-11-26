import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaActivityDetailScreen extends StatefulWidget {
  final int id;
  const PrabencanaActivityDetailScreen({super.key, required this.id});

  @override
  State<PrabencanaActivityDetailScreen> createState() =>
      _PrabencanaActivityDetailScreenState();
}

class _PrabencanaActivityDetailScreenState
    extends State<PrabencanaActivityDetailScreen> {
  PrabencanaDataController get _dataController =>
      Get.find<PrabencanaDataController>();

  @override
  void initState() {
    super.initState();
    if (!_dataController.hasLoaded) {
      _dataController.loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activity = _dataController.findActivityById(widget.id);
      if (activity == null) {
        return PrabencanaPage(
          children: <Widget>[
            const PrabencanaTopBar(title: 'Detail Aktivitas'),
            Padding(
              padding: const EdgeInsets.all(16),
              child: _dataController.isLoading.value
                  ? const Center(
                      child: CircularProgressIndicator(color: prabencanaOrange),
                    )
                  : const PrabencanaEmpty(text: 'Aktivitas tidak ditemukan'),
            ),
          ],
        );
      }

      return PrabencanaPage(
        children: <Widget>[
          PrabencanaTopBar(
            title: 'Detail Aktivitas',
            subtitle:
                '${activity.program} • ${_dataController.programName(activity.program, activity.refId)}',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PrabencanaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      PrabencanaBadge.program(activity.program),
                      const Spacer(),
                      PrabencanaBadge.status(activity.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    activity.name,
                    style: const TextStyle(
                      color: prabencanaInk,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  PrabencanaInfoRow(
                    icon: Icons.access_time_rounded,
                    label: 'Tanggal & waktu',
                    value:
                        '${PrabencanaStore.formatDate(activity.date)}${activity.time == null ? '' : ', ${activity.time} WIB'}',
                  ),
                  PrabencanaInfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: activity.location,
                  ),
                  if (activity.type != null)
                    PrabencanaInfoRow(
                      icon: Icons.description_outlined,
                      label: 'Jenis kegiatan',
                      value: activity.type!,
                    ),
                  PrabencanaInfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Petugas pencatat',
                    value: activity.officer ?? 'BPBD Kabupaten Jember',
                  ),
                ],
              ),
            ),
          ),
          PrabencanaSection(
            title: 'Deskripsi',
            child: PrabencanaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    activity.description,
                    style: const TextStyle(
                      color: prabencanaInk,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                  if (activity.result != null) ...<Widget>[
                    const SizedBox(height: 13),
                    const Text(
                      'Hasil / catatan',
                      style: TextStyle(
                        color: prabencanaMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.result!,
                      style: const TextStyle(
                        color: prabencanaInk,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          PrabencanaSection(
            title: 'Peserta',
            icon: Icons.groups_outlined,
            child: activity.spabParticipants != null
                ? PrabencanaCard(
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _metric(
                                'Siswa',
                                activity.spabParticipants!.siswa,
                              ),
                            ),
                            Expanded(
                              child: _metric(
                                'Guru',
                                activity.spabParticipants!.guru,
                              ),
                            ),
                            Expanded(
                              child: _metric(
                                'Tendik',
                                activity.spabParticipants!.tendik,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22, color: prabencanaLine),
                        Text(
                          'Total ${activity.spabParticipants!.total} peserta',
                          style: const TextStyle(
                            color: prabencanaInk,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  )
                : activity.participants != null
                ? PrabencanaCard(
                    child: Text(
                      '${activity.participants} peserta${activity.volunteers == null ? '' : ' • ${activity.volunteers} relawan'}',
                      style: const TextStyle(
                        color: prabencanaInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : const PrabencanaEmpty(text: 'Belum ada data peserta'),
          ),
          PrabencanaSection(
            title: 'Dokumentasi',
            icon: Icons.image_outlined,
            child: activity.documents > 0
                ? GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activity.documents,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) => InkWell(
                      onTap: () => prabencanaMessage(
                        'Lampiran tersimpan pada modul ${activity.program}.',
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EEF7),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: prabencanaNavy,
                          size: 24,
                        ),
                      ),
                    ),
                  )
                : const PrabencanaEmpty(text: 'Belum ada dokumentasi'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
            child: PrabencanaButton(
              label: 'Salin Ringkasan Laporan',
              icon: Icons.copy_rounded,
              outline: true,
              onPressed: () async {
                final summary =
                    '${activity.program} - ${activity.name}\n'
                    'Tanggal: ${PrabencanaStore.formatDate(activity.date)}\n'
                    'Lokasi: ${activity.location}\n'
                    'Status: ${activity.status}\n'
                    'Deskripsi: ${activity.description}';
                await Clipboard.setData(ClipboardData(text: summary));
                prabencanaMessage('Ringkasan laporan disalin ke clipboard.');
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _metric(String label, int value) => Column(
    children: <Widget>[
      Text(
        value.toString(),
        style: const TextStyle(
          color: prabencanaNavy,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: prabencanaMuted, fontSize: 9.5),
      ),
    ],
  );
}
