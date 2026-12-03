import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../models/trc_models.dart';
import '../services/trc_actions.dart';
import '../services/trc_store.dart';
import '../widgets/trc_widgets.dart';

String _taskNoFromArgs() {
  final dynamic args = Get.arguments;
  if (args is Map) return args['taskNo']?.toString() ?? args['id']?.toString() ?? '';
  return '';
}

String _display(dynamic value, {String unit = ''}) => value == null || value.toString().isEmpty ? 'Belum diketahui' : '$value$unit';

class TrcDetailScreen extends StatelessWidget {
  const TrcDetailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final TrcTask task = store.task(_taskNoFromArgs());
    final bool accepted = task.state >= 0;
    Future<void> accept() async {
      final bool ok = await store.advance(task.no, 0);
      if (ok) Get.toNamed<void>(TrcRoutes.active, arguments: <String, dynamic>{'taskNo': task.no});
    }
    return TrcPage(
      title: 'Detail Tugas',
      subtitle: task.no,
      onBack: () => Get.back<void>(),
      trailing: IconButton(onPressed: trcCallPusdalops, icon: const Icon(Icons.phone_outlined, color: TrcPalette.navy)),
      footer: accepted
          ? TrcButton(label: 'Buka Tugas Aktif', icon: Icons.chevron_right_rounded, onPressed: () => Get.toNamed<void>(TrcRoutes.active, arguments: <String, dynamic>{'taskNo': task.no}))
          : Column(children: <Widget>[
              TrcButton(label: 'Konfirmasi Menerima Penugasan', icon: Icons.check_rounded, variant: TrcButtonVariant.orange, onPressed: () => _confirmAccept(context, accept)),
              const SizedBox(height: 8),
              TrcButton(label: 'Hubungi Pusdalops', icon: Icons.phone_outlined, variant: TrcButtonVariant.ghost, onPressed: trcCallPusdalops),
            ]),
      children: <Widget>[
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: TrcPalette.navy, borderRadius: BorderRadius.circular(17)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Row(children: <Widget>[TrcStatusPill(label: store.stateLabel(task), tone: task.state < 0 ? 'orange' : 'blue'), const Spacer(), Text(store.formatTime(task.assignedAt), style: trcText(size: 10.5, color: Colors.white70))]),
          const SizedBox(height: 9),
          Text(task.type, style: trcText(size: 23, weight: FontWeight.w900, color: Colors.white)),
          Text('Desa ${task.village}, Kecamatan ${task.district}', style: trcText(size: 12, color: Colors.white.withOpacity(.8))),
        ])),
        const TrcSectionTitle('Informasi penugasan'),
        TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
          TrcKeyValue(label: 'Nomor laporan', value: task.no),
          TrcKeyValue(label: 'Nomor penugasan', value: task.assignmentNo),
          TrcKeyValue(label: 'Jenis kejadian', value: task.type),
          TrcKeyValue(label: 'Laporan diterima', value: store.formatDateTime(task.receivedAt)),
          TrcKeyValue(label: 'Waktu penugasan', value: store.formatDateTime(task.assignedAt)),
          TrcKeyValue(label: 'Pemberi tugas', value: task.assigner),
          Row(children: <Widget>[Expanded(child: Text('Prioritas', style: trcText(size: 12, color: TrcPalette.muted))), TrcStatusPill(label: task.priority, tone: trcPriorityTone(task.priority))]),
        ])),

        const TrcSectionTitle('Anggota Tim TRC'),
        if (task.members.isEmpty)
          const TrcCard(
            child: Text('Data anggota tim belum tersedia.'),
          )
        else
          TrcCard(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            child: Column(
              children: task.members.map((Map<String, dynamic> member) {
                final String name =
                    member['name']?.toString() ?? 'Nama tidak tersedia';
                final String position =
                    member['position']?.toString() ?? '';
                final String role =
                    member['role']?.toString() ?? '';
                final String phone =
                    member['phone_number']?.toString() ?? '';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: TrcPalette.navy.withOpacity(.08),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: TrcPalette.navy,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              name,
                              style: trcText(
                                size: 12.5,
                                weight: FontWeight.w800,
                                color: TrcPalette.navy,
                              ),
                            ),
                            if (position.isNotEmpty)
                              Text(
                                position,
                                style: trcText(
                                  size: 10.5,
                                  color: TrcPalette.muted,
                                ),
                              ),
                            if (role.isNotEmpty)
                              Text(
                                'Role: $role',
                                style: trcText(
                                  size: 10,
                                  color: TrcPalette.muted,
                                ),
                              ),
                            if (phone.isNotEmpty)
                              Text(
                                'Telepon: $phone',
                                style: trcText(
                                  size: 10.5,
                                  color: TrcPalette.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

        TrcNotice(tone: 'amber', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text('INSTRUKSI PUSDALOPS', style: trcText(size: 10, weight: FontWeight.w900, color: const Color(0xFF9A4D00))), const SizedBox(height: 4), Text(task.instruction)])),
        const TrcSectionTitle('Lokasi kejadian'),
        TrcMapPreview(available: task.hasCoordinates),
        TrcCard(margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
          TrcKeyValue(label: 'Desa', value: task.village),
          TrcKeyValue(label: 'Kecamatan', value: task.district),
          TrcKeyValue(label: 'Alamat', value: task.address),
          TrcInfoRow(icon: Icons.location_on_outlined, title: 'Titik koordinat', subtitle: task.hasCoordinates ? '${task.latitude}, ${task.longitude}' : 'Belum terverifikasi', onTap: () => Get.toNamed<void>(TrcRoutes.coordinates, arguments: <String, dynamic>{'taskNo': task.no})),
        ])),
        const TrcSectionTitle('Ringkasan lapangan'),
        TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
          TrcInfoRow(icon: Icons.groups_outlined, title: 'Dampak sementara', subtitle: '${_display(task.impact['kk'], unit: ' KK')} • ${_display(task.impact['jiwa'], unit: ' jiwa')}', onTap: () => Get.toNamed<void>(TrcRoutes.impact, arguments: <String, dynamic>{'taskNo': task.no})),
          TrcInfoRow(icon: trcTypeIcon(task.type), title: 'Kondisi awal kejadian', subtitle: task.initialCondition['summary']?.toString() ?? '', onTap: () => Get.toNamed<void>(TrcRoutes.initialCondition, arguments: <String, dynamic>{'taskNo': task.no})),
        ])),
        const SizedBox(height: 9),
        Wrap(spacing: 7, runSpacing: 7, children: <Widget>[
          TrcStatusPill(label: 'Data ${task.impactStatus}', tone: 'amber'),
          if (task.impact['meninggal'] == 0) const TrcStatusPill(label: 'Meninggal: 0 (sementara)'),
          if (task.impact['luka'] != null) TrcStatusPill(label: 'Luka: ${task.impact['luka']}'),
        ]),
        if (task.state >= 3) ...[
          TrcSectionTitle(
            'Kebutuhan tim',
            trailing: TextButton(
              onPressed: () => Get.toNamed<void>(
                TrcRoutes.needs,
                arguments: <String, dynamic>{'taskNo': task.no},
              ),
              child: Text(
                'Lihat detail',
                style: trcText(
                  size: 11.5,
                  weight: FontWeight.w800,
                  color: TrcPalette.brand,
                ),
              ),
            ),
          ),
          if (task.needs.isEmpty)
            const TrcCard(
              child: Text('Belum ada kebutuhan yang diajukan.'),
            )
          else
            ...task.needs.map(
              (TrcNeed need) => TrcCard(
                margin: const EdgeInsets.only(bottom: 8),
                onTap: () => Get.toNamed<void>(
                  TrcRoutes.needs,
                  arguments: <String, dynamic>{'taskNo': task.no},
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            need.name,
                            style: trcText(
                              size: 12.5,
                              weight: FontWeight.w800,
                              color: TrcPalette.navy,
                            ),
                          ),
                          Text(
                            '${need.quantity} ${need.unit}',
                            style: trcText(
                              size: 11,
                              color: TrcPalette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TrcStatusPill(
                      label: need.status,
                      tone: trcNeedTone(need.status),
                    ),
                  ],
                ),
              ),
            ),
          const TrcNotice(
            tone: 'navy',
            child: Text(
              'Tim Lapangan mengajukan kebutuhan, memantau persiapan dan distribusi, '
              'serta mengonfirmasi jumlah barang yang benar-benar diterima. '
              'Persiapan dan distribusi dikelola Admin Logistik.',
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmAccept(BuildContext context, Future<void> Function() onConfirm) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) => _ConfirmSheet(title: 'Terima penugasan ini?', body: 'Setelah diterima, status menjadi Tugas Aktif dan status dapat diperbarui untuk koordinasi. Penerimaan tugas belum berarti tiba di lokasi.', confirmLabel: 'Ya, Terima', onConfirm: onConfirm),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.title, required this.body, required this.confirmLabel, required this.onConfirm});
  final String title;
  final String body;
  final String confirmLabel;
  final Future<void> Function() onConfirm;
  @override
  Widget build(BuildContext context) => SafeArea(child: Container(padding: const EdgeInsets.fromLTRB(20, 12, 20, 22), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: TrcPalette.line, borderRadius: BorderRadius.circular(4)))),
        const SizedBox(height: 14),
        Text(title, style: trcText(size: 17, weight: FontWeight.w900, color: TrcPalette.navy)),
        const SizedBox(height: 7),
        Text(body, style: trcText(size: 12, color: TrcPalette.muted, height: 1.5)),
        const SizedBox(height: 18),
        Row(children: <Widget>[Expanded(child: TrcButton(label: 'Batal', variant: TrcButtonVariant.ghost, onPressed: () => Get.back<void>())), const SizedBox(width: 9), Expanded(child: TrcButton(label: confirmLabel, variant: TrcButtonVariant.orange, onPressed: () async { Get.back<void>(); await onConfirm(); }))]),
      ])));
}

