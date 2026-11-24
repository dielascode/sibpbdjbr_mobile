import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/trc_models.dart';
import '../services/trc_actions.dart';
import '../services/trc_store.dart';
import '../widgets/trc_widgets.dart';

class TrcNotificationsScreen extends StatefulWidget {
  const TrcNotificationsScreen({super.key});

  @override
  State<TrcNotificationsScreen> createState() => _TrcNotificationsScreenState();
}

class _TrcNotificationsScreenState extends State<TrcNotificationsScreen> {
  String _category = 'Semua';
  static const List<String> _categories = <String>['Semua', 'Penugasan', 'Pusdalops', 'Kebutuhan', 'Laporan', 'Lainnya'];

  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    return TrcPage(
      title: 'Notifikasi',
      subtitle: 'Informasi penugasan dan tindak lanjut',
      onBack: () => Get.back<void>(),
      trailing: TextButton(onPressed: store.markAllNotificationsRead, child: Text('Tandai dibaca', style: trcText(size: 10.5, weight: FontWeight.w800, color: TrcPalette.brand))),
      children: <Widget>[
        Obx(() => Text('${store.unreadCount} belum dibaca', style: trcText(size: 11.5, weight: FontWeight.w700, color: TrcPalette.muted))),
        const SizedBox(height: 9),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: _categories.map((String category) => Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(
          label: Text(category, style: trcText(size: 10.5, weight: FontWeight.w700, color: _category == category ? Colors.white : TrcPalette.navy)),
          selected: _category == category,
          onSelected: (_) => setState(() => _category = category),
          selectedColor: TrcPalette.navy,
          backgroundColor: TrcPalette.soft,
          side: BorderSide(color: _category == category ? TrcPalette.navy : TrcPalette.line),
          showCheckmark: false,
        ))).toList())),
        const SizedBox(height: 9),
        Obx(() {
          final List<TrcNotification> items = store.notifications.where((TrcNotification item) => _category == 'Semua' || item.category == _category).toList()
            ..sort((TrcNotification a, TrcNotification b) => b.at.compareTo(a.at));
          if (items.isEmpty) return const TrcCard(child: Center(child: Text('Tidak ada notifikasi pada kategori ini.')));
          return Column(children: items.map((TrcNotification item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TrcCard(
              padding: const EdgeInsets.all(13),
              onTap: () {
                store.markNotificationRead(item.id);
                if (item.routeName == TrcRoutes.dashboard) {
                  Get.offAllNamed<void>(TrcRoutes.dashboard);
                } else {
                  Get.toNamed<void>(item.routeName, arguments: <String, dynamic>{if (item.taskNo != null) 'taskNo': item.taskNo, if (item.routeName == TrcRoutes.historyDetail) 'no': item.taskNo});
                }
              },
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Container(width: 9, height: 9, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: item.read ? Colors.transparent : TrcPalette.brand, shape: BoxShape.circle)),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Row(children: <Widget>[
                    TrcStatusPill(label: item.category, tone: 'blue'),
                    const Spacer(),
                    Text(_relativeTime(item.at), style: trcText(size: 9.5, color: TrcPalette.muted)),
                  ]),
                  const SizedBox(height: 6),
                  Text(item.title, style: trcText(size: 12.5, weight: FontWeight.w900, color: TrcPalette.navy)),
                  const SizedBox(height: 3),
                  Text(item.body, style: trcText(size: 11.5, color: TrcPalette.muted, height: 1.4)),
                ])),
              ]),
            ),
          )).toList());
        }),
      ],
    );
  }

  String _relativeTime(String iso) {
    final DateTime? date = DateTime.tryParse(iso)?.toLocal();
    if (date == null) return 'Waktu tidak diketahui';
    final int minutes = DateTime.now().difference(date).inMinutes;
    if (minutes < 60) return '${minutes < 0 ? 0 : minutes} mnt lalu';
    if (minutes < 1440) return '${(minutes / 60).round()} jam lalu';
    return '${(minutes / 1440).round()} hari lalu';
  }
}

class TrcAccountScreen extends StatelessWidget {
  const TrcAccountScreen({super.key});

