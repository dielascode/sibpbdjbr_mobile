import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_notifications_screen.dart';
import 'logistic_report_screen.dart';
import 'logistic_stock_screen.dart';
import 'logistic_transaction_form_screen.dart';
import 'logistic_transactions_screen.dart';

class LogisticDashboardScreen extends StatelessWidget {
  const LogisticDashboardScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      final today = DateTime.now();
      final monthKey =
          '${today.year}-${today.month.toString().padLeft(2, '0')}';
      final monthTransactions = store.transactions
          .where((t) => t.date.startsWith(monthKey))
          .toList();
      final inCount = monthTransactions.where((t) => t.isIncoming).length;
      final outCount = monthTransactions.where((t) => !t.isIncoming).length;
      final activeItems = store.items.where((i) => i.active).length;
      final lowCount = store.stockSummaries
          .where((r) => r.status == 'low')
          .length;
      final emptyCount = store.stockSummaries
          .where((r) => r.status == 'empty')
          .length;
      final expiredCount = store.visibleNotices
          .where((n) => n.kind == 'expired')
          .length;
      final criticalCount = store.visibleNotices
          .where((n) => n.kind == 'critical')
          .length;
      final upcomingCount = store.visibleNotices
          .where((n) => <String>{'critical', 'soon', 'watch'}.contains(n.kind))
          .length;
      final alerts = store.visibleNotices.take(4).toList();
      final recent = store.recentTransactions.take(5).toList();
      final hour = today.hour;
      final greeting = hour < 11
          ? 'Selamat pagi'
          : (hour < 15
                ? 'Selamat siang'
                : (hour < 18 ? 'Selamat sore' : 'Selamat malam'));
      return Scaffold(
        backgroundColor: logisticBg,
        body: SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 19),
                  decoration: const BoxDecoration(
                    color: logisticNavy,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(24),
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.inventory_2_rounded,
                              color: logisticOrange,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'LOGISTIK',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    letterSpacing: .6,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Seksi Gudang · BPBD Kab. Jember',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Stack(
                            children: <Widget>[
                              IconButton(
                                onPressed: () => _open(
                                  context,
                                  const LogisticNotificationsScreen(),
                                ),
                                icon: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ),
                              if (store.unreadCount > 0)
                                Positioned(
                                  right: 5,
                                  top: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: logisticOrange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${store.unreadCount > 9 ? '9+' : store.unreadCount}',
                                      style: const TextStyle(
                                        fontSize: 8,
                                        color: logisticNavy,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '$greeting, Dewi',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pemantauan gudang\n${logisticMonthLabel(today)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 23,
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () =>
                            _open(context, const LogisticStockScreen()),
                        borderRadius: BorderRadius.circular(13),
                        child: Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Row(
                            children: <Widget>[
                              Icon(
                                Icons.search_rounded,
                                color: logisticMute,
                                size: 20,
                              ),
                              SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Cari nama atau kode barang…',
                                  style: TextStyle(
                                    color: logisticMute,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    if (expiredCount + criticalCount + emptyCount > 0)
                      InkWell(
                        onTap: () =>
                            _open(context, const LogisticNotificationsScreen()),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: logisticOrange,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: logisticNavy.withOpacity(.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.warning_amber_rounded,
                                  color: logisticNavy,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Text(
                                      'Perlu tindakan',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: logisticNavy,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${expiredCount > 0 ? '$expiredCount batch kedaluwarsa' : ''}${expiredCount > 0 && criticalCount > 0 ? ' · ' : ''}${criticalCount > 0 ? '$criticalCount batch kritis' : ''}${(expiredCount + criticalCount > 0 && emptyCount > 0) ? ' · ' : ''}${emptyCount > 0 ? '$emptyCount stok kosong' : ''}',
                                      style: const TextStyle(
                                        color: logisticNavy,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: logisticNavy,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const LogisticSectionTitle('Aksi utama'),
                    Row(
                      children: <Widget>[
                        _ActionTile(
                          icon: Icons.south_west_rounded,
                          label: 'Barang\nMasuk',
                          color: logisticOk50,
                          iconColor: logisticOk,
                          onTap: () => _open(
                            context,
                            const LogisticTransactionFormScreen(type: 'in'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ActionTile(
                          icon: Icons.north_east_rounded,
                          label: 'Barang\nKeluar',
                          color: logisticOrange50,
                          iconColor: const Color(0xFFA84D00),
                          onTap: () => _open(
                            context,
                            const LogisticTransactionFormScreen(type: 'out'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ActionTile(
                          icon: Icons.inventory_2_outlined,
                          label: 'Daftar\nStok',
                          color: logisticNavy100,
                          iconColor: logisticNavy,
                          onTap: () =>
                              _open(context, const LogisticStockScreen()),
                        ),
                        const SizedBox(width: 8),
                        _ActionTile(
                          icon: Icons.bar_chart_rounded,
                          label: 'Laporan',
                          color: logisticNavy100,
                          iconColor: logisticNavy,
                          onTap: () =>
                              _open(context, const LogisticReportScreen()),
                        ),
                      ],
                    ),
                    const LogisticSectionTitle('Ringkasan bulan ini'),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SummaryCountCard(
                            title: 'Transaksi masuk',
                            count: inCount,
                            subtitle:
                                '1–${today.day} ${logisticMonths[today.month - 1]}',
                            color: logisticNavy,
                            light: false,
                            icon: Icons.south_west_rounded,
                            onTap: () => _open(
                              context,
                              const LogisticTransactionsScreen(type: 'in'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SummaryCountCard(
                            title: 'Transaksi keluar',
                            count: outCount,
                            subtitle:
                                '1–${today.day} ${logisticMonths[today.month - 1]}',
                            color: logisticOrange,
                            light: true,
                            icon: Icons.north_east_rounded,
                            onTap: () => _open(
                              context,
                              const LogisticTransactionsScreen(type: 'out'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SmallMetric(
                            count: activeItems,
                            label: 'Jenis barang',
                            icon: Icons.inventory_2_outlined,
                            color: logisticNavy100,
                            iconColor: logisticNavy,
                            onTap: () =>
                                _open(context, const LogisticStockScreen()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SmallMetric(
                            count: lowCount,
                            label: 'Stok menipis',
                            icon: Icons.trending_down_rounded,
                            color: logisticOrange50,
                            iconColor: const Color(0xFFA84D00),
                            onTap: () => _open(
                              context,
                              const LogisticStockScreen(initialStatus: 'low'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SmallMetric(
                            count: emptyCount,
                            label: 'Stok kosong',
                            icon: Icons.inventory_rounded,
                            color: logisticBad50,
                            iconColor: logisticBad,
                            onTap: () => _open(
                              context,
                              const LogisticStockScreen(initialStatus: 'empty'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _AlertMetric(
                            count: upcomingCount,
                            label: 'Batch akan kedaluwarsa',
                            icon: Icons.timer_outlined,
                            color: logisticWarn50,
                            iconColor: logisticWarn,
                            onTap: () => _open(
                              context,
                              const LogisticNotificationsScreen(
                                initialFilter: 'upcoming',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _AlertMetric(
                            count: expiredCount,
                            label: 'Batch kedaluwarsa',
                            icon: Icons.event_busy_outlined,
                            color: logisticBad50,
                            iconColor: logisticBad,
                            onTap: () => _open(
                              context,
                              const LogisticNotificationsScreen(
                                initialFilter: 'expired',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    LogisticSectionTitle(
                      'Peringatan stok',
                      actionLabel: 'Lihat semua',
                      onAction: () =>
                          _open(context, const LogisticNotificationsScreen()),
                    ),
                    if (alerts.isEmpty)
                      const LogisticCard(
                        child: Text(
                          'Tidak ada peringatan stok saat ini.',
                          style: TextStyle(color: logisticMute, fontSize: 12),
                        ),
                      )
                    else
                      ...alerts.map((notice) {
                        final item = store.itemById(notice.itemId);
                        if (item == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LogisticCard(
                            padding: const EdgeInsets.all(12),
                            onTap: () => _open(
                              context,
                              LogisticStockDetailScreen(itemId: item.id),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: logisticNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${logisticWarehouseName(notice.warehouseId)}${notice.batch == null ? '' : ' · ${notice.batch!.batchCode}'} · ${logisticNumber(notice.quantity)} ${item.unit}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: logisticMute,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                LogisticBadge.notice(notice.kind),
                              ],
                            ),
                          ),
                        );
                      }),
                    LogisticSectionTitle(
                      'Aktivitas terbaru',
                      actionLabel: 'Riwayat',
                      onAction: () =>
                          _open(context, const LogisticTransactionsScreen()),
                    ),
                    if (recent.isEmpty)
                      const LogisticCard(
                        child: Text(
                          'Belum ada transaksi yang dicatat.',
                          style: TextStyle(fontSize: 12, color: logisticMute),
                        ),
                      )
                    else
                      ...recent.map(
                        (tx) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _RecentTxCard(
                            tx: tx,
                            onTap: () => _open(
                              context,
                              LogisticTransactionDetailScreen(
                                number: tx.number,
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                  ]),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.fromLTRB(3, 12, 3, 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: logisticLine),
        ),
        child: Column(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 21),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                height: 1.25,
                color: logisticNavy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SummaryCountCard extends StatelessWidget {
  final String title;
  final int count;
  final String subtitle;
  final Color color;
  final bool light;
  final IconData icon;
  final VoidCallback onTap;
  const _SummaryCountCard({
    required this.title,
    required this.count,
    required this.subtitle,
    required this.color,
    required this.light,
    required this.icon,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(17),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                icon,
                size: 14,
                color: light ? logisticNavy : Colors.white70,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: light ? logisticNavy : Colors.white70,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 29,
              color: light ? logisticNavy : Colors.white,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 9.5,
              color: light ? logisticNavy : Colors.white60,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SmallMetric extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;
  const _SmallMetric({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: logisticLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(height: 7),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 20,
                color: logisticNavy,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                height: 1.25,
                color: logisticMute,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AlertMetric extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;
  const _AlertMetric({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: logisticLine),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                      color: logisticNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9,
                      height: 1.2,
                      color: logisticMute,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RecentTxCard extends StatelessWidget {
  final LogisticTransaction tx;
  final VoidCallback onTap;
  const _RecentTxCard({required this.tx, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final isIn = tx.isIncoming;
    return LogisticCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isIn ? logisticOk50 : logisticNavy100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isIn ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 18,
              color: isIn ? logisticOk : logisticNavy,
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
                        tx.number,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: logisticNavy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    LogisticBadge(
                      tx.isIncoming ? 'Masuk' : 'Keluar',
                      background: isIn ? logisticOk50 : logisticNavy100,
                      foreground: isIn ? logisticOk : logisticNavy,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _summary(tx),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: logisticInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${logisticDate(DateTime.parse(tx.date))} · ${logisticWarehouseName(tx.warehouseId)} · ${tx.isIncoming ? tx.sourceLabel : (tx.recipient ?? '—')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9.5, color: logisticMute),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _summary(LogisticTransaction tx) {
    final store = LogisticStore.instance;
    final names = tx.lines
        .map((l) => store.itemById(l.itemId)?.name ?? 'Barang')
        .toList();
    return names.length <= 2
        ? names.join(', ')
        : '${names.take(2).join(', ')} +${names.length - 2} lainnya';
  }
}

class _WeeklyChart extends StatelessWidget {
  final List<LogisticTransaction> transactions;
  const _WeeklyChart({required this.transactions});
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final groups = <Map<String, int>>[];
    for (int from = 1; from <= today.day; from += 7) {
      final to = (from + 6 < today.day) ? from + 6 : today.day;
      int ins = 0, outs = 0;
      for (final tx in transactions) {
        final day = int.tryParse(tx.date.substring(8, 10)) ?? 0;
        if (day >= from && day <= to) tx.isIncoming ? ins++ : outs++;
      }
      groups.add(<String, int>{'from': from, 'to': to, 'in': ins, 'out': outs});
    }
    final maxValue = groups.fold<int>(
      1,
      (v, g) => [v, g['in']!, g['out']!].reduce((a, b) => a > b ? a : b),
    );
    return SizedBox(
      height: 118,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final group in groups)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        _ChartBar(
                          value: group['in']!,
                          maxValue: maxValue,
                          color: logisticNavy,
                        ),
                        const SizedBox(width: 4),
                        _ChartBar(
                          value: group['out']!,
                          maxValue: maxValue,
                          color: logisticOrange,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${group['from']}–${group['to']}',
                    style: const TextStyle(
                      fontSize: 8.5,
                      color: logisticMute,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final int value;
  final int maxValue;
  final Color color;
  const _ChartBar({
    required this.value,
    required this.maxValue,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: value == 0 ? 4.0 : (value / maxValue * 72).clamp(4, 72).toDouble(),
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    ),
  );
}
