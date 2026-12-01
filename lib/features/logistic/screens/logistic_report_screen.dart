import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/logistic_incoming_controller.dart';
import '../controllers/logistic_outgoing_controller.dart';
import '../controllers/logistic_stock_controller.dart';
import '../models/logistic_models.dart';
import '../widgets/logistic_widgets.dart';

class LogisticReportScreen extends StatefulWidget {
  const LogisticReportScreen({super.key});
  @override
  State<LogisticReportScreen> createState() => _LogisticReportScreenState();
}

class _LogisticReportScreenState extends State<LogisticReportScreen> {
  late int _year;
  late int _month;
  String _warehouse = 'all';

  late final LogisticIncomingController _incomingController;
  late final LogisticOutgoingController _outgoingController;
  late final LogisticStockController _stockController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _incomingController = Get.isRegistered<LogisticIncomingController>()
        ? Get.find<LogisticIncomingController>()
        : Get.put(LogisticIncomingController());
    _outgoingController = Get.isRegistered<LogisticOutgoingController>()
        ? Get.find<LogisticOutgoingController>()
        : Get.put(LogisticOutgoingController());
    _stockController = Get.isRegistered<LogisticStockController>()
        ? Get.find<LogisticStockController>()
        : Get.put(LogisticStockController());
  }

  String _txDate(Map<String, dynamic> row) =>
      (row['date'] ?? row['transaction_date'] ?? row['created_at'] ?? row['tanggal'] ?? '')
          .toString()
          .split('T')
          .first;

  String _txWarehouse(Map<String, dynamic> row) =>
      (row['warehouse_name'] ?? row['warehouse'] ?? row['gudang'] ?? 'Gudang').toString();

  Future<void> _exportCsv(
    BuildContext context,
    List<Map<String, dynamic>> incoming,
    List<Map<String, dynamic>> outgoing,
  ) async {
    if (incoming.isEmpty && outgoing.isEmpty) {
      logisticMessage(context, 'Tidak ada transaksi untuk diekspor pada periode ini.');
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('Jenis,Nomor,Tanggal,Gudang,Sumber/Penerima,Keterangan');
    String esc(dynamic v) =>
        '"${(v ?? '').toString().replaceAll('"', '""').replaceAll('\n', ' ')}"';

    for (final tx in incoming) {
      buffer.writeln([
        esc('Masuk'),
        esc(tx['number'] ?? tx['transaction_number'] ?? tx['code'] ?? tx['id']),
        esc(_txDate(tx)),
        esc(_txWarehouse(tx)),
        esc(tx['source_name'] ?? tx['source'] ?? '-'),
        esc(tx['description'] ?? tx['note'] ?? ''),
      ].join(','));
    }

    for (final tx in outgoing) {
      buffer.writeln([
        esc('Keluar'),
        esc(tx['number'] ?? tx['transaction_number'] ?? tx['code'] ?? tx['id']),
        esc(_txDate(tx)),
        esc(_txWarehouse(tx)),
        esc(tx['recipient'] ?? tx['recipient_name'] ?? '-'),
        esc(tx['description'] ?? tx['note'] ?? ''),
      ].join(','));
    }

    final fileName = 'Laporan_Logistik_${logisticMonths[_month - 1]}_$_year.csv';
    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, name: fileName, mimeType: 'text/csv')],
          subject: 'Laporan Bulanan Logistik BPBD Jember',
        ),
      );
    } catch (e) {
      if (context.mounted) {
        logisticMessage(context, 'Gagal mengekspor: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
      final now = DateTime.now();
      final start = DateTime(_year, _month, 1);
      final end = DateTime(_year, _month + 1, 0);
      final periodEnd = (_year == now.year && _month == now.month) ? now : end;
      final startKey = logisticDateKey(start);
      final endKey = logisticDateKey(periodEnd);

      final warehouses = <String>{
        ..._incomingController.transactions.map(_txWarehouse),
        ..._outgoingController.transactions.map(_txWarehouse),
      }.where((w) => w.isNotEmpty).toList()
        ..sort();

      bool inPeriodAndWarehouse(Map<String, dynamic> tx) {
        final d = _txDate(tx);
        final matchDate = d.compareTo(startKey) >= 0 && d.compareTo(endKey) <= 0;
        final matchWh = _warehouse == 'all' || _txWarehouse(tx) == _warehouse;
        return matchDate && matchWh;
      }

      final incoming = _incomingController.transactions
          .where(inPeriodAndWarehouse)
          .toList()
        ..sort((a, b) => _txDate(b).compareTo(_txDate(a)));
      final outgoing = _outgoingController.transactions
          .where(inPeriodAndWarehouse)
          .toList()
        ..sort((a, b) => _txDate(b).compareTo(_txDate(a)));

      final Map<String, ({String unit, int incoming, int outgoing})> itemSummary = {};
      void collectLines(List<Map<String, dynamic>> txs, bool isIn) {
        for (final tx in txs) {
          final lines = tx['lines'] ?? tx['details'] ?? tx['items'];
          if (lines is List) {
            for (final line in lines) {
              if (line is Map) {
                final itemMap = line['item'];
                final name = (line['item_name'] ??
                        line['name'] ??
                        (itemMap is Map ? itemMap['name'] : null) ??
                        'Barang')
                    .toString();
                final unit = (line['unit_name'] ??
                        line['unit'] ??
                        (itemMap is Map ? itemMap['unit_name'] : null) ??
                        'Unit')
                    .toString();
                final qty = (double.tryParse('${line['qty'] ?? line['quantity'] ?? 0}') ?? 0).round();
                final prev = itemSummary[name] ?? (unit: unit, incoming: 0, outgoing: 0);
                itemSummary[name] = (
                  unit: prev.unit,
                  incoming: prev.incoming + (isIn ? qty : 0),
                  outgoing: prev.outgoing + (isIn ? 0 : qty),
                );
              }
            }
          }
        }
      }

      collectLines(incoming, true);
      collectLines(outgoing, false);

      final rows = itemSummary.entries
          .map(
            (e) => _ReportItemRow(
              item: LogisticItem(
                id: e.key,
                code: '',
                name: e.key,
                category: '',
                description: '',
                unit: e.value.unit,
                minimum: 0,
                hasExpiry: false,
              ),
              incoming: e.value.incoming,
              outgoing: e.value.outgoing,
            ),
          )
          .toList();

      final bySource = <String, int>{};
      final byRecipient = <String, int>{};
      final byOfficer = <String, int>{};
      for (final tx in incoming) {
        final src = (tx['source_name'] ?? tx['source'] ?? 'Sumber lain').toString();
        bySource[src] = (bySource[src] ?? 0) + 1;
      }
      for (final tx in outgoing) {
        final rec = (tx['recipient'] ?? tx['recipient_name'] ?? 'Penerima').toString();
        byRecipient[rec] = (byRecipient[rec] ?? 0) + 1;
      }
      for (final tx in [...incoming, ...outgoing]) {
        final off = (tx['officer_name'] ?? tx['user_name'] ?? tx['created_by'] ?? 'Petugas').toString();
        byOfficer[off] = (byOfficer[off] ?? 0) + 1;
      }

      int totalLines(List<Map<String, dynamic>> txs) => txs.fold<int>(0, (sum, tx) {
        final lines = tx['lines'] ?? tx['details'] ?? tx['items'];
        return sum + (lines is List ? lines.length : 1);
      });
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: const LogisticAppBar(
          title: 'Laporan Bulanan',
          subtitle: 'Rekap penerimaan, pengeluaran, dan saldo kegiatan',
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: <Widget>[
            LogisticCard(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Periode laporan',
                    style: TextStyle(
                      color: logisticNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: LogisticDropdown<int>(
                          label: 'Bulan',
                          value: _month,
                          items: List<DropdownMenuItem<int>>.generate(
                            12,
                            (i) => DropdownMenuItem<int>(
                              value: i + 1,
                              child: Text(logisticMonths[i]),
                            ),
                          ),
                          onChanged: (v) => setState(() {
                            _month = v ?? now.month;
                            if (_year == now.year && _month > now.month)
                              _month = now.month;
                          }),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: LogisticDropdown<int>(
                          label: 'Tahun',
                          value: _year,
                          items: <int>[now.year - 1, now.year]
                              .map(
                                (y) => DropdownMenuItem<int>(
                                  value: y,
                                  child: Text('$y'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() {
                            _year = v ?? now.year;
                            if (_year == now.year && _month > now.month)
                              _month = now.month;
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LogisticDropdown<String>(
                    label: 'Gudang',
                    value: _warehouse == 'all' || warehouses.contains(_warehouse) ? _warehouse : 'all',
                    items: <DropdownMenuItem<String>>[
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('Semua gudang'),
                      ),
                      ...warehouses.map(
                        (w) => DropdownMenuItem(
                          value: w,
                          child: Text(w),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _warehouse = v ?? 'all'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Periode: 1–${periodEnd.day} ${logisticMonths[_month - 1]} $_year · ${_stockController.stocks.length} jenis barang aktif',
                    style: const TextStyle(
                      color: logisticMute,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Ringkasan transaksi'),
            Row(
              children: <Widget>[
                Expanded(
                  child: _ReportCountCard(
                    title: 'Transaksi masuk',
                    count: incoming.length,
                    amount: totalLines(incoming),
                    color: logisticNavy,
                    icon: Icons.south_west_rounded,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _ReportCountCard(
                    title: 'Transaksi keluar',
                    count: outgoing.length,
                    amount: totalLines(outgoing),
                    color: logisticOrange,
                    icon: Icons.north_east_rounded,
                    onTap: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            const LogisticSectionTitle('Rekap per jenis barang'),
            if (rows.isEmpty)
              const LogisticCard(
                child: Text(
                  'Belum ada transaksi pada periode ini.',
                  style: TextStyle(color: logisticMute, fontSize: 11),
                ),
              ),
            if (rows.isNotEmpty)
              LogisticCard(
                padding: const EdgeInsets.all(0),
                child: Column(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: logisticNavy50,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: const Row(
                        children: <Widget>[
                          Expanded(
                            flex: 4,
                            child: Text(
                              'Barang',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: logisticNavy,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Masuk',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 9,
                                color: logisticNavy,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Keluar',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 9,
                                color: logisticNavy,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (int i = 0; i < rows.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          border: i == rows.length - 1
                              ? null
                              : const Border(
                                  bottom: BorderSide(color: logisticLine),
                                ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    rows[i].item.name,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: logisticInk,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    rows[i].item.unit,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: logisticMute,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Text(
                                logisticNumber(rows[i].incoming),
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: logisticOk,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                logisticNumber(rows[i].outgoing),
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: logisticNavy,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            const LogisticSectionTitle('Sumber bantuan'),
            _RankingCard(values: bySource),
            const LogisticSectionTitle('Penerima penyaluran'),
            _RankingCard(values: byRecipient),
            const LogisticSectionTitle('Aktivitas petugas'),
            _RankingCard(values: byOfficer),
            const SizedBox(height: 16),
            LogisticCard(
              color: logisticWarn50,
              borderColor: logisticWarn50,
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    color: logisticWarn,
                    size: 18,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Laporan bulanan logistik tersinkronisasi dengan data penerimaan dan penyaluran barang BPBD Kabupaten Jember.',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: logisticWarn,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: LogisticPrimaryButton(
                    label: 'Ekspor CSV / Excel',
                    icon: Icons.table_chart_outlined,
                    onPressed: () => _exportCsv(context, incoming, outgoing),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
}

class _ReportItemRow {
  final LogisticItem item;
  final int incoming;
  final int outgoing;
  const _ReportItemRow({
    required this.item,
    required this.incoming,
    required this.outgoing,
  });
}

class _ReportCountCard extends StatelessWidget {
  final String title;
  final int count;
  final int amount;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  const _ReportCountCard({
    required this.title,
    required this.count,
    required this.amount,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => LogisticCard(
    color: color,
    borderColor: color,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          icon,
          size: 17,
          color: color == logisticOrange ? logisticNavy : Colors.white70,
        ),
        const SizedBox(height: 8),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 27,
            color: color == logisticOrange ? logisticNavy : Colors.white,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: color == logisticOrange ? logisticNavy : Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$amount baris item',
          style: TextStyle(
            color: color == logisticOrange ? logisticNavy : Colors.white60,
            fontSize: 9.5,
          ),
        ),
      ],
    ),
  );
}

class _RankingCard extends StatelessWidget {
  final Map<String, int> values;
  const _RankingCard({required this.values});
  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty)
      return const LogisticCard(
        child: Text(
          'Belum ada data pada periode ini.',
          style: TextStyle(color: logisticMute, fontSize: 10.5),
        ),
      );
    return LogisticCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < entries.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == entries.length - 1 ? 0 : 10,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      entries[i].key,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: logisticInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: logisticNavy50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entries[i].value} transaksi',
                      style: const TextStyle(
                        fontSize: 9,
                        color: logisticNavy,
                        fontWeight: FontWeight.w900,
                      ),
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

class _ReportWeeklyChart extends StatelessWidget {
  final List<LogisticTransaction> transactions;
  final int endDay;
  const _ReportWeeklyChart({required this.transactions, required this.endDay});
  @override
  Widget build(BuildContext context) {
    final groups = <Map<String, int>>[];
    for (int from = 1; from <= endDay; from += 7) {
      final to = from + 6 < endDay ? from + 6 : endDay;
      final ins = transactions
          .where(
            (tx) =>
                tx.isIncoming &&
                int.parse(tx.date.substring(8, 10)) >= from &&
                int.parse(tx.date.substring(8, 10)) <= to,
          )
          .length;
      final outs = transactions
          .where(
            (tx) =>
                !tx.isIncoming &&
                int.parse(tx.date.substring(8, 10)) >= from &&
                int.parse(tx.date.substring(8, 10)) <= to,
          )
          .length;
      groups.add(<String, int>{'from': from, 'to': to, 'in': ins, 'out': outs});
    }
    final maxValue = groups.fold<int>(
      1,
      (max, group) =>
          [max, group['in']!, group['out']!].reduce((a, b) => a > b ? a : b),
    );
    return SizedBox(
      height: 125,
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
                        _Bar(
                          value: group['in']!,
                          maxValue: maxValue,
                          color: logisticNavy,
                        ),
                        const SizedBox(width: 3),
                        _Bar(
                          value: group['out']!,
                          maxValue: maxValue,
                          color: logisticOrange,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${group['from']}–${group['to']}',
                    style: const TextStyle(
                      fontSize: 8,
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

class _Bar extends StatelessWidget {
  final int value;
  final int maxValue;
  final Color color;
  const _Bar({
    required this.value,
    required this.maxValue,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: value == 0 ? 4.0 : (value / maxValue * 76).clamp(4, 76).toDouble(),
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    ),
  );
}