class TrcCoordinatesScreen extends StatelessWidget {
  const TrcCoordinatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final TrcTask task = store.task(_taskNoFromArgs());
    final bool available = task.hasCoordinates;
    final String coords = available ? '${task.latitude}, ${task.longitude}' : '';
    return TrcPage(title: 'Titik Koordinat', subtitle: '${task.no} • ${task.type}', onBack: () => Get.back<void>(),
      footer: Column(children: <Widget>[
        Row(children: <Widget>[Expanded(child: TrcButton(label: 'Salin Koordinat', icon: Icons.copy_rounded, variant: TrcButtonVariant.ghost, enabled: available, onPressed: () => trcCopy(coords, successMessage: 'Koordinat disalin.'))), const SizedBox(width: 8), Expanded(child: TrcButton(label: 'Google Maps', icon: Icons.open_in_new_rounded, variant: TrcButtonVariant.ghost, enabled: available, onPressed: () => trcOpenMaps(store.googleMapsView(task))))]),
        const SizedBox(height: 8),
        TrcButton(label: 'Navigasi ke Lokasi', icon: Icons.navigation_rounded, variant: TrcButtonVariant.orange, enabled: available, onPressed: () => trcOpenMaps(store.googleMapsNavigation(task))),
      ]),
      children: <Widget>[
        TrcMapPreview(available: available, height: 240, showTeam: store.currentPosition.value != null, label: available ? 'Pin lokasi kejadian' : null),
        if (available) ...<Widget>[
          TrcCard(margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
            TrcKeyValue(label: 'Latitude', value: task.latitude.toString()),
            TrcKeyValue(label: 'Longitude', value: task.longitude.toString()),
            TrcKeyValue(label: 'Akurasi', value: task.accuracy),
            TrcKeyValue(label: 'Desa', value: task.village),
            TrcKeyValue(label: 'Kecamatan', value: task.district),
            TrcKeyValue(label: 'Alamat', value: task.address),
          ])),
          const TrcNotice(tone: 'amber', child: Text('Koordinat pada data contoh ini bukan koordinat resmi BPBD. Verifikasi lokasi sebelum digunakan untuk operasi.')),
        ] else TrcNotice(tone: 'amber', child: Text('Titik koordinat belum tersedia. Lokasi belum terverifikasi; konfirmasi ke Pusdalops sebelum berangkat. Alamat tercatat: ${task.address}.')),
      ],
    );
  }
}

