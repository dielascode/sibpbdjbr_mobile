import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../models/models.dart';
import '../prabencana_routes.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaDetailScreen extends StatelessWidget {
  final String program;
  final int id;

  const PrabencanaDetailScreen({super.key, required this.program, required this.id});

  @override
  Widget build(BuildContext context) {
    switch (program) {
      case PrabencanaProgram.destana:
        final item = PrabencanaStore.destanas.where((e) => e.id == id);
        return item.isEmpty ? _notFound() : _destana(context, item.first);
      case PrabencanaProgram.kencana:
        final item = PrabencanaStore.kencanas.where((e) => e.id == id);
        return item.isEmpty ? _notFound() : _kencana(item.first);
      case PrabencanaProgram.pestana:
        final item = PrabencanaStore.pestanas.where((e) => e.id == id);
        return item.isEmpty ? _notFound() : _pestana(item.first);
      case PrabencanaProgram.spab:
        final item = PrabencanaStore.spabs.where((e) => e.id == id);
        return item.isEmpty ? _notFound() : _spab(context, item.first);
      default:
        return _notFound();
    }
  }

  Widget _notFound() => PrabencanaPage(children: const <Widget>[
    PrabencanaTopBar(title: 'Detail Program'),
    Padding(padding: EdgeInsets.all(16), child: PrabencanaEmpty(text: 'Data program tidak ditemukan.')),
  ]);

  Widget _footer() => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: prabencanaLine))),
          child: PrabencanaButton(
            label: 'Perbarui Data Operasional',
            icon: Icons.edit_outlined,
            onPressed: () => Get.toNamed<void>(PrabencanaRoutes.form, arguments: <String, dynamic>{'program': program, 'refId': id}),
          ),
        ),
      );

  Widget _history(String program, int refId) {
    final items = PrabencanaStore.activities.where((a) => a.program == program && a.refId == refId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return PrabencanaSection(
      title: 'Riwayat Kegiatan',
      icon: Icons.local_activity_outlined,
      child: items.isEmpty
          ? const PrabencanaEmpty(text: 'Belum ada riwayat kegiatan', subtitle: 'Catat aktivitas melalui tombol di bawah.')
          : Column(children: <Widget>[
              for (final item in items) ...<Widget>[
                PrabencanaActivityTile(activity: item, showProgram: false),
                const SizedBox(height: 10),
              ],
            ]),
    );
  }

  Widget _destana(BuildContext context, PrabencanaDestana d) => PrabencanaPage(
        footer: _footer(),
        children: <Widget>[
          const PrabencanaTopBar(title: 'Detail Destana', subtitle: 'Desa/Kelurahan Tangguh Bencana'),
          PrabencanaNavyHeader(
            title: d.village,
            subtitle: 'Kec. ${d.subdistrict}, Kab. Jember',
            badge: PrabencanaBadge.program(PrabencanaProgram.destana),
            meta: d.classification == null ? 'Belum diklasifikasi' : 'Klasifikasi ${d.classification}',
          ),
          PrabencanaSection(
            title: 'Identitas Destana',
            icon: Icons.apartment_rounded,
            child: PrabencanaCard(child: Column(children: <Widget>[
              PrabencanaInfoRow(icon: Icons.person_outline_rounded, label: 'Ketua Destana', value: d.leader),
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: <Widget>[
                Expanded(child: PrabencanaInfoRow(icon: Icons.phone_outlined, label: 'Nomor telepon ketua', value: d.phone)),
                TextButton(onPressed: () => prabencanaMessage('Kontak telepon: ${d.phone}'), child: const Text('Hubungi', style: TextStyle(color: Color(0xFFC26A00), fontSize: 10, fontWeight: FontWeight.w800))),
              ]),
              PrabencanaInfoRow(icon: Icons.location_on_outlined, label: 'Desa / Kecamatan / Kabupaten', value: '${d.village}, Kec. ${d.subdistrict}, Kab. Jember'),
              PrabencanaInfoRow(icon: Icons.shield_outlined, label: 'Klasifikasi', value: d.classification ?? 'Belum tersedia'),
            ])),
          ),
          PrabencanaSection(
            title: 'Potensi Ancaman Bencana',
            icon: Icons.warning_amber_rounded,
            child: d.hazards.isEmpty
                ? const PrabencanaEmpty(text: 'Belum ada data ancaman')
                : Column(children: d.hazards.map((hazard) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: PrabencanaCard(child: Column(children: <Widget>[
                      Row(children: <Widget>[
                        Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFFFF1DE), borderRadius: BorderRadius.circular(12)), child: Icon(_hazardIcon(hazard.type), color: prabencanaOrange, size: 20)),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                          Text(hazard.type, style: const TextStyle(color: prabencanaInk, fontSize: 12, fontWeight: FontWeight.w800)),
                          if (hazard.date != null) Text('Dinilai ${PrabencanaStore.formatDate(hazard.date)}', style: const TextStyle(color: prabencanaMuted, fontSize: 9.5)),
                        ])),
                        PrabencanaBadge(
                          label: hazard.risk == null ? 'Risiko belum dinilai' : 'Risiko ${hazard.risk}',
                          background: _riskBackground(hazard.risk),
                          foreground: _riskForeground(hazard.risk),
                        ),
                      ]),
                      if (hazard.note != null && hazard.note!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 9),
                        Align(alignment: Alignment.centerLeft, child: Text(hazard.note!, style: const TextStyle(color: prabencanaMuted, fontSize: 10, height: 1.45))),
                      ],
                    ])),
                  )).toList()),
          ),
          PrabencanaSection(
            title: 'Lokasi Destana',
            icon: Icons.map_outlined,
            child: PrabencanaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(d.address, style: const TextStyle(color: prabencanaInk, fontSize: 11, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Container(
                height: 140,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: const Color(0xFFE8EEF7), borderRadius: BorderRadius.circular(13)),
                child: Stack(children: <Widget>[
                  Positioned(left: -30, right: -25, top: 65, child: Transform.rotate(angle: -.24, child: Container(height: 11, color: Colors.white))),
                  Positioned(left: 54, right: 50, top: 36, child: Transform.rotate(angle: .72, child: Container(height: 6, color: Colors.white))),
                  Positioned(left: 18, right: 25, top: 82, child: Transform.rotate(angle: -.25, child: Container(height: 2, color: prabencanaOrange))),
                  Positioned(left: 17, top: 72, child: _mapPill('BPBD', prabencanaNavy, Icons.apartment_rounded)),
                  Positioned(right: 14, top: 20, child: _mapPill('Destana', prabencanaOrange, Icons.location_on_rounded)),
                  const Positioned(left: 8, bottom: 7, child: Text('Ilustrasi peta, bukan posisi sebenarnya', style: TextStyle(color: prabencanaMuted, fontSize: 8.5))),
                ]),
              ),
              const SizedBox(height: 10),
              Row(children: <Widget>[
                Expanded(child: _metricCard('Jarak dari BPBD', 'Jarak belum tersedia')),
                const SizedBox(width: 8),
                Expanded(child: _metricCard('Estimasi waktu', 'Belum tersedia')),
              ]),
              const SizedBox(height: 10),
              PrabencanaButton(label: 'Lihat Rute di Google Maps', icon: Icons.navigation_rounded, navy: true, onPressed: () => _showGoogleMapsDialog(context, d)),
              const SizedBox(height: 8),
              const Text('Jarak dan waktu dihitung backend (Google Routes API) dari koordinat resmi BPBD ke koordinat Destana.', style: TextStyle(color: prabencanaMuted, fontSize: 9, height: 1.4)),
            ])),
          ),
          PrabencanaSection(title: 'Dokumen Destana', icon: Icons.description_outlined, child: _fileCard(d.sk, 'SK Ketua Destana', 'Unduh SK Ketua')),
          _history(PrabencanaProgram.destana, d.id),
          const SizedBox(height: 28),
        ],
      );

  Widget _kencana(PrabencanaKencana k) => PrabencanaPage(
        footer: _footer(),
        children: <Widget>[
          const PrabencanaTopBar(title: 'Detail Kencana', subtitle: 'Kecamatan Tangguh Bencana'),
          PrabencanaNavyHeader(
            title: k.activityName,
            subtitle: 'Kec. ${k.subdistrict}',
            badge: PrabencanaBadge.status(k.status),
            meta: k.date == null ? null : PrabencanaStore.formatDate(k.date),
          ),
          PrabencanaSection(
            title: 'Identitas',
            icon: Icons.apartment_rounded,
            child: PrabencanaCard(child: Column(children: <Widget>[
              PrabencanaInfoRow(icon: Icons.local_activity_outlined, label: 'Aktivitas', value: k.activityName),
              PrabencanaInfoRow(icon: Icons.location_on_outlined, label: 'Kecamatan', value: k.subdistrict),
              PrabencanaInfoRow(icon: Icons.shield_outlined, label: 'Status', value: k.status),
            ])),
          ),
          PrabencanaSection(title: 'Deskripsi Aktivitas', icon: Icons.description_outlined, child: PrabencanaCard(child: Text(k.description, style: const TextStyle(color: prabencanaInk, fontSize: 11, height: 1.5)))),
          PrabencanaSection(
            title: 'Informasi Kegiatan',
            child: PrabencanaCard(child: Column(children: <Widget>[
              PrabencanaInfoRow(icon: Icons.location_on_outlined, label: 'Lokasi', value: k.location ?? 'Belum tersedia'),
              PrabencanaInfoRow(icon: Icons.person_outline_rounded, label: 'Penanggung jawab', value: k.personInCharge ?? 'Belum tersedia'),
              PrabencanaInfoRow(icon: Icons.description_outlined, label: 'Dokumentasi', value: 'Lihat pada riwayat kegiatan'),
            ])),
          ),
          _history(PrabencanaProgram.kencana, k.id),
          const SizedBox(height: 28),
        ],
      );

  Widget _pestana(PrabencanaPestana p) => PrabencanaPage(
        footer: _footer(),
        children: <Widget>[
          const PrabencanaTopBar(title: 'Detail Pestana', subtitle: 'Pesantren Tangguh Bencana'),
          PrabencanaNavyHeader(title: p.name, subtitle: '${p.village}, Kec. ${p.subdistrict}', badge: PrabencanaBadge.program(PrabencanaProgram.pestana), meta: p.status),
          PrabencanaSection(
            title: 'Identitas Pesantren',
            icon: Icons.apartment_rounded,
            child: PrabencanaCard(child: Column(children: <Widget>[
              PrabencanaInfoRow(icon: Icons.location_on_outlined, label: 'Kecamatan / Desa', value: 'Kec. ${p.subdistrict} • ${p.village}'),
              PrabencanaInfoRow(icon: Icons.map_outlined, label: 'Alamat lengkap', value: p.address),
              Row(children: <Widget>[
                Expanded(child: PrabencanaInfoRow(icon: Icons.phone_outlined, label: 'Kontak', value: p.contact)),
                TextButton(onPressed: () => prabencanaMessage('Kontak pesantren: ${p.contact}'), child: const Text('Hubungi', style: TextStyle(color: Color(0xFFC26A00), fontSize: 10, fontWeight: FontWeight.w800))),
              ]),
              PrabencanaInfoRow(icon: Icons.shield_outlined, label: 'Status', value: p.status),
            ])),
          ),
          PrabencanaSection(title: 'Deskripsi', child: PrabencanaCard(child: Text(p.description, style: const TextStyle(color: prabencanaInk, fontSize: 11, height: 1.5)))),
          _history(PrabencanaProgram.pestana, p.id),
          const SizedBox(height: 28),
        ],
      );

  Widget _spab(BuildContext context, PrabencanaSpab s) => PrabencanaPage(
        footer: _footer(),
        children: <Widget>[
          const PrabencanaTopBar(title: 'Detail SPAB', subtitle: 'Satuan Pendidikan Aman Bencana'),
          PrabencanaNavyHeader(
            title: s.name,
            subtitle: '${s.village}, Kec. ${s.subdistrict}',
            badge: PrabencanaBadge.level(s.level),
            meta: s.active ? 'Operasional aktif' : 'Operasional nonaktif',
          ),
          PrabencanaSection(
            title: 'Identitas Satuan Pendidikan',
            icon: Icons.apartment_rounded,
            child: PrabencanaCard(child: Column(children: <Widget>[
              PrabencanaInfoRow(icon: Icons.location_on_outlined, label: 'Kecamatan / Desa', value: 'Kec. ${s.subdistrict} • ${s.village}'),
              PrabencanaInfoRow(icon: Icons.map_outlined, label: 'Alamat', value: s.address),
              PrabencanaInfoRow(icon: Icons.account_balance_outlined, label: 'Institusi pembina', value: s.institution),
              PrabencanaInfoRow(icon: Icons.school_outlined, label: 'Jenjang pendidikan', value: s.educationLevel),
              PrabencanaInfoRow(icon: Icons.description_outlined, label: 'Deskripsi', value: s.description),
            ])),
          ),
          PrabencanaSection(
            title: 'Tingkat Kesiapsiagaan SPAB',
            child: PrabencanaCard(child: Column(children: <Widget>[
              Row(children: <Widget>[
                PrabencanaBadge.level(s.level),
                const Spacer(),
                Text('Status operasional: ${s.active ? 'Aktif' : 'Nonaktif'}', style: const TextStyle(color: prabencanaMuted, fontSize: 9.5)),
              ]),
              const SizedBox(height: 14),
              Row(children: <Widget>[
                for (final level in <String>['TANGGAP', 'TANGKAS', 'TANGGUH'])
                  Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(children: <Widget>[
                      Container(height: 7, decoration: BoxDecoration(color: _levelIndex(s.level) >= _levelIndex(level) ? prabencanaOrange : prabencanaLine, borderRadius: BorderRadius.circular(8))),
                      const SizedBox(height: 5),
                      Text(level, style: const TextStyle(color: prabencanaMuted, fontSize: 8.5, fontWeight: FontWeight.w800)),
                    ]),
                  )),
              ]),
              const SizedBox(height: 9),
              const Text('Tingkat ditetapkan BPBD melalui website administrasi.', style: TextStyle(color: prabencanaMuted, fontSize: 9.5)),
            ])),
          ),
          PrabencanaSection(
            title: 'Video SPAB',
            icon: Icons.play_circle_outline_rounded,
            child: s.youtubeUrl == null || s.youtubeUrl!.isEmpty
                ? const PrabencanaEmpty(text: 'Video belum tersedia', subtitle: 'Tautan YouTube belum diisi.')
                : PrabencanaCard(padding: EdgeInsets.zero, child: Column(children: <Widget>[
                    Container(height: 135, width: double.infinity, decoration: const BoxDecoration(color: prabencanaNavy, borderRadius: BorderRadius.vertical(top: Radius.circular(18))), child: const Center(child: CircleAvatar(radius: 27, backgroundColor: prabencanaOrange, child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30)))),
                    Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      const Text('Video dokumentasi SPAB', style: TextStyle(color: prabencanaInk, fontSize: 12, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      const Text('Tautan dari data contoh Figma Make; belum diverifikasi sebagai video BPBD.', style: TextStyle(color: prabencanaMuted, fontSize: 9.5)),
                      const SizedBox(height: 10),
                      PrabencanaButton(label: 'Tonton Video', icon: Icons.play_arrow_rounded, navy: true, onPressed: () => prabencanaMessage('Tautan video contoh belum diverifikasi dan tidak dibuka.')),
                    ])),
                  ])),
          ),
          PrabencanaSection(
            title: 'Sertifikat SPAB',
            icon: Icons.workspace_premium_outlined,
            child: _certificateCard(s.certificate),
          ),
          PrabencanaSection(
            title: 'Jumlah Peserta Kegiatan',
            icon: Icons.groups_outlined,
            child: s.participants == null
                ? const PrabencanaEmpty(text: 'Belum ada data peserta')
                : PrabencanaCard(child: Column(children: <Widget>[
                    Row(children: <Widget>[
                      Expanded(child: _participantMetric('Siswa', s.participants!.siswa)),
                      Expanded(child: _participantMetric('Guru', s.participants!.guru)),
                      Expanded(child: _participantMetric('Tendik', s.participants!.tendik)),
                    ]),
                    const Divider(height: 24, color: prabencanaLine),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
                      const Text('Total (Siswa + Guru + Tendik)', style: TextStyle(color: prabencanaMuted, fontSize: 10)),
                      Text('${s.participants!.total}', style: const TextStyle(color: prabencanaOrange, fontSize: 17, fontWeight: FontWeight.w900)),
                    ]),
                  ])),
          ),
          PrabencanaSection(
            title: 'Dokumen SPAB',
            icon: Icons.description_outlined,
            child: _documentsSection(context, s),
          ),
          _history(PrabencanaProgram.spab, s.id),
          const SizedBox(height: 28),
        ],
      );

  Widget _fileCard(PrabencanaFileInfo file, String label, String buttonLabel) => PrabencanaCard(
        child: Column(children: <Widget>[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFFDECEC), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.picture_as_pdf_outlined, color: prabencanaRed)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(file.name, style: const TextStyle(color: prabencanaInk, fontSize: 11.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(file.available ? <String?>[file.number == null ? null : 'No. ${file.number}', file.date == null ? null : 'Terbit ${PrabencanaStore.formatDate(file.date)}', file.format == null ? null : '${file.format} • ${file.size ?? ''}'].whereType<String>().join(' • ') : '$label belum tersedia', style: const TextStyle(color: prabencanaMuted, fontSize: 9.5)),
            ])),
            PrabencanaBadge(label: file.available ? 'Tersedia' : 'Belum ada', background: file.available ? const Color(0xFFE4F4EA) : prabencanaBg, foreground: file.available ? prabencanaGreen : prabencanaMuted),
          ]),
          const SizedBox(height: 12),
          PrabencanaButton(label: buttonLabel, icon: Icons.download_rounded, navy: true, onPressed: file.available ? () => prabencanaMessage('Unduhan file masih simulasi; backend dokumen belum terhubung.') : null),
        ]),
      );

  Widget _certificateCard(PrabencanaFileInfo certificate) {
    final validText = !certificate.available || certificate.validUntil == null
        ? 'Belum tersedia'
        : certificate.validUntil!.compareTo(PrabencanaStore.dateKey(DateTime.now())) >= 0
            ? 'Masih berlaku'
            : 'Telah berakhir';
    final validColor = validText == 'Masih berlaku' ? prabencanaGreen : validText == 'Telah berakhir' ? prabencanaRed : prabencanaMuted;
    return PrabencanaCard(child: Column(children: <Widget>[
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(certificate.available ? certificate.name : 'Sertifikat belum tersedia', style: const TextStyle(color: prabencanaInk, fontSize: 11.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(certificate.number == null ? 'Nomor belum tersedia' : 'No. ${certificate.number}', style: const TextStyle(color: prabencanaMuted, fontSize: 9.5)),
        ])),
        PrabencanaBadge(label: validText, background: validText == 'Masih berlaku' ? const Color(0xFFE4F4EA) : validText == 'Telah berakhir' ? const Color(0xFFFDECEC) : prabencanaBg, foreground: validColor),
      ]),
      const SizedBox(height: 11),
      Row(children: <Widget>[
        Expanded(child: _metricCard('Diterbitkan', PrabencanaStore.formatDate(certificate.date))),
        const SizedBox(width: 8),
        Expanded(child: _metricCard('Berlaku hingga', PrabencanaStore.formatDate(certificate.validUntil))),
      ]),
      if (certificate.available) ...<Widget>[
        const SizedBox(height: 7),
        Align(alignment: Alignment.centerLeft, child: Text('${certificate.format ?? 'Dokumen'} • ${certificate.size ?? 'Ukuran tidak tersedia'}', style: const TextStyle(color: prabencanaMuted, fontSize: 9))),
      ],
      const SizedBox(height: 11),
      PrabencanaButton(label: 'Unduh Sertifikat', icon: Icons.download_rounded, navy: true, onPressed: certificate.available ? () => prabencanaMessage('Unduhan sertifikat masih simulasi; backend dokumen belum terhubung.') : null),
    ]));
  }

  Widget _documentsSection(BuildContext context, PrabencanaSpab spab) => Column(children: <Widget>[
        if (spab.documents.isEmpty)
          const PrabencanaEmpty(text: 'Belum ada dokumen')
        else
          ...spab.documents.map((document) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: PrabencanaCard(child: Row(children: <Widget>[
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFE8EEF7), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.description_outlined, color: prabencanaNavy)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(document.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: prabencanaInk, fontSize: 11.5, fontWeight: FontWeight.w800)),
                    Text('${document.kind} • ${PrabencanaStore.formatDate(document.uploaded)}${document.size == null ? '' : ' • ${document.size}'}', style: const TextStyle(color: prabencanaMuted, fontSize: 9)),
                  ])),
                  IconButton(onPressed: () => prabencanaMessage('Unduhan dokumen masih simulasi.'), icon: const Icon(Icons.download_rounded, color: prabencanaNavy, size: 19)),
                ])),
              )),
        PrabencanaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          const Text('Unggah dokumentasi kegiatan', style: TextStyle(color: prabencanaInk, fontSize: 12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text('Terkait SPAB: ${spab.name}. Sertifikat dan dokumen master dikelola melalui website.', style: const TextStyle(color: prabencanaMuted, fontSize: 9.5, height: 1.45)),
          const SizedBox(height: 11),
          PrabencanaButton(label: 'Pilih dan unggah dokumen', icon: Icons.upload_file_rounded, outline: true, onPressed: () => _showUploadDialog(context, spab)),
        ])),
      ]);

  Future<void> _showUploadDialog(BuildContext context, PrabencanaSpab spab) async {
    final name = TextEditingController();
    final kind = 'Foto pelaksanaan';
    await Get.dialog<void>(AlertDialog(
      title: const Text('Unggah dokumentasi'),
      content: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        const Text('Prototype lokal: pemilih file belum dihubungkan. Masukkan nama file untuk simulasi.', style: TextStyle(fontSize: 11, color: prabencanaMuted)),
        const SizedBox(height: 12),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama file', hintText: 'contoh-foto-kegiatan.jpg')),
      ]),
      actions: <Widget>[
        TextButton(onPressed: () => Get.back<void>(), child: const Text('Batal')),
        FilledButton(onPressed: () {
          if (name.text.trim().isEmpty) {
            prabencanaMessage('Masukkan nama file terlebih dahulu.', error: true);
            return;
          }
          prabencanaMessage('Nama file ${name.text.trim()} tercatat untuk simulasi. Belum ada file yang diunggah.');
          Get.back<void>();
        }, child: const Text('Simpan simulasi')),
      ],
    ));
    name.dispose();
  }

  Future<void> _showGoogleMapsDialog(BuildContext context, PrabencanaDestana d) async {
    final hasCoordinates = d.latitude != null && d.longitude != null;
    if (!hasCoordinates) {
      prabencanaMessage('Koordinat lokasi belum tersedia.', error: true);
      return;
    }
    final link = 'https://www.google.com/maps/dir/?api=1&destination=${d.latitude},${d.longitude}';
    await Get.dialog<void>(AlertDialog(
      title: const Text('Rute Google Maps'),
      content: const Text('Tautan rute siap disalin. Titik asal BPBD perlu diisi dengan koordinat resmi sebelum estimasi jarak dan waktu ditampilkan.'),
      actions: <Widget>[
        TextButton(onPressed: () => Get.back<void>(), child: const Text('Tutup')),
        FilledButton(onPressed: () async {
          await Clipboard.setData(ClipboardData(text: link));
          Get.back<void>();
          prabencanaMessage('Tautan rute berhasil disalin.');
        }, child: const Text('Salin tautan')),
      ],
    ));
  }

  Widget _mapPill(String label, Color color, IconData icon) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(icon, size: 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _metricCard(String label, String value) => Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: prabencanaBg, borderRadius: BorderRadius.circular(11)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(label, style: const TextStyle(color: prabencanaMuted, fontSize: 9)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(color: prabencanaInk, fontSize: 10.5, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _participantMetric(String label, int value) => Column(children: <Widget>[
        Text(value.toString(), style: const TextStyle(color: prabencanaNavy, fontSize: 22, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: prabencanaMuted, fontSize: 9.5)),
      ]);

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
