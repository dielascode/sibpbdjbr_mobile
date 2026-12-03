import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_logo.dart';
import '../models/trc_models.dart';
import '../services/trc_actions.dart';
import '../services/trc_store.dart';
import '../widgets/trc_widgets.dart';

class TrcDashboardScreen extends StatefulWidget {
  const TrcDashboardScreen({super.key});

  @override
  State<TrcDashboardScreen> createState() =>
      _TrcDashboardScreenState();
}

class _TrcDashboardScreenState extends State<TrcDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Get.find<TrcStore>().loadAssignments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    return Theme(
      data: trcTheme(context),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: Column(children: <Widget>[
          const TrcConnectionBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 12),
            child: Row(children: <Widget>[
              const AppLogo(size: 44),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text('TIM LAPANGAN', style: trcText(size: 17, weight: FontWeight.w900, color: TrcPalette.navy)),
                Text('Basarnas Jember • Regu Alpha', style: trcText(size: 11.5, color: TrcPalette.muted), overflow: TextOverflow.ellipsis),
              ])),
              Obx(() => Stack(children: <Widget>[
                IconButton(onPressed: () => Get.toNamed<void>(TrcRoutes.notifications), icon: const Icon(Icons.notifications_none_rounded, color: TrcPalette.navy, size: 25), style: IconButton.styleFrom(backgroundColor: TrcPalette.soft, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)), fixedSize: const Size(43, 43))),
                if (store.unreadCount > 0) Positioned(right: 7, top: 6, child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: TrcPalette.brand, shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 1.5))))),
              ])),
            ]),
          ),
          Expanded(child: Obx(() {
            final List<TrcTask> allTasks = store.tasks.toList();

            // Penugasan baru dari server.
            final List<TrcTask> newTasks = allTasks
                .where((TrcTask t) => t.state < 0)
                .toList();

            // Status diterima dan sedang menuju lokasi.
            final List<TrcTask> moving = allTasks
                .where((TrcTask t) => t.state == 0 || t.state == 1)
                .toList();

            // Status tiba di lokasi dan sedang melakukan penanganan.
            final List<TrcTask> handling = allTasks
                .where((TrcTask t) => t.state == 2 || t.state == 3)
                .toList();

            // Semua tugas yang masih dalam proses.
            final List<TrcTask> active = allTasks
                .where((TrcTask t) => t.state >= 0 && t.state <= 3)
                .toList();

            // Hanya menghitung tugas selesai yang memang ada di data tugas.
            final int completedCount = allTasks
                .where((TrcTask t) => t.state == 6)
                .length;
            return ListView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.fromLTRB(16, 0, 16, 22), children: <Widget>[
              if (store.isLoadingAssignments.value)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text('Memuat penugasan dari server...'),
                    ],
                  ),
                ),

              if (store.assignmentsLoadFailed.value)
                TrcCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Penugasan gagal dimuat dari server.',
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          store.loadAssignments();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.72,
                children: <Widget>[
                  _StatCard(label: 'Tugas Baru', count: newTasks.length, icon: Icons.notifications_active_outlined, tone: 'orange'),
                  _StatCard(label: 'Menuju Lokasi', count: moving.length, icon: Icons.near_me_outlined, tone: 'amber'),
                  _StatCard(label: 'Dalam Penanganan', count: handling.length, icon: Icons.groups_outlined, tone: 'blue'),
                  _StatCard(label: 'Selesai', count: completedCount, icon: Icons.check_circle_outline_rounded, tone: 'green'),
                ],
              ),
              Obx(() => store.currentPosition.value == null ? InkWell(
                onTap: () async {
                  final position = await store.getCurrentLocation();
                  store.showMessage(position != null ? 'GPS aktif.' : 'GPS tidak tersedia atau izin lokasi ditolak.');
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), decoration: BoxDecoration(color: TrcPalette.soft, borderRadius: BorderRadius.circular(12)), child: Row(children: <Widget>[const Icon(Icons.location_on_outlined, size: 17, color: TrcPalette.muted), const SizedBox(width: 8), Expanded(child: Text('GPS belum aktif, jarak ke lokasi tidak ditampilkan.', style: trcText(size: 11, color: TrcPalette.muted))), Text(store.loadingLocation.value ? 'Memuat...' : 'Aktifkan', style: trcText(size: 11, weight: FontWeight.w800, color: TrcPalette.brand))])),
              ) : const SizedBox.shrink()),
              TrcSectionTitle('Tugas baru', trailing: Text('${newTasks.length} tugas', style: trcText(size: 11.5, weight: FontWeight.w800, color: TrcPalette.brand))),
              if (newTasks.isEmpty) const TrcCard(child: Center(child: Text('Belum ada penugasan baru.')))
              else ...newTasks.asMap().entries.map((MapEntry<int, TrcTask> e) => Padding(padding: const EdgeInsets.only(bottom: 11), child: TrcTaskCard(task: e.value, highlighted: e.key == 0))),
              const TrcSectionTitle('Sedang berlangsung'),
              if (active.isEmpty) const TrcCard(child: Center(child: Text('Tidak ada tugas yang sedang berlangsung.')))
              else ...active.map((TrcTask t) => Padding(padding: const EdgeInsets.only(bottom: 11), child: TrcTaskCard(task: t))),
              const TrcSectionTitle('Informasi koordinasi'),
              TrcCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFFFF1E4), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.phone_outlined, color: TrcPalette.brand)),
                  const SizedBox(width: 11),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text('Pusdalops BPBD Jember', style: trcText(size: 13, weight: FontWeight.w800, color: TrcPalette.navy)),
                    const SizedBox(height: 3),
                    Text('Hubungi untuk koordinasi penugasan dan kebutuhan darurat.', style: trcText(size: 11.5, color: TrcPalette.muted, height: 1.4)),
                  ])),
                ]),
                const SizedBox(height: 12),
                TrcButton(label: 'Hubungi Pusdalops', icon: Icons.phone_outlined, onPressed: trcCallPusdalops),
              ])),
              const SizedBox(height: 6),
              Text(
                'Data penugasan ditampilkan berdasarkan informasi dari server BPBD.',
                textAlign: TextAlign.center,
                style: trcText(size: 9.5, color: TrcPalette.muted),
              ),
            ]);
          })),
          const TrcBottomNavigation(),
        ])),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.count, required this.icon, required this.tone});
  final String label;
  final int count;
  final IconData icon;
  final String tone;
  @override
  Widget build(BuildContext context) {
    Color fg = TrcPalette.brand, bg = const Color(0xFFFFF1E4);
    if (tone == 'amber') { fg = const Color(0xFFB7791F); bg = const Color(0xFFFFF7E5); }
    if (tone == 'blue') { fg = const Color(0xFF1763A5); bg = const Color(0xFFEAF4FF); }
    if (tone == 'green') { fg = const Color(0xFF087A51); bg = const Color(0xFFEAF8F1); }
    return Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: TrcPalette.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[Text('$count', style: trcText(size: 26, weight: FontWeight.w900, color: TrcPalette.navy)), Container(width: 31, height: 31, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 16, color: fg))]),
      const Spacer(),
      Text(label, style: trcText(size: 11, weight: FontWeight.w600, color: TrcPalette.muted)),
    ]));
  }
}