class TrcImpactScreen extends StatelessWidget {
  const TrcImpactScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final TrcTask task = store.task(_taskNoFromArgs());
    final Map<String, dynamic> impact = task.impact;
    Widget group(String title, List<(String, String)> rows) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      TrcSectionTitle(title),
      TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: rows.map((row) => TrcKeyValue(label: row.$1, value: _display(impact[row.$2], unit: row.$2 == 'kk' ? ' KK' : row.$2 == 'jiwa' || row.$2 == 'meninggal' || row.$2 == 'luka' || row.$2 == 'hilang' || row.$2 == 'selamat' || row.$2 == 'pengungsi' ? ' orang' : ''))).toList())),
    ]);
    return TrcPage(title: 'Dampak Sementara', subtitle: '${task.no} • ${task.type}', onBack: () => Get.back<void>(), children: <Widget>[
      TrcNotice(tone: 'amber', child: Text('Status data: ${task.impactStatus}. Data awal bukan data final dan dapat berubah setelah verifikasi.')),
      group('A. Korban', <(String, String)>[('Meninggal', 'meninggal'), ('Luka-luka', 'luka'), ('Hilang', 'hilang'), ('Selamat / dievakuasi', 'selamat')]),
      group('B. Penduduk terdampak', <(String, String)>[('Kepala keluarga', 'kk'), ('Jumlah jiwa', 'jiwa'), ('Lansia', 'lansia'), ('Anak-anak', 'anak'), ('Balita', 'balita'), ('Penyandang disabilitas', 'disabilitas'), ('Ibu hamil', 'hamil')]),
      group('C. Kerusakan', <(String, String)>[('Rumah rusak ringan', 'rr'), ('Rumah rusak sedang', 'rs'), ('Rumah rusak berat', 'rb'), ('Fasilitas umum', 'fasum'), ('Infrastruktur', 'infra')]),
      group('D. Pengungsian', <(String, String)>[('Jumlah pengungsi', 'pengungsi'), ('Lokasi pengungsian', 'lokPengungsi'), ('Kebutuhan mendesak', 'mendesak')]),
      Padding(padding: const EdgeInsets.only(top: 12), child: Text('“Belum diketahui” berarti data belum tersedia atau belum terverifikasi. Perbarui melalui Laporan Situasi.', style: trcText(size: 10.5, color: TrcPalette.muted, height: 1.45))),
    ]);
  }
}

