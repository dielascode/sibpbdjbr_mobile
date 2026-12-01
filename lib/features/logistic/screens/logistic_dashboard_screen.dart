import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/logistic_auth_controller.dart';
import '../controllers/logistic_stock_controller.dart';
import '../controllers/logistic_incoming_controller.dart';
import '../controllers/logistic_outgoing_controller.dart';

import '../models/logistic_models.dart';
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
  Widget build(BuildContext context) {
    final stockController = Get.isRegistered<LogisticStockController>()
        ? Get.find<LogisticStockController>()
        : Get.put(LogisticStockController());
    final incomingController = Get.isRegistered<LogisticIncomingController>()
        ? Get.find<LogisticIncomingController>()
        : Get.put(LogisticIncomingController());
    final outgoingController = Get.isRegistered<LogisticOutgoingController>()
        ? Get.find<LogisticOutgoingController>()
        : Get.put(LogisticOutgoingController());

    return Obx(() {
      final today = DateTime.now();
      final monthKey =
          '${today.year}-${today.month.toString().padLeft(2, '0')}';
      final inCount = incomingController.transactions
          .where((row) => _dashboardDate(row).startsWith(monthKey)).length;
      final outCount = outgoingController.transactions
          .where((row) => _dashboardDate(row).startsWith(monthKey)).length;
      final activeItems = stockController.totalItems > 0
          ? stockController.totalItems
          : stockController.stocks.where((item) => item.isActive).length;
      final emptyItems = stockController.stocks
          .where((item) => item.totalQtyAvailable <= 0)
          .toList();
      final lowItems = stockController.stocks
          .where((item) =>
              item.totalQtyAvailable > 0 && item.totalQtyAvailable <= 10)
          .toList();
      final emptyCount = emptyItems.length;
      final lowCount = lowItems.length;
      final totalBatches = stockController.totalBatches;
      final totalAvailable = stockController.totalAvailable.round();
      final alertCount = emptyCount + lowCount;
      final officerName = Get.isRegistered<LogisticAuthController>()
          ? (Get.find<LogisticAuthController>().user['name']?.toString() ??
              'Petugas')
          : 'Petugas';
      final recent = <Map<String, dynamic>>[
        ...incomingController.transactions
            .map((row) => {...row, '_dashboard_type': 'in'}),
        ...outgoingController.transactions
            .map((row) => {...row, '_dashboard_type': 'out'}),
      ]..sort((a, b) => _dashboardDate(b).compareTo(_dashboardDate(a)));
      final hour = today.hour;
      final greeting = hour < 11
          ? 'Selamat pagi'
          : (hour < 15 ? 'Selamat siang' : (hour < 18 ? 'Selamat sore' : 'Selamat malam'));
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
                              if (alertCount > 0)
                                Positioned(
                                  right: 5,
                                  top: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: logisticOrange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$alertCount',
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
                        '$greeting, $officerName',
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
                    if (alertCount > 0)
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
                                      '${emptyCount > 0 ? '$emptyCount stok kosong' : ''}${emptyCount > 0 && lowCount > 0 ? ' · ' : ''}${lowCount > 0 ? '$lowCount stok menipis' : ''}',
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
                            count: totalBatches,
                            label: 'Total batch aktif',
                            icon: Icons.layers_outlined,
                            color: logisticNavy100,
                            iconColor: logisticNavy,
                            onTap: () => _open(
                              context,
                              const LogisticStockScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _AlertMetric(
                            count: totalAvailable,
                            label: 'Total unit tersedia',
                            icon: Icons.inventory_outlined,
                            color: logisticOk50,
                            iconColor: logisticOk,
                            onTap: () => _open(
                              context,
                              const LogisticStockScreen(),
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
                    if (alertCount == 0)
                      const LogisticCard(
                        child: Text(
                          'Tidak ada peringatan stok saat ini.',
                          style: TextStyle(color: logisticMute, fontSize: 12),
                        ),
                      )
                    else
                      ...[...emptyItems, ...lowItems].take(3).map((item) {
                        final isEmpty = item.totalQtyAvailable <= 0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LogisticCard(
                            padding: const EdgeInsets.all(12),
                            onTap: () => _open(
                              context,
                              LogisticStockScreen(
                                initialStatus: isEmpty ? 'empty' : 'low',
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isEmpty
                                        ? logisticBad50
                                        : logisticOrange50,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    isEmpty
                                        ? Icons.error_outline_rounded
                                        : Icons.trending_down_rounded,
                                    size: 18,
                                    color: isEmpty
                                        ? logisticBad
                                        : const Color(0xFFA84D00),
                                  ),
                                ),
                                const SizedBox(width: 10),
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
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: logisticNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isEmpty
                                            ? 'Stok habis (${item.itemCode})'
                                            : 'Sisa ${logisticNumber(item.totalQtyAvailable)} ${item.unitName}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isEmpty
                                              ? logisticBad
                                              : logisticMute,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                LogisticBadge(
                                  isEmpty ? 'Kosong' : 'Menipis',
                                  background: isEmpty
                                      ? logisticBad50
                                      : logisticOrange50,
                                  foreground: isEmpty
                                      ? logisticBad
                                      : const Color(0xFFA84D00),
                                ),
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
                      ...recent.take(5).map(
                        (tx) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _RecentTxCard(
                            tx: tx,
                            onTap: () => _open(
                              context,
                              LogisticTransactionDetailScreen(
                                number: _dashboardNumber(tx),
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
    });
  }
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
  final Map<String, dynamic> tx;
  final VoidCallback onTap;
  const _RecentTxCard({required this.tx, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isIn = tx['_dashboard_type'] == 'in';
    final number = _dashboardNumber(tx);
    final date = DateTime.tryParse(_dashboardDate(tx));
    final warehouse = (tx['warehouse_name'] ?? tx['warehouse'] ?? tx['warehouse_id'] ?? '—').toString();
    final counterparty = (tx['source_name'] ?? tx['source'] ?? tx['recipient'] ?? tx['recipient_name'] ?? '—').toString();
    return LogisticCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: isIn ? logisticOk50 : logisticNavy100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isIn ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 18, color: isIn ? logisticOk : logisticNavy,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(children: <Widget>[
                  Expanded(child: Text(number, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: logisticNavy))),
                  const SizedBox(width: 5),
                  LogisticBadge(isIn ? 'Masuk' : 'Keluar',
                    background: isIn ? logisticOk50 : logisticNavy100,
                    foreground: isIn ? logisticOk : logisticNavy),
                ]),
                const SizedBox(height: 4),
                Text(_dashboardItemSummary(tx), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: logisticInk, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('${date == null ? 'Tanggal tidak tersedia' : logisticDate(date)} · $warehouse · $counterparty',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9.5, color: logisticMute)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _dashboardDate(Map<String, dynamic> row) =>
    (row['date'] ?? row['transaction_date'] ?? row['created_at'] ?? row['tanggal'] ?? '')
        .toString().split('T').first;

String _dashboardNumber(Map<String, dynamic> row) =>
    (row['number'] ?? row['transaction_number'] ?? row['transaction_code'] ??
      row['code'] ?? row['document_number'] ?? row['id'] ?? 'Transaksi').toString();

String _dashboardItemSummary(Map<String, dynamic> row) {
  final rawLines = row['lines'] ?? row['details'] ?? row['items'];
  if (rawLines is List && rawLines.isNotEmpty) {
    final names = rawLines.take(2).map((line) {
      if (line is Map) {
        final item = line['item'];
        return (line['item_name'] ?? line['name'] ?? line['barang'] ??
          (item is Map ? item['name'] : null) ?? 'Barang').toString();
      }
      return 'Barang';
    }).toList();
    return '${names.join(', ')}${rawLines.length > 2 ? ' +${rawLines.length - 2} lainnya' : ''}';
  }
  return (row['item_name'] ?? row['name'] ?? row['description'] ?? 'Transaksi barang').toString();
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
