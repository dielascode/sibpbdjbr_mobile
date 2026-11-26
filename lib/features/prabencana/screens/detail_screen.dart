import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaDetailScreen extends StatefulWidget {
  final String program;
  final int id;

  const PrabencanaDetailScreen({
    super.key,
    required this.program,
    required this.id,
  });

  @override
  State<PrabencanaDetailScreen> createState() => _PrabencanaDetailScreenState();
}

class _PrabencanaDetailScreenState extends State<PrabencanaDetailScreen> {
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
      switch (widget.program) {
        case PrabencanaProgram.destana:
          final item = _dataController.destanas.where((e) => e.id == widget.id);
          return item.isEmpty ? _notFound() : _destana(context, item.first);
        case PrabencanaProgram.kencana:
          final item = _dataController.kencanas.where((e) => e.id == widget.id);
          return item.isEmpty ? _notFound() : _kencana(item.first);
        case PrabencanaProgram.pestana:
          final item = _dataController.pestanas.where((e) => e.id == widget.id);
          return item.isEmpty ? _notFound() : _pestana(item.first);
        case PrabencanaProgram.spab:
          final item = _dataController.spabs.where((e) => e.id == widget.id);
          return item.isEmpty ? _notFound() : _spab(context, item.first);
        default:
          return _notFound();
      }
    });
  }

  Widget _notFound() => PrabencanaPage(
    children: <Widget>[
      const PrabencanaTopBar(title: 'Detail Program'),
      Padding(
        padding: const EdgeInsets.all(16),
        child: _dataController.isLoading.value
            ? const Center(
                child: CircularProgressIndicator(color: prabencanaOrange),
              )
            : const PrabencanaEmpty(text: 'Data program tidak ditemukan.'),
      ),
    ],
  );

  Widget _footer() => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: prabencanaLine)),
      ),
      child: PrabencanaButton(
        label: 'Perbarui Data Operasional',
        icon: Icons.edit_outlined,
        onPressed: () => Get.toNamed<void>(
          PrabencanaRoutes.form,
          arguments: <String, dynamic>{
            'program': widget.program,
            'refId': widget.id,
          },
        ),
      ),
    ),
  );

  Widget _history(String program, int refId) {
    final items =
        _dataController.activities
            .where((a) => a.program == program && a.refId == refId)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return PrabencanaSection(
      title: 'Riwayat Kegiatan',
      icon: Icons.local_activity_outlined,
      child: items.isEmpty
          ? const PrabencanaEmpty(
              text: 'Belum ada riwayat kegiatan',
              subtitle: 'Catat aktivitas melalui tombol di bawah.',
            )
          : Column(
              children: <Widget>[
                for (final item in items) ...<Widget>[
                  PrabencanaActivityTile(activity: item, showProgram: false),
                  const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }

  Widget _destana(BuildContext context, PrabencanaDestana d) => PrabencanaPage(
    footer: _footer(),
    children: <Widget>[
      const PrabencanaTopBar(
        title: 'Detail Destana',
        subtitle: 'Desa/Kelurahan Tangguh Bencana',
      ),
      PrabencanaNavyHeader(
        title: d.village,
        subtitle: 'Kec. ${d.subdistrict}, Kab. Jember',
        badge: PrabencanaBadge.program(PrabencanaProgram.destana),
        meta:
            d.classification ??
            (d.sk.available ? 'SK Ketua Tersedia' : 'Belum ada SK'),
      ),
      PrabencanaSection(
        title: 'Identitas Destana',
        icon: Icons.apartment_rounded,
        child: PrabencanaCard(
          child: Column(
            children: <Widget>[
              PrabencanaInfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Ketua Destana',
                value: d.leader,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: PrabencanaInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Nomor telepon ketua',
                      value: d.phone,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: d.phone));
                      prabencanaMessage('Nomor telepon disalin: ${d.phone}');
                    },
                    child: const Text(
                      'Salin',
                      style: TextStyle(
                        color: Color(0xFFC26A00),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              PrabencanaInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Desa / Kecamatan / Kabupaten',
                value: '${d.village}, Kec. ${d.subdistrict}, Kab. Jember',
              ),
              PrabencanaInfoRow(
                icon: Icons.shield_outlined,
                label: 'Klasifikasi',
                value: d.classification ?? 'Belum tersedia',
              ),
            ],
          ),
        ),
      ),
      PrabencanaSection(
        title: 'Potensi Ancaman Bencana',
        icon: Icons.warning_amber_rounded,
        child: d.hazards.isEmpty
            ? const PrabencanaEmpty(text: 'Belum ada data ancaman')
            : Column(
                children: d.hazards
                    .map(
                      (hazard) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: PrabencanaCard(
                          child: Column(
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF1DE),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _hazardIcon(hazard.type),
                                      color: prabencanaOrange,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          hazard.type,
                                          style: const TextStyle(
                                            color: prabencanaInk,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (hazard.date != null)
                                          Text(
                                            'Dinilai ${PrabencanaStore.formatDate(hazard.date)}',
                                            style: const TextStyle(
                                              color: prabencanaMuted,
                                              fontSize: 9.5,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  PrabencanaBadge(
                                    label: hazard.risk == null
                                        ? 'Risiko belum dinilai'
                                        : 'Risiko ${hazard.risk}',
                                    background: _riskBackground(hazard.risk),
                                    foreground: _riskForeground(hazard.risk),
                                  ),
                                ],
                              ),
                              if (hazard.note != null &&
                                  hazard.note!.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 9),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    hazard.note!,
                                    style: const TextStyle(
                                      color: prabencanaMuted,
                                      fontSize: 10,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
      ),
      PrabencanaSection(
        title: 'Lokasi Destana',
        icon: Icons.map_outlined,
        child: PrabencanaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                d.address,
                style: const TextStyle(
                  color: prabencanaInk,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              PrabencanaButton(
                label: 'Lihat Rute di Google Maps',
                icon: Icons.navigation_rounded,
                navy: true,
                onPressed: () => _showGoogleMapsDialog(context, d),
              ),
            ],
          ),
        ),
      ),
      PrabencanaSection(
        title: 'Dokumen Destana',
        icon: Icons.description_outlined,
        child: _fileCard(d.sk, 'SK Ketua Destana', 'Salin Tautan SK'),
      ),
      _history(PrabencanaProgram.destana, d.id),
      const SizedBox(height: 28),
    ],
  );

  Widget _kencana(PrabencanaKencana k) => PrabencanaPage(
    footer: _footer(),
    children: <Widget>[
      const PrabencanaTopBar(
        title: 'Detail Kencana',
        subtitle: 'Kecamatan Tangguh Bencana',
      ),
      PrabencanaNavyHeader(
        title: k.activityName,
        subtitle: 'Kec. ${k.subdistrict}',
        badge: PrabencanaBadge.status(k.status),
        meta: k.date == null ? null : PrabencanaStore.formatDate(k.date),
      ),
      PrabencanaSection(
        title: 'Identitas',
        icon: Icons.apartment_rounded,
        child: PrabencanaCard(
          child: Column(
            children: <Widget>[
              PrabencanaInfoRow(
                icon: Icons.local_activity_outlined,
                label: 'Aktivitas',
                value: k.activityName,
              ),
              PrabencanaInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Kecamatan',
                value: k.subdistrict,
              ),
              PrabencanaInfoRow(
                icon: Icons.shield_outlined,
                label: 'Status',
                value: k.status,
              ),
            ],
          ),
        ),
      ),
      PrabencanaSection(
        title: 'Deskripsi Aktivitas',
        icon: Icons.description_outlined,
        child: PrabencanaCard(
          child: Text(
            k.description,
            style: const TextStyle(
              color: prabencanaInk,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ),
      ),
      PrabencanaSection(
        title: 'Informasi Kegiatan',
        child: PrabencanaCard(
          child: Column(
            children: <Widget>[
              PrabencanaInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Lokasi',
                value: k.location ?? 'Kec. ${k.subdistrict}',
              ),
              PrabencanaInfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Penanggung jawab',
                value: k.personInCharge ?? 'BPBD Kabupaten Jember',
              ),
            ],
          ),
        ),
      ),
      _history(PrabencanaProgram.kencana, k.id),
      const SizedBox(height: 28),
    ],
  );

  Widget _pestana(PrabencanaPestana p) => PrabencanaPage(
    footer: _footer(),
    children: <Widget>[
      const PrabencanaTopBar(
        title: 'Detail Pestana',
        subtitle: 'Pesantren Tangguh Bencana',
      ),
      PrabencanaNavyHeader(
        title: p.name,
        subtitle: '${p.village}, Kec. ${p.subdistrict}',
        badge: PrabencanaBadge.program(PrabencanaProgram.pestana),
        meta: p.status,
      ),
      PrabencanaSection(
        title: 'Identitas Pesantren',
        icon: Icons.apartment_rounded,
        child: PrabencanaCard(
          child: Column(
            children: <Widget>[
              PrabencanaInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Kecamatan / Desa',
                value: 'Kec. ${p.subdistrict} • ${p.village}',
              ),
              PrabencanaInfoRow(
                icon: Icons.map_outlined,
                label: 'Alamat lengkap',
                value: p.address,
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PrabencanaInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Kontak',
                      value: p.contact,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: p.contact));
                      prabencanaMessage('Kontak disalin: ${p.contact}');
                    },
                    child: const Text(
                      'Salin',
                      style: TextStyle(
                        color: Color(0xFFC26A00),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              PrabencanaInfoRow(
                icon: Icons.shield_outlined,
                label: 'Status',
                value: p.status,
              ),
            ],
          ),
        ),
      ),
      PrabencanaSection(
        title: 'Deskripsi',
        child: PrabencanaCard(
          child: Text(
            p.description,
            style: const TextStyle(
              color: prabencanaInk,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ),
      ),
      _history(PrabencanaProgram.pestana, p.id),
      const SizedBox(height: 28),
    ],
  );

  Widget _spab(BuildContext context, PrabencanaSpab s) {
    final institutionLabel = _dataController.masterData.value.institutionLabel(
      s.institution,
    );

    return PrabencanaPage(
      footer: _footer(),
      children: <Widget>[
        const PrabencanaTopBar(
          title: 'Detail SPAB',
          subtitle: 'Satuan Pendidikan Aman Bencana',
        ),
        PrabencanaNavyHeader(
          title: s.name,
          subtitle: '${s.village}, Kec. ${s.subdistrict}',
          badge: PrabencanaBadge.level(s.level),
          meta: s.active ? 'Operasional aktif' : 'Operasional nonaktif',
        ),
        PrabencanaSection(
          title: 'Identitas Satuan Pendidikan',
          icon: Icons.apartment_rounded,
          child: PrabencanaCard(
            child: Column(
              children: <Widget>[
                PrabencanaInfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Kecamatan / Desa',
                  value: 'Kec. ${s.subdistrict} • ${s.village}',
                ),
                PrabencanaInfoRow(
                  icon: Icons.map_outlined,
                  label: 'Alamat',
                  value: s.address,
                ),
                PrabencanaInfoRow(
                  icon: Icons.account_balance_outlined,
                  label: 'Institusi pembina',
                  value: institutionLabel,
                ),
                PrabencanaInfoRow(
                  icon: Icons.school_outlined,
                  label: 'Jenjang pendidikan',
                  value: s.educationLevel,
                ),
                PrabencanaInfoRow(
                  icon: Icons.description_outlined,
                  label: 'Deskripsi',
                  value: s.description,
                ),
              ],
            ),
          ),
        ),
        PrabencanaSection(
          title: 'Tingkat Kesiapsiagaan SPAB',
          child: PrabencanaCard(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    PrabencanaBadge.level(s.level),
                    const Spacer(),
                    Text(
                      'Status operasional: ${s.active ? 'Aktif' : 'Nonaktif'}',
                      style: const TextStyle(
                        color: prabencanaMuted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    for (final level in <String>[
                      'TANGGAP',
                      'TANGKAS',
                      'TANGGUH',
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Column(
                            children: <Widget>[
                              Container(
                                height: 7,
                                decoration: BoxDecoration(
                                  color:
                                      _levelIndex(s.level) >= _levelIndex(level)
                                      ? prabencanaOrange
                                      : prabencanaLine,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                level,
                                style: const TextStyle(
                                  color: prabencanaMuted,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        PrabencanaSection(
          title: 'Video SPAB',
          icon: Icons.play_circle_outline_rounded,
          child: s.youtubeUrl == null || s.youtubeUrl!.isEmpty
              ? const PrabencanaEmpty(
                  text: 'Video belum tersedia',
                  subtitle: 'Tautan YouTube belum diisi.',
                )
              : PrabencanaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      Container(
                        height: 135,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: prabencanaNavy,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                        ),
                        child: const Center(
                          child: CircleAvatar(
                            radius: 27,
                            backgroundColor: prabencanaOrange,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Video dokumentasi SPAB',
                              style: TextStyle(
                                color: prabencanaInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              s.youtubeUrl!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: prabencanaMuted,
                                fontSize: 9.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            PrabencanaButton(
                              label: 'Salin Tautan Video',
                              icon: Icons.copy_rounded,
                              navy: true,
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: s.youtubeUrl!),
                                );
                                prabencanaMessage(
                                  'Tautan video YouTube berhasil disalin.',
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        PrabencanaSection(
          title: 'Jumlah Peserta Kegiatan',
          icon: Icons.groups_outlined,
          child: s.participants == null
              ? const PrabencanaEmpty(text: 'Belum ada data peserta')
              : PrabencanaCard(
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _participantMetric(
                              'Siswa',
                              s.participants!.siswa,
                            ),
                          ),
                          Expanded(
                            child: _participantMetric(
                              'Guru',
                              s.participants!.guru,
                            ),
                          ),
                          Expanded(
                            child: _participantMetric(
                              'Tendik',
                              s.participants!.tendik,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24, color: prabencanaLine),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text(
                            'Total (Siswa + Guru + Tendik)',
                            style: TextStyle(
                              color: prabencanaMuted,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            '${s.participants!.total}',
                            style: const TextStyle(
                              color: prabencanaOrange,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
        PrabencanaSection(
          title: 'Dokumen SPAB',
          icon: Icons.description_outlined,
          child: _documentsSection(s),
        ),
        _history(PrabencanaProgram.spab, s.id),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _fileCard(
    PrabencanaFileInfo file,
    String label,
    String buttonLabel,
  ) => PrabencanaCard(
    child: Column(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.picture_as_pdf_outlined,
                color: prabencanaRed,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    file.name,
                    style: const TextStyle(
                      color: prabencanaInk,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    file.available
                        ? <String?>[
                            file.number == null ? null : 'No. ${file.number}',
                            file.date == null
                                ? null
                                : 'Diperbarui ${PrabencanaStore.formatDate(file.date)}',
                            file.format,
                          ].whereType<String>().join(' • ')
                        : '$label belum tersedia',
                    style: const TextStyle(
                      color: prabencanaMuted,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            PrabencanaBadge(
              label: file.available ? 'Tersedia' : 'Belum ada',
              background: file.available
                  ? const Color(0xFFE4F4EA)
                  : prabencanaBg,
              foreground: file.available ? prabencanaGreen : prabencanaMuted,
            ),
          ],
        ),
        const SizedBox(height: 12),
        PrabencanaButton(
          label: buttonLabel,
          icon: Icons.copy_rounded,
          navy: true,
          onPressed: file.available && file.url != null
              ? () async {
                  await Clipboard.setData(ClipboardData(text: file.url!));
                  prabencanaMessage('Tautan dokumen disalin ke clipboard.');
                }
              : null,
        ),
      ],
    ),
  );

  Widget _documentsSection(PrabencanaSpab spab) => Column(
    children: <Widget>[
      if (spab.documents.isEmpty)
        const PrabencanaEmpty(text: 'Belum ada dokumen')
      else
        ...spab.documents.map(
          (document) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: PrabencanaCard(
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8EEF7),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: prabencanaNavy,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          document.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: prabencanaInk,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${document.kind} • ${PrabencanaStore.formatDate(document.uploaded)}',
                          style: const TextStyle(
                            color: prabencanaMuted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (document.url != null)
                    IconButton(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: document.url!),
                        );
                        prabencanaMessage('Tautan dokumen berhasil disalin.');
                      },
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: prabencanaNavy,
                        size: 19,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Future<void> _showGoogleMapsDialog(
    BuildContext context,
    PrabencanaDestana d,
  ) async {
    final destination = (d.latitude != null && d.longitude != null)
        ? '${d.latitude},${d.longitude}'
        : Uri.encodeComponent('${d.village}, ${d.subdistrict}, Jember');
    final link =
        'https://www.google.com/maps/dir/?api=1&destination=$destination';
    await Get.dialog<void>(
      AlertDialog(
        title: const Text('Rute Google Maps'),
        content: Text(
          'Tautan arah menuju ${d.village}, Kec. ${d.subdistrict} siap disalin.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              Get.back<void>();
              prabencanaMessage('Tautan rute berhasil disalin.');
            },
            child: const Text('Salin tautan'),
          ),
        ],
      ),
    );
  }

  Widget _participantMetric(String label, int value) => Column(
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

  IconData _hazardIcon(String type) {
    switch (type.toLowerCase()) {
      case 'banjir':
      case 'abrasi':
        return Icons.waves_rounded;
      case 'tanah longsor':
        return Icons.landscape_outlined;
      case 'angin kencang':
        return Icons.air_rounded;
      case 'kekeringan':
        return Icons.wb_sunny_outlined;
      case 'kebakaran':
        return Icons.local_fire_department_outlined;
      case 'gempa bumi':
        return Icons.vibration_rounded;
      default:
        return Icons.warning_amber_rounded;
    }
  }

  Color _riskBackground(String? risk) {
    switch (risk) {
      case 'Rendah':
        return const Color(0xFFD6F0DF);
      case 'Sedang':
        return const Color(0xFFFFF4CC);
      case 'Tinggi':
        return const Color(0xFFFDECEC);
      default:
        return prabencanaBg;
    }
  }

  Color _riskForeground(String? risk) {
    switch (risk) {
      case 'Rendah':
        return const Color(0xFF176B3A);
      case 'Sedang':
        return const Color(0xFF8A6500);
      case 'Tinggi':
        return prabencanaRed;
      default:
        return prabencanaMuted;
    }
  }

  int _levelIndex(String level) {
    switch (level.toUpperCase()) {
      case 'TANGGUH':
        return 2;
      case 'TANGKAS':
        return 1;
      default:
        return 0;
    }
  }
}