  Future<void> _choosePhoto(TrcStore store) async {
    try {
      final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82, requestFullMetadata: false);
      if (image != null) store.setProfilePhoto(image.path);
    } catch (error) {
      store.showMessage('Foto profil tidak dapat dipilih: $error');
    }
  }

  Future<void> _confirmLogout(BuildContext context, TrcStore store) async {
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('Keluar dari aplikasi?', style: trcText(size: 16, weight: FontWeight.w900, color: TrcPalette.navy)),
        content: Text('Draft yang tersimpan di perangkat tetap ada. Data yang belum tersinkronisasi tidak dihapus.', style: trcText(size: 12, color: TrcPalette.muted, height: 1.5)),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Keluar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (leave == true) {
      store.setLogged(false);
      Get.offAllNamed<void>(TrcRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    return TrcPage(
      title: 'Akun',
      bottomNavigation: true,
      children: <Widget>[
        Obx(() => TrcCard(
          child: Column(children: <Widget>[
            InkWell(onTap: () => _choosePhoto(store), borderRadius: BorderRadius.circular(50), child: Stack(alignment: Alignment.bottomCenter, children: <Widget>[
              Container(width: 82, height: 82, clipBehavior: Clip.antiAlias, decoration: const BoxDecoration(color: TrcPalette.navy, shape: BoxShape.circle), child: store.profilePhotoPath.value.isNotEmpty && File(store.profilePhotoPath.value).existsSync()
                  ? Image.file(File(store.profilePhotoPath.value), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initials())
                  : _initials()),
              Container(width: 82, padding: const EdgeInsets.symmetric(vertical: 4), decoration: BoxDecoration(color: Colors.black.withOpacity(.48), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(50))), child: Text('UBAH', textAlign: TextAlign.center, style: trcText(size: 8, weight: FontWeight.w900, color: Colors.white))),
            ])),
            const SizedBox(height: 10),
            Text(trcOperatorName, style: trcText(size: 16, weight: FontWeight.w900, color: TrcPalette.navy)),
            Text('Ketua Regu • Regu Alpha (data contoh)', style: trcText(size: 11.5, color: TrcPalette.muted)),
            Text('NIP: belum diisi (data contoh)', style: trcText(size: 10.5, color: TrcPalette.muted)),
          ]),
        )),
        const SizedBox(height: 14),
        TrcCard(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3), child: Column(children: <Widget>[
          _AccountMenu(icon: Icons.person_outline_rounded, title: 'Informasi akun', onTap: () => _openSub('akun')),
          _AccountMenu(icon: Icons.groups_outlined, title: 'Informasi regu', onTap: () => _openSub('regu')),
          _AccountMenu(icon: Icons.phone_outlined, title: 'Kontak Pusdalops', onTap: () => _openSub('kontak')),
          _AccountMenu(icon: Icons.tune_rounded, title: 'Pengaturan', onTap: () => _openSub('set')),
          _AccountMenu(icon: Icons.help_outline_rounded, title: 'Bantuan', onTap: () => _openSub('bantuan'), isLast: true),
        ])),
        const SizedBox(height: 14),
        TrcButton(label: 'Keluar', icon: Icons.logout_rounded, variant: TrcButtonVariant.ghost, onPressed: () => _confirmLogout(context, store)),
        const SizedBox(height: 8),
        Text('Akses khusus petugas terotorisasi BPBD Kabupaten Jember.', textAlign: TextAlign.center, style: trcText(size: 9.5, color: TrcPalette.muted)),
      ],
    );
  }

  Widget _initials() => Center(child: Text('PT', style: trcText(size: 25, weight: FontWeight.w900, color: Colors.white)));

  void _openSub(String key) => Get.toNamed<void>(TrcRoutes.accountSub, arguments: <String, dynamic>{'key': key});
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({required this.icon, required this.title, required this.onTap, this.isLast = false});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isLast;
  @override
  Widget build(BuildContext context) => Column(children: <Widget>[
    TrcInfoRow(icon: icon, title: title, onTap: onTap),
    if (!isLast) const Divider(height: 1, color: TrcPalette.line),
  ]);
}

