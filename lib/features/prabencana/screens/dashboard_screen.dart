import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/prabencana_auth_controller.dart';
import '../controllers/prabencana_data_controller.dart';
import '../models/models.dart';
import '../prabencana_routes.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';
import 'activity_program_selector_screen.dart';

class PrabencanaDashboardScreen extends StatefulWidget {
  const PrabencanaDashboardScreen({super.key});

  @override
  State<PrabencanaDashboardScreen> createState() =>
      _PrabencanaDashboardScreenState();
}

class _PrabencanaDashboardScreenState extends State<PrabencanaDashboardScreen> {
  PrabencanaDataController get _dataController =>
      Get.find<PrabencanaDataController>();
  PrabencanaAuthController get _authController =>
      Get.find<PrabencanaAuthController>();

  @override
  void initState() {
    super.initState();
    if (!_dataController.hasLoaded) {
      _dataController.loadAll();
    }
    if (_authController.currentUser.value == null) {
      _authController.loadProfile(silent: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final counts = <String, int>{
        PrabencanaProgram.destana: _dataController.destanas.length,
        PrabencanaProgram.kencana: _dataController.kencanas.length,
        PrabencanaProgram.pestana: _dataController.pestanas.length,
        PrabencanaProgram.spab: _dataController.spabs.length,
      };
      final allActivities = _dataController.activities;
      final today = PrabencanaStore.dateKey(DateTime.now());
      final upcoming =
          allActivities
              .where(
                (PrabencanaActivity a) =>
                    a.date.compareTo(today) >= 0 &&
                    (a.status == PrabencanaStatus.scheduled ||
                        a.status == PrabencanaStatus.ongoing),
              )
              .toList()
            ..sort((a, b) => a.date.compareTo(b.date));
      final recent =
          allActivities
              .where(
                (PrabencanaActivity a) =>
                    a.status == PrabencanaStatus.completed,
              )
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));

      return PrabencanaPage(
        showBottomNav: true,
        children: <Widget>[
          _header(),
          if (_dataController.isLoading.value && !_dataController.hasLoaded)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(
                color: prabencanaOrange,
                backgroundColor: prabencanaLine,
                minHeight: 3,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: InkWell(
              onTap: () => Get.toNamed<void>(PrabencanaRoutes.agenda),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: prabencanaOrange,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x33FF8C00),
                      blurRadius: 18,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Informasi',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Data master, indikator, dan lembaga tetap dikelola melalui website. Aplikasi ini tersinkron untuk pencatatan aktivitas.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
            child: PrabencanaButton(
              label: 'Catat Aktivitas Operasional',
              icon: Icons.edit_note_rounded,
              onPressed: () {
                Get.to<void>(
                  () => ActivityProgramSelectorScreen(
                    onProgramSelected: (String program) {
                      Get.offNamed<void>(
                        PrabencanaRoutes.form,
                        arguments: <String, dynamic>{'program': program},
                      );
                    },
                  ),
                );
              },
            ),
          ),
          PrabencanaSection(
            title: 'Ringkasan',
            action: InkWell(
              onTap: _dataController.isLoading.value
                  ? null
                  : () => _dataController.loadAll(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.refresh_rounded,
                    size: 14,
                    color: _dataController.isLoading.value
                        ? prabencanaMuted
                        : prabencanaOrange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _dataController.isLoading.value
                        ? 'Memuat...'
                        : 'Muat ulang',
                    style: TextStyle(
                      color: _dataController.isLoading.value
                          ? prabencanaMuted
                          : prabencanaOrange,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _statCard(
                        counts[PrabencanaProgram.destana]!,
                        PrabencanaProgram.destana,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statCard(
                        counts[PrabencanaProgram.kencana]!,
                        PrabencanaProgram.kencana,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _statCard(
                        counts[PrabencanaProgram.pestana]!,
                        PrabencanaProgram.pestana,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statCard(
                        counts[PrabencanaProgram.spab]!,
                        PrabencanaProgram.spab,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PrabencanaSection(
            title: 'Program Prabencana',
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _programCard(
                        PrabencanaProgram.destana,
                        counts[PrabencanaProgram.destana]!,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _programCard(
                        PrabencanaProgram.kencana,
                        counts[PrabencanaProgram.kencana]!,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _programCard(
                        PrabencanaProgram.pestana,
                        counts[PrabencanaProgram.pestana]!,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _programCard(
                        PrabencanaProgram.spab,
                        counts[PrabencanaProgram.spab]!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PrabencanaSection(
            title: 'Agenda Terdekat',
            icon: Icons.calendar_month_rounded,
            action: TextButton(
              onPressed: () => Get.toNamed<void>(PrabencanaRoutes.agenda),
              child: const Text(
                'Lihat semua',
                style: TextStyle(
                  color: prabencanaOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            child: upcoming.isEmpty
                ? const PrabencanaEmpty(
                    text: 'Belum ada jadwal kegiatan yang tersedia.',
                  )
                : Column(
                    children: <Widget>[
                      for (final activity in upcoming.take(3)) ...<Widget>[
                        _agendaTile(activity),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
          PrabencanaSection(
            title: 'Aktivitas Terbaru',
            icon: Icons.assignment_outlined,
            action: TextButton(
              onPressed: () => Get.toNamed<void>(PrabencanaRoutes.history),
              child: const Text(
                'Riwayat',
                style: TextStyle(
                  color: prabencanaOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            child: recent.isEmpty
                ? const PrabencanaEmpty(text: 'Belum ada aktivitas terbaru.')
                : Column(
                    children: <Widget>[
                      for (final activity in recent.take(3)) ...<Widget>[
                        PrabencanaActivityTile(activity: activity),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
        ],
      );
    });
  }

  Widget _header() => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
    child: Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: prabencanaNavy,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              _authController.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'PRABENCANA',
                style: TextStyle(
                  color: prabencanaNavy,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Halo, ${_authController.displayName}',
                style: const TextStyle(color: prabencanaMuted, fontSize: 10.5),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => Get.toNamed<void>(PrabencanaRoutes.notifications),
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: prabencanaBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: prabencanaNavy,
                  size: 21,
                ),
              ),
              Positioned(
                right: 9,
                top: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: prabencanaOrange,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _statCard(int count, String program) => PrabencanaCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          count.toString(),
          style: const TextStyle(
            color: prabencanaNavy,
            fontSize: 25,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Terdaftar $program',
          style: const TextStyle(
            color: prabencanaMuted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _programCard(String program, int count) => PrabencanaCard(
    onTap: () => Get.toNamed<void>(
      PrabencanaRoutes.portal,
      arguments: <String, dynamic>{'program': program},
    ),
    padding: const EdgeInsets.all(13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: PrabencanaProgram.color(program),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            PrabencanaProgram.icon(program),
            color: PrabencanaProgram.foreground(program),
            size: 23,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          program,
          style: const TextStyle(
            color: prabencanaNavy,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          PrabencanaProgram.fullName(program),
          style: const TextStyle(
            color: prabencanaMuted,
            fontSize: 9.5,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Text(
              '$count data',
              style: const TextStyle(
                color: prabencanaOrange,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_forward_rounded,
              color: prabencanaOrange,
              size: 13,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _agendaTile(PrabencanaActivity activity) {
    final date = DateTime.tryParse(activity.date);
    return PrabencanaCard(
      onTap: () => Get.toNamed<void>(PrabencanaRoutes.agenda),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: prabencanaNavy,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  date?.day.toString() ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                Text(
                  date == null ? '' : _month(date.month),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: <Widget>[
                    PrabencanaBadge.program(activity.program),
                    PrabencanaBadge.status(activity.status),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${activity.name} • ${_dataController.programName(activity.program, activity.refId)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: prabencanaInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${activity.location} • ${PrabencanaStore.formatDate(activity.date)}${activity.time == null ? '' : ', ${activity.time} WIB'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: prabencanaMuted, fontSize: 9.5),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFA0AEC0)),
        ],
      ),
    );
  }

  String _month(int month) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return months[month - 1];
  }
}
