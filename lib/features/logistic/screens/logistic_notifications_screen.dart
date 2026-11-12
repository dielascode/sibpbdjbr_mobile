import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_stock_screen.dart';

class LogisticNotificationsScreen extends StatefulWidget {
  final String initialFilter;
  const LogisticNotificationsScreen({super.key, this.initialFilter = 'all'});

  @override
  State<LogisticNotificationsScreen> createState() =>
      _LogisticNotificationsScreenState();
}

class _LogisticNotificationsScreenState
    extends State<LogisticNotificationsScreen> {
  late String _filter;
  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      final all = store.visibleNotices;
      final list = all.where((n) {
        if (_filter == 'all') return true;
        if (_filter == 'upcoming')
          return <String>{'critical', 'soon', 'watch'}.contains(n.kind);
        return n.kind == _filter;
      }).toList();
      int count(String type) => all
          .where(
            (n) => type == 'all'
                ? true
                : type == 'upcoming'
                ? <String>{'critical', 'soon', 'watch'}.contains(n.kind)
                : n.kind == type,
          )
          .length;
      final filters = <MapEntry<String, String>>[
        const MapEntry('all', 'Semua'),
        const MapEntry('expired', 'Kedaluwarsa'),
        const MapEntry('critical', 'Kritis'),
        const MapEntry('soon', 'Segera'),
        const MapEntry('watch', 'Dipantau'),
        const MapEntry('low', 'Menipis'),
        const MapEntry('empty', 'Kosong'),
      ];
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Notifikasi',
          subtitle: store.unreadCount > 0
              ? '${store.unreadCount} belum dibaca'
              : 'Semua sudah dibaca',
          actions: <Widget>[
            if (store.unreadCount > 0)
              IconButton(
                onPressed: store.markAllNoticesRead,
                tooltip: 'Tandai semua dibaca',
                icon: const Icon(Icons.done_all_rounded, color: logisticNavy),
              ),
          ],
        ),
        body: Column(
          children: <Widget>[
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(15, 9, 15, 3),
                children: <Widget>[
                  if (_filter == 'upcoming')
                    _NotificationChip(
                      label: 'Akan kedaluwarsa ✕',
                      selected: true,
                      onTap: () => setState(() => _filter = 'all'),
                    ),
                  for (final entry in filters) ...<Widget>[
                    _NotificationChip(
                      label: '${entry.value} (${count(entry.key)})',
                      selected: _filter == entry.key,
                      onTap: () => setState(() => _filter = entry.key),
                    ),
                    const SizedBox(width: 7),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 7, 15, 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ambang: kritis ≤ ${store.criticalDays} hari · segera ≤ ${store.soonDays} hari · dipantau ≤ ${store.watchDays} hari (dapat diubah di Akun).',
                  style: const TextStyle(
                    color: logisticMute,
                    fontSize: 9.5,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(25),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 38,
                              color: logisticMute,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Tidak ada notifikasi',
                              style: TextStyle(
                                color: logisticNavy,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tidak ada peringatan untuk kategori ini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: logisticMute,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final notice = list[index];
                        final item = store.itemById(notice.itemId);
                        if (item == null) return const SizedBox.shrink();
                        final wasRead = store.isNoticeRead(notice.id);
                        final detail = _notificationText(notice, item);
                        return LogisticCard(
                          padding: const EdgeInsets.all(13),
                          borderColor: wasRead
                              ? logisticLine
                              : logisticNavy.withOpacity(.25),
                          onTap: () {
                            store.markNoticeRead(notice.id);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LogisticStockDetailScreen(
                                  itemId: item.id,
                                  initialWarehouse: notice.warehouseId,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 9,
                                height: 9,
                                margin: const EdgeInsets.only(top: 5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: wasRead
                                      ? logisticLine
                                      : _noticeDot(notice.kind),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: logisticNavy,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        LogisticBadge.notice(notice.kind),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      detail,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: logisticInk,
                                        height: 1.45,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${logisticWarehouseName(notice.warehouseId)} · ${logisticNumber(notice.quantity)} ${item.unit}',
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        color: logisticMute,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (!wasRead)
                                      const Padding(
                                        padding: EdgeInsets.only(top: 5),
                                        child: Text(
                                          'BELUM DIBACA',
                                          style: TextStyle(
                                            fontSize: 8,
                                            letterSpacing: .7,
                                            color: logisticNavy,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: logisticMute,
                                size: 18,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    },
  );

  String _notificationText(LogisticNotice n, LogisticItem item) {
    if (n.kind == 'expired')
      return 'Batch ${n.batch?.batchCode ?? '—'} sudah kedaluwarsa (${n.batch?.expiry == null ? 'tanggal tidak tersedia' : logisticDate(DateTime.parse(n.batch!.expiry!))}). Sisa ${logisticNumber(n.quantity)} tidak dapat dikeluarkan.';
    if (n.kind == 'empty')
      return 'Stok layak pakai habis. Catat penerimaan bila barang sudah diterima.';
    if (n.kind == 'low')
      return 'Stok ${logisticNumber(n.quantity)} sudah di bawah atau sama dengan batas minimum ${logisticNumber(n.minimum ?? item.minimum)}.';
    final days = n.days ?? 0;
    final when = days < 0
        ? 'lewat ${-days} hari'
        : days == 0
        ? 'hari ini'
        : '$days hari lagi';
    return 'Batch ${n.batch?.batchCode ?? '—'} kedaluwarsa ${n.batch?.expiry == null ? '—' : logisticDate(DateTime.parse(n.batch!.expiry!))} · $when. Sisa ${logisticNumber(n.quantity)}.';
  }

  Color _noticeDot(String kind) {
    if (kind == 'expired' || kind == 'critical' || kind == 'empty')
      return logisticBad;
    if (kind == 'watch') return logisticWarn;
    return logisticOrange;
  }
}

class _NotificationChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NotificationChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 2),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? logisticNavy : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? logisticNavy : logisticLine),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            color: selected ? Colors.white : logisticMute,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}
