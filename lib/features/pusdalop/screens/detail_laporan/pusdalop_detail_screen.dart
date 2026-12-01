import 'package:flutter/material.dart';

import '../../controllers/detail laporan/pusdalop_detail_controller.dart';
import '../../models/data_laporan/laporan_item_model.dart';
import '../../widgets/detail laporan/detail_app_bar.dart';
import '../../widgets/detail laporan/detail_bottom_actions.dart';
import '../../widgets/detail laporan/incident_hero_banner.dart';
import '../../widgets/detail laporan/incident_info_section.dart';
import '../../widgets/detail laporan/response_team_card.dart';

class PusdalopDetailScreen extends StatefulWidget {
  final LaporanItemModel report;

  const PusdalopDetailScreen({super.key, required this.report});

  @override
  State<PusdalopDetailScreen> createState() => _PusdalopDetailScreenState();
}

class _PusdalopDetailScreenState extends State<PusdalopDetailScreen> {
  late final PusdalopDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PusdalopDetailController(initialReport: widget.report);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detail = _controller.detail;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: DetailAppBar(
        title: 'Detail Laporan',
        reportCode: detail.reportCode,
        onBack: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          IncidentHeroBanner(
            statusLabel: detail.statusLabel,
            reportedTime: detail.reportedTime,
            disasterType: detail.disasterType,
            locationText: detail.locationText,
          ),
          const SizedBox(height: 20),
          IncidentInfoSection(
            menus: detail.infoMenus,
            onItemTap: (menu) => _controller.onMenuTap(context, menu),
          ),
          const SizedBox(height: 20),
          ResponseTeamSection(
            team: detail.responseTeam,
            onEditTap: () => _controller.onChangeTeamTap(context),
            onCallCommanderTap: () => _controller.onCallCommanderTap(),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: DetailBottomActions(
            onHistoryTap: () => _controller.onHistoryTap(context),
            onMapTap: () => _controller.onMapTap(),
          ),
        ),
      ),
    );
  }
}