class TrcInitialConditionScreen extends StatelessWidget {
  const TrcInitialConditionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final TrcTask task = store.task(_taskNoFromArgs());
    final Map<String, dynamic> condition = task.initialCondition;
    final List<Map<String, dynamic>> special = (condition['special'] as List<dynamic>? ?? <dynamic>[]).whereType<Map>().map((Map e) => Map<String, dynamic>.from(e)).toList();
    return TrcPage(title: 'Kondisi Awal Kejadian', subtitle: '${task.no} • ${task.type}', onBack: () => Get.back<void>(), children: <Widget>[
      TrcCard(child: Row(children: <Widget>[Container(width: 42, height: 42, decoration: BoxDecoration(color: TrcPalette.navy, borderRadius: BorderRadius.circular(12)), child: Icon(trcTypeIcon(task.type), color: Colors.white)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text('Jenis bencana', style: trcText(size: 10.5, color: TrcPalette.muted)), Text(task.type, style: trcText(size: 15, weight: FontWeight.w900, color: TrcPalette.navy))]))])),
      const TrcSectionTitle('Kronologi'),
      TrcCard(child: Text(condition['chronology']?.toString() ?? 'Belum ada kronologi awal.', style: trcText(size: 12.5, color: TrcPalette.navy, height: 1.5))),
      const TrcSectionTitle('Waktu & sumber'),
      TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
        TrcKeyValue(label: 'Waktu kejadian', value: store.formatDateTime(condition['time']?.toString())),
        TrcKeyValue(label: 'Laporan diterima', value: store.formatDateTime(task.receivedAt)),
        TrcKeyValue(label: 'Sumber informasi', value: condition['source']?.toString()),
      ])),
      const TrcSectionTitle('Kondisi lapangan'),
      TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
        TrcKeyValue(label: 'Cuaca', value: condition['weather']?.toString()),
        TrcKeyValue(label: 'Lingkungan', value: condition['environment']?.toString()),
        TrcKeyValue(label: 'Medan', value: condition['terrain']?.toString()),
        TrcKeyValue(label: 'Akses menuju lokasi', value: condition['access']?.toString()),
        TrcKeyValue(label: 'Masyarakat sekitar', value: condition['community']?.toString()),
        TrcKeyValue(label: 'Potensi bahaya lanjutan', value: condition['potential']?.toString(), valueColor: TrcPalette.red),
      ])),
      TrcSectionTitle('Khusus ${task.type}'),
      TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: special.map((Map<String, dynamic> row) => TrcKeyValue(label: row['label']?.toString() ?? '', value: row['value']?.toString())).toList())),
      const TrcSectionTitle('Catatan Pusdalops'),
      TrcNotice(tone: 'amber', child: Text(task.instruction)),
      const TrcSectionTitle('Dokumentasi awal'),
      Container(height: 95, decoration: BoxDecoration(color: TrcPalette.soft, border: Border.all(color: TrcPalette.line), borderRadius: BorderRadius.circular(14)), alignment: Alignment.center, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[const Icon(Icons.image_outlined, color: TrcPalette.muted), const SizedBox(height: 5), Text('Belum ada dokumentasi awal dari pelapor', style: trcText(size: 11, color: TrcPalette.muted))])),
    ]);
  }
}