class TrcTaskCard extends StatelessWidget {
  const TrcTaskCard({super.key, required this.task, this.highlighted = false});
  final TrcTask task;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final TrcStore store = Get.find<TrcStore>();
    final bool newTask = task.state < 0;
    final String? distance = store.distanceTo(task);
    void open() => Get.toNamed<void>(newTask ? TrcRoutes.detail : TrcRoutes.active, arguments: <String, dynamic>{'taskNo': task.no});
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: highlighted ? TrcPalette.brand : TrcPalette.line, width: highlighted ? 1.5 : 1)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        InkWell(onTap: open, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Row(children: <Widget>[Expanded(child: Text(task.no, style: trcText(size: 10.5, weight: FontWeight.w800, color: TrcPalette.muted))), TrcStatusPill(label: store.stateLabel(task), tone: newTask ? 'orange' : 'blue')]),
          const SizedBox(height: 10),
          Row(children: <Widget>[
            Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFEAF4FB), borderRadius: BorderRadius.circular(11)), child: Icon(trcTypeIcon(task.type), color: TrcPalette.navy, size: 20)),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('${task.type} • ${task.district}', maxLines: 1, overflow: TextOverflow.ellipsis, style: trcText(size: 14, weight: FontWeight.w900, color: TrcPalette.navy)),
              Text('Desa ${task.village}, Kec. ${task.district}', maxLines: 1, overflow: TextOverflow.ellipsis, style: trcText(size: 11, color: TrcPalette.muted)),
            ])),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: <Widget>[
            _Meta(icon: Icons.access_time_rounded, label: 'Ditugaskan ${store.formatTime(task.assignedAt)}'),
            _Meta(icon: Icons.location_on_outlined, label: distance ?? (task.hasCoordinates ? 'Jarak: GPS belum aktif' : 'Lokasi belum terverifikasi')),
            TrcStatusPill(label: 'Prioritas ${task.priority}', tone: trcPriorityTone(task.priority)),
          ]),
        ])),
        if (newTask) ...<Widget>[const SizedBox(height: 11), TrcButton(label: 'Lihat Tugas', icon: Icons.chevron_right_rounded, variant: TrcButtonVariant.orange, onPressed: open)],
      ]),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: <Widget>[Icon(icon, size: 13, color: TrcPalette.muted), const SizedBox(width: 4), Text(label, style: trcText(size: 10.5, color: TrcPalette.muted))]);
}
