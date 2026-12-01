import 'package:flutter/material.dart';

import '../../controllers/data laporan/data_laporan_controller.dart';
import '../../models/data_laporan/laporan_item_model.dart';
import '../../widgets/data_laporan/data_laporan_header.dart';
import '../../widgets/data_laporan/ekspor_laporan_button.dart';
import '../../widgets/data_laporan/laporan_item_tile.dart';
import '../../widgets/data_laporan/laporan_period_filter_bar.dart';
import '../../widgets/data_laporan/laporan_status_filter_bar.dart';
import '../../widgets/data_laporan/pusdalop_hero_search_card.dart';
import '../detail_laporan/pusdalop_detail_screen.dart';

class DataLaporanScreen extends StatefulWidget {
  const DataLaporanScreen({super.key});

  @override
  State<DataLaporanScreen> createState() => _DataLaporanScreenState();
}

class _DataLaporanScreenState extends State<DataLaporanScreen> {
  final DataLaporanController _controller = DataLaporanController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openDetail(LaporanItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PusdalopDetailScreen(report: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final todayList = _controller.todayReports;
            final yesterdayList = _controller.yesterdayReports;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                DataLaporanHeader(
                  title: 'Laporan Bencana',
                  subtitle: '${todayList.length + yesterdayList.length} laporan terdaftar',
                  onSearchIconTap: () => _searchFocusNode.requestFocus(),
                ),
                const SizedBox(height: 16),
                PusdalopHeroSearchCard(
                  searchController: _searchController,
                  focusNode: _searchFocusNode,
                  onSearchChanged: _controller.setSearchQuery,
                ),
                const SizedBox(height: 14),
                LaporanStatusFilterBar(
                  selectedFilter: _controller.selectedStatusFilter,
                  onSelected: _controller.setStatusFilter,
                ),
                const SizedBox(height: 12),
                LaporanPeriodFilterBar(
                  periodText: '30 Sep 2026',
                  selectedSubdistrict: _controller.selectedSubdistrict,
                  subdistricts: _controller.subdistricts,
                  onSubdistrictChanged: _controller.setSubdistrictFilter,
                ),
                if (todayList.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Hari ini',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._buildReportTiles(todayList),
                ],
                if (yesterdayList.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Kemarin',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._buildReportTiles(yesterdayList),
                ],
                if (todayList.isEmpty && yesterdayList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Tidak ada laporan yang sesuai filter.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                EksporLaporanButton(onTap: _controller.onExportTap),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildReportTiles(List<LaporanItemModel> items) {
    return List.generate(items.length, (index) {
      final item = items[index];
      return Column(
        children: [
          LaporanItemTile(item: item, onTap: () => _openDetail(item)),
          if (index < items.length - 1)
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
        ],
      );
    });
  }
}