class TrcNeedsScreen extends StatelessWidget {
  const TrcNeedsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final TrcTask task = store.task(_taskNoFromArgs());
      final List<(String, String, List<String>)> groups =
        <(String, String, List<String>)>[
      (
        'A. Diidentifikasi tim lapangan',
        'Kebutuhan sudah dicatat oleh tim, tetapi belum diajukan.',
        <String>[TrcNeedStatus.identified],
      ),
      (
        'B. Diajukan ke Admin Logistik',
        'Menunggu Admin Logistik memproses permintaan.',
        <String>[
          TrcNeedStatus.submitted,
          TrcNeedStatus.waitingApproval,
          TrcNeedStatus.approved,
        ],
      ),
      (
        'C. Ditolak',
        'Periksa catatan penolakan dan ajukan kembali bila diperlukan.',
        <String>[TrcNeedStatus.rejected],
      ),
      (
        'D. Sedang disiapkan',
        'Admin Logistik sedang menyiapkan barang.',
        <String>[TrcNeedStatus.prepared],
      ),
      (
        'E. Sudah didistribusikan',
        'Barang sudah disalurkan. Konfirmasikan jumlah yang benar-benar diterima.',
        <String>[TrcNeedStatus.distributed],
      ),
      (
        'F. Sudah diterima',
        'Penerimaan barang telah dikonfirmasi oleh tim TRC.',
        <String>[TrcNeedStatus.received],
      ),
    ];
    return TrcPage(
      title: 'Kebutuhan Tim',
      subtitle: '${task.no} • ${task.type}',
      onBack: () => Get.back<void>(),
      footer: TrcButton(
        label: 'Ajukan Kebutuhan',
        icon: Icons.add_rounded,
        variant: TrcButtonVariant.orange,
        onPressed: () => Get.toNamed<void>(TrcRoutes.request, arguments: <String, dynamic>{'taskNo': task.no}),
      ),
      children: <Widget>[
        const TrcNotice(tone: 'navy', child: Text('Tim Lapangan hanya mengajukan, memantau status, dan mengonfirmasi penerimaan. Persetujuan dan stok dikelola bagian Logistik.')),
        Obx(() {
          // Membaca ulang model dari RxList setiap kali kebutuhan diperbarui.
          final TrcTask current = store.task(task.no);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: groups.map((group) {
              final List<TrcNeed> items = current.needs.where((TrcNeed n) => group.$3.contains(n.status)).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TrcSectionTitle(group.$1, trailing: Text('${items.length}', style: trcText(size: 11, color: TrcPalette.muted))),
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(group.$2, style: trcText(size: 10.5, color: TrcPalette.muted))),
                  if (items.isEmpty)
                    Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(border: Border.all(color: TrcPalette.line), borderRadius: BorderRadius.circular(12)), child: Center(child: Text('Tidak ada', style: trcText(size: 11.5, color: TrcPalette.muted))))
                  else
                    ...items.map((TrcNeed need) => _NeedCard(task: current, need: need)),
                ],
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({required this.task, required this.need});
  final TrcTask task;
  final TrcNeed need;
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    return TrcCard(margin: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text(need.name, style: trcText(size: 13, weight: FontWeight.w900, color: TrcPalette.navy)), Text('${need.category} • Prioritas ${need.priority}', style: trcText(size: 10.5, color: TrcPalette.muted))])), TrcStatusPill(label: need.status, tone: trcNeedTone(need.status))]),
      const SizedBox(height: 12),
      Row(children: <Widget>[
        _NeedMetric(label: 'Diajukan', value: need.status == TrcNeedStatus.identified ? '—' : '${need.quantity}'),
        const SizedBox(width: 5), _NeedMetric(label: 'Disetujui', value: '${need.approved ?? '—'}'),
        const SizedBox(width: 5), _NeedMetric(label: 'Disiapkan', value: '${need.prepared ?? '—'}'),
        const SizedBox(width: 5), _NeedMetric(label: 'Diterima', value: '${need.received ?? '—'}'),
      ]),
      const SizedBox(height: 5),
      Text('Satuan: ${need.unit}', style: trcText(size: 10.5, color: TrcPalette.muted)),
      if (need.location != null && need.location!.isNotEmpty)
        TrcKeyValue(label: 'Lokasi penggunaan', value: need.location),
      if (need.neededAt != null && need.neededAt!.isNotEmpty)
        TrcKeyValue(label: 'Waktu kebutuhan', value: need.neededAt),
      if (need.attachments.isNotEmpty)
        TrcKeyValue(label: 'Dokumentasi pengajuan', value: '${need.attachments.length} foto'),
      if (need.approved != null && need.approved! < need.quantity) Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFFFF7E5), borderRadius: BorderRadius.circular(9)), child: Text('Disetujui lebih sedikit: selisih ${need.quantity - need.approved!} ${need.unit} dari yang diajukan.', style: trcText(size: 10.5, weight: FontWeight.w700, color: const Color(0xFF946200)))),
      const SizedBox(height: 7),
      Text.rich(TextSpan(style: trcText(size: 11.5, color: TrcPalette.muted), children: <InlineSpan>[TextSpan(text: 'Alasan: ', style: trcText(size: 11.5, weight: FontWeight.w800, color: TrcPalette.navy)), TextSpan(text: need.reason)])),
      if (need.note != null) Text('Catatan status: ${need.note}', style: trcText(size: 10.5, color: TrcPalette.muted)),
      if (need.followUp != null) Text('Tindak lanjut: ${need.followUp}', style: trcText(size: 10.5, color: TrcPalette.muted)),
      const Divider(height: 18, color: TrcPalette.line),
      ...need.logs.map((Map<String, dynamic> log) => Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('• ${log['status']} — ${store.formatDateTime(log['at']?.toString())}${log['note'] == null ? '' : ' (${log['note']})'}', style: trcText(size: 9.7, color: TrcPalette.muted)))),
      if (need.status == TrcNeedStatus.distributed) ...<Widget>[
        const SizedBox(height: 9),
        TrcButton(
          label: 'Konfirmasi Barang Diterima',
          icon: Icons.check_rounded,
          variant: TrcButtonVariant.orange,
          onPressed: () async {
            final int? maxQuantity = need.prepared;

            if (maxQuantity == null || maxQuantity <= 0) {
              store.showMessage('Jumlah distribusi tidak ditemukan.');
              return;
            }

            final quantityController = TextEditingController(
              text: maxQuantity.toString(),
            );

            final noteController = TextEditingController(
              text: 'Penerimaan dikonfirmasi oleh tim TRC.',
            );

            final result = await showDialog<Map<String, dynamic>>(
              context: context,
              builder: (dialogContext) {
                String? errorMessage;

                return StatefulBuilder(
                  builder: (context, setDialogState) {
                    return AlertDialog(
                      title: const Text('Konfirmasi Penerimaan'),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Jumlah didistribusikan: $maxQuantity ${need.unit}',
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Jumlah barang diterima',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: noteController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Catatan penerimaan',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            if (errorMessage != null) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: () {
                            final int? quantity = int.tryParse(
                              quantityController.text.trim(),
                            );

                            if (quantity == null || quantity <= 0) {
                              setDialogState(() {
                                errorMessage = 'Masukkan jumlah yang valid.';
                              });
                              return;
                            }

                            if (quantity > maxQuantity) {
                              setDialogState(() {
                                errorMessage =
                                    'Jumlah tidak boleh melebihi $maxQuantity.';
                              });
                              return;
                            }

                            Navigator.pop(
                              dialogContext,
                              <String, dynamic>{
                                'quantity': quantity,
                                'note': noteController.text.trim().isEmpty
                                    ? 'Penerimaan dikonfirmasi oleh tim TRC.'
                                    : noteController.text.trim(),
                              },
                            );
                          },
                          child: const Text('Konfirmasi'),
                        ),
                      ],
                    );
                  },
                );
              },
            );

            quantityController.dispose();
            noteController.dispose();

            if (result == null) return;

            await store.confirmResourceReceipt(
              taskNo: task.no,
              need: need,
              receivedQuantity: result['quantity'] as int,
              receiptNote: result['note'] as String,
            );
          },
        ),
      ],
    ]));
  }
}