class TrcAccountSubScreen extends StatelessWidget {
  const TrcAccountSubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final dynamic args = Get.arguments;
    final String key = args is Map ? args['key']?.toString() ?? '' : '';
    const Map<String, String> titles = <String, String>{'akun': 'Informasi Akun', 'regu': 'Informasi Regu', 'kontak': 'Kontak Pusdalops', 'set': 'Pengaturan', 'bantuan': 'Bantuan'};
    return TrcPage(title: titles[key] ?? 'Informasi', onBack: () => Get.back<void>(), children: <Widget>[
      if (key == 'akun') const TrcCard(child: Column(children: <Widget>[
        TrcKeyValue(label: 'Nama', value: trcOperatorName),
        TrcKeyValue(label: 'NIP', value: null),
        TrcKeyValue(label: 'Peran', value: 'Ketua Regu (contoh)'),
        TrcKeyValue(label: 'Email', value: 'nama@jemberkab.go.id'),
        TrcKeyValue(label: 'Kontak', value: null),
      ])),
      if (key == 'regu') const TrcCard(child: Column(children: <Widget>[
        TrcKeyValue(label: 'Nama regu', value: 'Regu Alpha (contoh)'),
        TrcKeyValue(label: 'Unit', value: 'Belum dikonfigurasi'),
        TrcKeyValue(label: 'Peran Anda', value: 'Ketua Regu (contoh)'),
        TrcKeyValue(label: 'Anggota', value: 'Mengikuti daftar penugasan yang sah'),
      ])),
      if (key == 'kontak') ...<Widget>[
        TrcCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Nomor resmi terkonfigurasi', style: trcText(size: 11.5, color: TrcPalette.muted)),
          const SizedBox(height: 4),
          Text(trcPusdalopsPhone.isEmpty ? 'Belum dikonfigurasi' : trcPusdalopsPhone, style: trcText(size: 18, weight: FontWeight.w900, color: TrcPalette.navy)),
        ])),
        const SizedBox(height: 10),
        TrcButton(label: 'Hubungi Pusdalops', icon: Icons.phone_outlined, onPressed: trcCallPusdalops),
        const TrcNotice(tone: 'navy', child: Text('Nomor kontak tidak ditentukan secara otomatis. Konfigurasikan nomor resmi dari BPBD sebelum aplikasi digunakan operasional.')),
      ],
      if (key == 'set') ...<Widget>[
        TrcCard(child: Column(children: <Widget>[
          Obx(() => _SettingSwitch(title: 'Mode online', subtitle: 'Matikan untuk simulasi kondisi offline.', value: store.online.value, onChanged: store.setOnline)),
          const Divider(height: 1, color: TrcPalette.line),
          Obx(() => _SettingSwitch(title: 'Simulasi gagal kirim', subtitle: 'Kiriman berikutnya berstatus gagal. Hanya untuk prototipe.', value: store.failNextSend.value, onChanged: (bool value) => store.failNextSend.value = value)),
        ])),
        const TrcNotice(tone: 'amber', child: Text('Pengaturan online/offline dan gagal kirim digunakan untuk menguji antrean prototipe. Belum terhubung ke API BPBD.')),
      ],
      if (key == 'bantuan') const TrcNotice(tone: 'navy', child: Text('Alur: terima tugas → menuju lokasi → tiba → asesmen dan penanganan → kirim update → ajukan kebutuhan bila diperlukan → kirim laporan akhir → menunggu verifikasi. Gunakan Hubungi Pusdalops untuk koordinasi. Data tanpa jaringan disimpan sebagai antrean lokal pada prototipe ini.')),
      if (!titles.containsKey(key)) const TrcNotice(tone: 'amber', child: Text('Menu informasi belum tersedia.')),
    ]);
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({required this.title, required this.subtitle, required this.value, required this.onChanged});
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(children: <Widget>[
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(title, style: trcText(size: 12.5, weight: FontWeight.w800, color: TrcPalette.navy)),
      Text(subtitle, style: trcText(size: 10.5, color: TrcPalette.muted)),
    ])),
    Switch(value: value, activeColor: TrcPalette.navy, onChanged: onChanged),
  ]));
}
