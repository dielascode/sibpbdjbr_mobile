import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/data_laporan/laporan_item_model.dart';
import '../services/pusdalop_service.dart';
import 'detail_laporan/pusdalop_detail_screen.dart';

class NotifikasiPusdalopScreen extends StatefulWidget {
  const NotifikasiPusdalopScreen({super.key});

  @override
  State<NotifikasiPusdalopScreen> createState() =>
      _NotifikasiPusdalopScreenState();
}

class _NotifikasiPusdalopScreenState extends State<NotifikasiPusdalopScreen> {
  final PusdalopService _service = PusdalopService();
  bool _isLoading = true;
  String? _errorMessage;
  List<_LaporanNotifikasi> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _service.getReports(perPage: 100);
      final dataField = response['data'];
      final rawList = dataField is Map ? dataField['data'] : dataField;

      if (rawList is! List) {
        throw const FormatException('Format daftar laporan tidak valid.');
      }

      final notifications = <_LaporanNotifikasi>[];
      for (final item in rawList) {
        if (item is! Map) continue;

        final status =
            item['validation_status']?.toString().toLowerCase() ?? '';
        if (!{'pending', 'approved', 'rejected'}.contains(status)) continue;

        final id = item['id']?.toString();
        if (id == null || id.isEmpty) continue;

        final date = item['date']?.toString() ?? '';
        final incidentName =
            item['incident_name']?.toString() ?? 'Laporan bencana';
        final subdistrict = item['subdistrict_name']?.toString() ?? '-';
        final village = item['village_name']?.toString() ?? '-';
        final statusCopy = switch (status) {
          'approved' => (
            'Laporan sudah divalidasi',
            'Laporan $incidentName di $village, $subdistrict sudah divalidasi.',
            Icons.verified_outlined,
            const Color(0xFF16A34A),
          ),
          'rejected' => (
            'Laporan ditolak',
            'Laporan $incidentName di $village, $subdistrict ditolak.',
            Icons.cancel_outlined,
            const Color(0xFFDC2626),
          ),
          _ => (
            'Laporan baru masuk',
            'Laporan $incidentName di $village, $subdistrict menunggu validasi Kepala Pusdalops.',
            Icons.assignment_outlined,
            const Color(0xFFEA580C),
          ),
        };

        notifications.add(
          _LaporanNotifikasi(
            id: id,
            title: statusCopy.$1,
            body: statusCopy.$2,
            icon: statusCopy.$3,
            color: statusCopy.$4,
            date: date,
            incidentName: incidentName,
            subdistrict: subdistrict,
            village: village,
            status: status,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _openReport(_LaporanNotifikasi notification) {
    final statusType = switch (notification.status) {
      'approved' => LaporanStatusType.selesai,
      'pending' => LaporanStatusType.baru,
      _ => LaporanStatusType.ditangani,
    };

    Get.to<void>(
      () => PusdalopDetailScreen(
        report: LaporanItemModel(
          reportCode: 'LP-${notification.id}',
          disasterType: notification.incidentName,
          subdistrict: notification.subdistrict,
          village: notification.village,
          reportedTime: notification.date,
          dayGroup: 'Laporan',
          statusType: statusType,
          validationStatus: notification.status,
          icon: notification.icon,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('Notifikasi Pusdalops'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF12385F),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadNotifications,
            tooltip: 'Segarkan notifikasi',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _loadNotifications,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          : _notifications.isEmpty
          ? const Center(
              child: Text(
                'Belum ada notifikasi laporan.',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFE5ECF3)),
                    ),
                    child: ListTile(
                      onTap: () => _openReport(notification),
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor: notification.color.withValues(
                          alpha: .12,
                        ),
                        child: Icon(
                          notification.icon,
                          color: notification.color,
                        ),
                      ),
                      title: Text(
                        notification.title,
                        style: const TextStyle(
                          color: Color(0xFF12385F),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          '${notification.body}\nLP-${notification.id} • ${notification.date}',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _LaporanNotifikasi {
  const _LaporanNotifikasi({
    required this.id,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.date,
    required this.incidentName,
    required this.subdistrict,
    required this.village,
    required this.status,
  });

  final String id;
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final String date;
  final String incidentName;
  final String subdistrict;
  final String village;
  final String status;
}