class _NeedMetric extends StatelessWidget {
  const _NeedMetric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3), decoration: BoxDecoration(color: TrcPalette.soft, borderRadius: BorderRadius.circular(8)), child: Column(children: <Widget>[Text(value, style: trcText(size: 14, weight: FontWeight.w900, color: TrcPalette.navy)), const SizedBox(height: 2), Text(label, textAlign: TextAlign.center, style: trcText(size: 8.5, color: TrcPalette.muted))])));
}

class TrcActiveTaskScreen extends StatefulWidget {
  const TrcActiveTaskScreen({super.key});
  @override
  State<TrcActiveTaskScreen> createState() => _TrcActiveTaskScreenState();
}

class _TrcActiveTaskScreenState extends State<TrcActiveTaskScreen> {
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final TrcTask task = store.task(_taskNoFromArgs());
    Future<void> advance(int step) async {
      final bool ok = await store.advance(task.no, step);
      if (ok) store.showMessage('Status: ${TrcTaskSteps.all[step]}');
    }
    return Obx(() {
      final TrcTask current = store.task(task.no);
      final String? currentDistance = store.distanceTo(current);
      final List<Widget> actions = <Widget>[];
      if (current.state == 0) actions.add(TrcButton(label: 'Berangkat Menuju Lokasi', icon: Icons.route_rounded, variant: TrcButtonVariant.orange, onPressed: () => advance(1)));
      if (current.state == 1) actions.add(TrcButton(label: 'Tiba di Lokasi', icon: Icons.location_on_outlined, variant: TrcButtonVariant.orange, onPressed: () => _confirmStep(context, 'Konfirmasi tiba di lokasi', 'Waktu dan koordinat GPS aktual Anda akan dicatat bila izin lokasi diberikan. Jika tidak, hanya waktu yang dicatat.', () => advance(2))));
      if (current.state == 2) actions.add(TrcButton(label: 'Mulai Penanganan', icon: Icons.play_arrow_rounded, variant: TrcButtonVariant.orange, onPressed: () => _confirmStep(context, 'Mulai penanganan', 'Status berubah ke Asesmen dan Penanganan. Lakukan kaji cepat dan kirim Laporan Situasi.', () => advance(3))));
      if (current.state >= 2 && current.state < 6) actions.add(TrcButton(label: 'Kirim Update Lapangan', icon: Icons.send_rounded, onPressed: () => Get.toNamed<void>(TrcRoutes.update, arguments: <String, dynamic>{'taskNo': current.no})));
      if (current.state == 3) {
        actions.add(
          TrcButton(
            label: 'Ajukan Kebutuhan',
            icon: Icons.inventory_2_outlined,
            variant: TrcButtonVariant.ghost,
            onPressed: () => Get.toNamed<void>(
              TrcRoutes.request,
              arguments: <String, dynamic>{'taskNo': current.no},
            ),
          ),
        );
      }
      if (current.state == 3) actions.add(TrcButton(label: 'Ajukan Penyelesaian Tugas', icon: Icons.description_outlined, variant: TrcButtonVariant.orange, onPressed: () => Get.toNamed<void>(TrcRoutes.finalReport, arguments: <String, dynamic>{'taskNo': current.no})));
      if (current.state >= 4) actions.add(TrcButton(label: 'Lihat Laporan Akhir (${current.report?['status'] ?? 'Draft'})', icon: Icons.description_outlined, variant: TrcButtonVariant.ghost, onPressed: () => Get.toNamed<void>(TrcRoutes.finalReport, arguments: <String, dynamic>{'taskNo': current.no})));
      return TrcPage(title: 'Tugas Aktif', subtitle: '${current.type} • ${current.district} • ${current.no}', onBack: () => Get.back<void>(), trailing: IconButton(onPressed: trcCallPusdalops, icon: const Icon(Icons.phone_outlined, color: TrcPalette.navy)), children: <Widget>[
        TrcMapPreview(available: current.hasCoordinates, height: 170, showTeam: store.currentPosition.value != null, label: store.currentPosition.value != null ? 'Lokasi kejadian & GPS tim' : 'Lokasi kejadian'),
        const SizedBox(height: 8),
        Row(children: <Widget>[Expanded(child: Text(store.currentPosition.value != null ? 'GPS tim aktif' : 'GPS tim belum aktif (tidak ditampilkan)', style: trcText(size: 10.5, color: TrcPalette.muted))), Text(currentDistance == null ? 'Jarak belum tersedia' : 'Jarak $currentDistance', style: trcText(size: 10.5, weight: FontWeight.w800, color: TrcPalette.navy))]),
        const SizedBox(height: 10),
        Row(children: <Widget>[Expanded(child: TrcButton(label: 'Navigasi', icon: Icons.navigation_outlined, variant: TrcButtonVariant.ghost, enabled: current.hasCoordinates, onPressed: () => trcOpenMaps(store.googleMapsNavigation(current)))), const SizedBox(width: 8), Expanded(child: TrcButton(label: 'Titik koordinat', icon: Icons.location_on_outlined, variant: TrcButtonVariant.ghost, onPressed: () => Get.toNamed<void>(TrcRoutes.coordinates, arguments: <String, dynamic>{'taskNo': current.no}))) ]),
        TrcSectionTitle('Timeline status', trailing: TrcStatusPill(label: store.stateLabel(current), tone: 'blue')),
        TrcCard(child: Column(children: TrcTaskSteps.all.asMap().entries.map((MapEntry<int, String> entry) {
          final int index = entry.key;
          Map<String, dynamic>? log;
          for (final Map<String, dynamic> item in current.logs) {
            if (item['step'] == index) log = item;
          }
          final bool done = current.state >= index;
          final bool active = current.state == index;
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Column(children: <Widget>[
              Container(width: 27, height: 27, alignment: Alignment.center, decoration: BoxDecoration(color: done ? TrcPalette.navy : Colors.white, shape: BoxShape.circle, border: Border.all(color: done ? TrcPalette.navy : TrcPalette.line)), child: done ? const Icon(Icons.check_rounded, size: 15, color: Colors.white) : Text('${index + 1}', style: trcText(size: 10, weight: FontWeight.w800, color: TrcPalette.muted))),
              if (index < TrcTaskSteps.all.length - 1) Container(width: 2, height: 47, color: done ? TrcPalette.navy : TrcPalette.line),
            ]),
            const SizedBox(width: 11),
            Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Row(children: <Widget>[Expanded(child: Text(entry.value, style: trcText(size: 12, weight: FontWeight.w800, color: done ? TrcPalette.navy : TrcPalette.muted))), if (active) const TrcStatusPill(label: 'Aktif', tone: 'orange')]),
              Text(log == null ? 'Belum dimulai' : '${store.formatDateTime(log['at']?.toString())} • ${log['by'] ?? trcOperatorName}', style: trcText(size: 10, color: TrcPalette.muted)),
              if (log?['gps'] != null) Text('GPS: ${log?['gps']}', style: trcText(size: 9.5, color: TrcPalette.muted)),
            ]))),
          ]);
        }).toList())),
        const TrcSectionTitle('Aksi'),
        ...actions.map((Widget action) => Padding(padding: const EdgeInsets.only(bottom: 8), child: action)),
        const TrcSectionTitle('Rincian tugas'),
        TrcCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Column(children: <Widget>[
          TrcInfoRow(icon: Icons.location_on_outlined, title: 'Detail titik koordinat', onTap: () => Get.toNamed<void>(TrcRoutes.coordinates, arguments: <String, dynamic>{'taskNo': current.no})),
          TrcInfoRow(icon: Icons.groups_outlined, title: 'Dampak sementara', onTap: () => Get.toNamed<void>(TrcRoutes.impact, arguments: <String, dynamic>{'taskNo': current.no})),
          TrcInfoRow(icon: Icons.cloud_outlined, title: 'Kondisi awal kejadian', onTap: () => Get.toNamed<void>(TrcRoutes.initialCondition, arguments: <String, dynamic>{'taskNo': current.no})),
          if (current.state >= 3)
          TrcInfoRow(
            icon: Icons.inventory_2_outlined,
            title: 'Kebutuhan tim',
            subtitle: '${current.needs.length} item',
            onTap: () => Get.toNamed<void>(
              TrcRoutes.needs,
              arguments: <String, dynamic>{'taskNo': current.no},
            ),
          ),
        ])),

          ...current.updates.map(
            (Map<String, dynamic> update) => TrcCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          store.formatDateTime(update['at']?.toString()),
                          style: trcText(
                            size: 10,
                            color: TrcPalette.muted,
                          ),
                        ),
                      ),
                      TrcStatusPill(
                        label: update['source'] == 'server'
                            ? 'Terkirim'
                            : _outboxStatus(
                                store,
                                update['outbox']?.toString(),
                              ),
                        tone: trcSyncTone(
                          update['source'] == 'server'
                              ? 'Berhasil Tersinkronisasi'
                              : _outboxStatus(
                                  store,
                                  update['outbox']?.toString(),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    update['summary']?.toString() ?? 'Update lapangan',
                    style: trcText(
                      size: 12.5,
                      color: TrcPalette.navy,
                    ),
                  ),
                  Text(
                    '${update['photos'] ?? 0} foto • ${update['by'] ?? trcOperatorName}',
                    style: trcText(
                      size: 10.5,
                      color: TrcPalette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),

      ]);
    });
  }

  String _outboxStatus(TrcStore store, String? id) {
    for (final TrcOutboxItem item in store.outbox) {
      if (item.id == id) return item.status;
    }
    return 'Menunggu Sinkronisasi';
  }

  Future<void> _confirmStep(BuildContext context, String title, String body, Future<void> Function() onConfirm) async {
    await showModalBottomSheet<void>(context: context, backgroundColor: Colors.transparent, builder: (BuildContext context) => _ConfirmSheet(title: title, body: body, confirmLabel: 'Konfirmasi', onConfirm: onConfirm));
  }
}
