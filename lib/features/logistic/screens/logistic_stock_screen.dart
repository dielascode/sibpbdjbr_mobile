import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_item_form_screen.dart';
import 'logistic_transaction_form_screen.dart';
import 'logistic_transactions_screen.dart';

class LogisticStockScreen extends StatefulWidget {
  final bool rootTab;
  final String? initialStatus;
  const LogisticStockScreen({
    super.key,
    this.rootTab = false,
    this.initialStatus,
  });

  @override
  State<LogisticStockScreen> createState() => _LogisticStockScreenState();
}

class _LogisticStockScreenState extends State<LogisticStockScreen> {
  final TextEditingController _search = TextEditingController();
  String _warehouse = 'all';
  String _status;
  String _category = 'all';

  _LogisticStockScreenState() : _status = 'all';

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus ?? 'all';
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      final allRows = store.stockSummaries;
      final query = _search.text.toLowerCase().trim();
      final rows = allRows.where((r) {
        final matchWarehouse =
            _warehouse == 'all' || r.warehouseId == _warehouse;
        final matchStatus =
            _status == 'all' ||
            r.status == _status ||
            (_status == 'expired' && r.expired > 0);
        final matchCategory =
            _category == 'all' || r.item.category == _category;
        final matchSearch =
            query.isEmpty ||
            r.item.name.toLowerCase().contains(query) ||
            r.item.code.toLowerCase().contains(query);
        return matchWarehouse && matchStatus && matchCategory && matchSearch;
      }).toList();
      final lowCount = allRows.where((r) => r.status == 'low').length;
      final emptyCount = allRows.where((r) => r.status == 'empty').length;
      final expRows = allRows.where((r) => r.expired > 0).length;
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Daftar Stok',
          subtitle:
              '${rows.length} dari ${allRows.length} baris stok · per gudang',
          showBack: !widget.rootTab,
          actions: <Widget>[
            IconButton(
              onPressed: () => _open(context, const LogisticItemFormScreen()),
              tooltip: 'Tambah barang',
              icon: const Icon(Icons.add_box_outlined, color: logisticNavy),
            ),
          ],
        ),
        body: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 13, 15, 0),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau kode barang',
                  hintStyle: const TextStyle(fontSize: 12, color: logisticMute),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: logisticMute,
                    size: 20,
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: logisticLine),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: logisticLine),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: logisticNavy),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(15, 9, 15, 3),
                children: <Widget>[
                  _FilterChip(
                    label: 'Semua gudang',
                    selected: _warehouse == 'all',
                    onTap: () => setState(() => _warehouse = 'all'),
                  ),
                  const SizedBox(width: 7),
                  for (final entry in logisticWarehouses.entries) ...<Widget>[
                    _FilterChip(
                      label: entry.value,
                      selected: _warehouse == entry.key,
                      onTap: () => setState(() => _warehouse = entry.key),
                    ),
                    const SizedBox(width: 7),
                  ],
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(15, 4, 15, 0),
              child: Row(
                children: <Widget>[
                  _QuickFilter(
                    label: '$lowCount menipis',
                    selected: _status == 'low',
                    color: logisticOrange50,
                    onTap: () => setState(
                      () => _status = _status == 'low' ? 'all' : 'low',
                    ),
                  ),
                  const SizedBox(width: 7),
                  _QuickFilter(
                    label: '$emptyCount kosong',
                    selected: _status == 'empty',
                    color: logisticBad50,
                    onTap: () => setState(
                      () => _status = _status == 'empty' ? 'all' : 'empty',
                    ),
                  ),
                  const SizedBox(width: 7),
                  _QuickFilter(
                    label: '$expRows berisi batch kedaluwarsa',
                    selected: _status == 'expired',
                    color: logisticBad50,
                    onTap: () => setState(
                      () => _status = _status == 'expired' ? 'all' : 'expired',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 0),
              child: Row(
                children: <Widget>[
                  const Text(
                    'Kategori',
                    style: TextStyle(
                      color: logisticMute,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: DropdownButtonFormField<String>(
                        value: _category,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 0,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(color: logisticLine),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(color: logisticLine),
                          ),
                        ),
                        style: const TextStyle(
                          color: logisticNavy,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                        items: <DropdownMenuItem<String>>[
                          const DropdownMenuItem(
                            value: 'all',
                            child: Text('Semua kategori'),
                          ),
                          ...logisticCategories.map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _category = v ?? 'all'),
                      ),
                    ),
                  ),
                  if (_warehouse != 'all' ||
                      _status != 'all' ||
                      _category != 'all' ||
                      _search.text.isNotEmpty)
                    IconButton(
                      onPressed: () => setState(() {
                        _warehouse = 'all';
                        _status = 'all';
                        _category = 'all';
                        _search.clear();
                      }),
                      tooltip: 'Reset filter',
                      icon: const Icon(
                        Icons.restart_alt_rounded,
                        color: logisticMute,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Expanded(
              child: rows.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.search_off_rounded,
                              color: logisticMute,
                              size: 35,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Barang tidak ditemukan',
                              style: TextStyle(
                                color: logisticNavy,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Ubah kata kunci atau atur ulang filter.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: logisticMute,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(15, 4, 15, 20),
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 9),
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        return LogisticCard(
                          padding: const EdgeInsets.all(13),
                          onTap: () => _open(
                            context,
                            LogisticStockDetailScreen(
                              itemId: row.item.id,
                              initialWarehouse: row.warehouseId,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          row.item.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: logisticNavy,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${row.item.code} · ${row.item.category}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: logisticMute,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: <Widget>[
                                      Text(
                                        logisticNumber(row.usable),
                                        style: TextStyle(
                                          fontSize: 21,
                                          height: 1,
                                          fontWeight: FontWeight.w900,
                                          color: row.status == 'empty'
                                              ? logisticBad
                                              : logisticNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        row.item.unit,
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          color: logisticMute,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 5,
                                runSpacing: 5,
                                children: <Widget>[
                                  LogisticBadge.stock(row.status),
                                  LogisticBadge(
                                    logisticWarehouseName(row.warehouseId),
                                    background: logisticNavy50,
                                    foreground: logisticNavy,
                                  ),
                                  if (row.expired > 0)
                                    const LogisticBadge(
                                      'Ada stok kedaluwarsa',
                                      background: logisticBad50,
                                      foreground: logisticBad,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 9),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      'Total termasuk kedaluwarsa: ${logisticNumber(row.total)} ${row.item.unit}',
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        color: logisticMute,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: logisticMute,
                                    size: 18,
                                  ),
                                ],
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
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? logisticNavy : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: selected ? logisticNavy : logisticLine),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : logisticMute,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _QuickFilter extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _QuickFilter({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(7),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: selected ? logisticNavy.withOpacity(.3) : logisticLine,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9.5,
          color: logisticMute,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class LogisticStockDetailScreen extends StatefulWidget {
  final String itemId;
  final String? initialWarehouse;
  const LogisticStockDetailScreen({
    super.key,
    required this.itemId,
    this.initialWarehouse,
  });
  @override
  State<LogisticStockDetailScreen> createState() =>
      _LogisticStockDetailScreenState();
}

class _LogisticStockDetailScreenState extends State<LogisticStockDetailScreen> {
  bool _showEmpty = false;
  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      final item = store.itemById(widget.itemId);
      if (item == null)
        return Scaffold(
          appBar: const LogisticAppBar(title: 'Detail Stok'),
          body: const Center(child: Text('Barang tidak ditemukan.')),
        );
      final rows = logisticWarehouses.keys
          .map(
            (warehouseId) =>
                store.stockFor(item.id, warehouseId) ??
                LogisticStockSummary(
                  item: item,
                  warehouseId: warehouseId,
                  usable: 0,
                  expired: 0,
                  total: 0,
                  batches: <LogisticBatch>[],
                  status: 'empty',
                ),
          )
          .toList();
      final usable = rows.fold<int>(0, (sum, r) => sum + r.usable);
      final expired = rows.fold<int>(0, (sum, r) => sum + r.expired);
      final allBatches = store.batchesForItem(item.id);
      final live = allBatches.where((b) => b.remainingQty > 0).toList();
      final gone = allBatches.where((b) => b.remainingQty <= 0).toList();
      final history = store.recentTransactions
          .where((t) => t.lines.any((l) => l.itemId == item.id))
          .toList();
      final batchesToShow = _showEmpty ? allBatches : live;
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Detail Stok',
          subtitle: item.code,
          actions: <Widget>[
            IconButton(
              onPressed: () =>
                  _open(context, LogisticItemFormScreen(itemId: item.id)),
              tooltip: 'Edit barang',
              icon: const Icon(Icons.edit_outlined, color: logisticNavy),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: logisticNavy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (!item.active)
                        const LogisticBadge(
                          'Nonaktif',
                          background: Colors.white24,
                          foreground: Colors.white,
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.category,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    children: <Widget>[
                      _HeroNumber(
                        value: logisticNumber(usable),
                        label: 'Layak pakai (${item.unit})',
                      ),
                      const SizedBox(width: 7),
                      _HeroNumber(
                        value: logisticNumber(item.minimum),
                        label: 'Batas minimum',
                      ),
                      const SizedBox(width: 7),
                      _HeroNumber(
                        value: logisticNumber(expired),
                        label: 'Kedaluwarsa',
                        red: expired > 0,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Informasi barang'),
            LogisticCard(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
              child: Column(
                children: <Widget>[
                  _InfoRow(
                    label: 'Deskripsi',
                    value: item.description.isEmpty ? '—' : item.description,
                  ),
                  _InfoRow(label: 'Satuan utama', value: item.unit),
                  _InfoRow(
                    label: 'Satuan kemasan',
                    value: item.altUnit == null
                        ? 'Tidak ada'
                        : '${item.altUnit}${item.conversion == null ? ' — konversi belum diketahui' : ' (1 ${item.altUnit} = ${logisticNumber(item.conversion!)} ${item.unit})'}',
                  ),
                  _InfoRow(
                    label: 'Kedaluwarsa',
                    value: item.hasExpiry
                        ? 'Dilacak per batch'
                        : 'Tidak berlaku',
                    last: true,
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Stok per gudang'),
            Row(
              children: rows
                  .map(
                    (row) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: row.warehouseId == 'G1' ? 8 : 0,
                        ),
                        child: LogisticCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                logisticWarehouseName(row.warehouseId),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: logisticMute,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                logisticNumber(row.usable),
                                style: const TextStyle(
                                  fontSize: 23,
                                  color: logisticNavy,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                item.unit,
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: logisticMute,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              LogisticBadge.stock(row.status),
                              if (row.expired > 0) ...<Widget>[
                                const SizedBox(height: 5),
                                Text(
                                  '${logisticNumber(row.expired)} kedaluwarsa',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: logisticBad,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const LogisticSectionTitle('Rincian batch'),
            if (batchesToShow.isEmpty)
              const LogisticCard(
                child: Text(
                  'Tidak ada batch bersisa. Stok barang ini habis di semua gudang.',
                  style: TextStyle(fontSize: 11, color: logisticMute),
                ),
              ),
            for (final batch in batchesToShow)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _BatchCard(item: item, batch: batch),
              ),
            if (gone.isNotEmpty)
              TextButton.icon(
                onPressed: () => setState(() => _showEmpty = !_showEmpty),
                icon: Icon(
                  _showEmpty
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 16,
                ),
                label: Text(
                  _showEmpty
                      ? 'Sembunyikan batch habis'
                      : 'Tampilkan ${gone.length} batch habis',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: TextButton.styleFrom(foregroundColor: logisticNavy),
              ),
            const LogisticSectionTitle('Riwayat masuk & keluar'),
            if (history.isEmpty)
              const LogisticCard(
                child: Text(
                  'Belum ada transaksi untuk barang ini.',
                  style: TextStyle(fontSize: 11, color: logisticMute),
                ),
              ),
            for (final tx in history)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: LogisticCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => _open(
                    context,
                    LogisticTransactionDetailScreen(number: tx.number),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              tx.number,
                              style: const TextStyle(
                                color: logisticNavy,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${logisticDate(DateTime.parse(tx.date))} · ${logisticWarehouseName(tx.warehouseId)}',
                              style: const TextStyle(
                                color: logisticMute,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${tx.isIncoming ? '+' : '−'}${logisticNumber(tx.lines.where((l) => l.itemId == item.id).fold<int>(0, (s, l) => s + l.quantity))}',
                        style: TextStyle(
                          color: tx.isIncoming ? logisticOk : logisticNavy,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        item.unit,
                        style: const TextStyle(
                          color: logisticMute,
                          fontSize: 9,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: logisticMute,
                        size: 17,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: LogisticPrimaryButton(
                    label: 'Barang Masuk',
                    icon: Icons.south_west_rounded,
                    outline: true,
                    onPressed: item.active
                        ? () => _open(
                            context,
                            LogisticTransactionFormScreen(
                              type: 'in',
                              initialItemId: item.id,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: LogisticPrimaryButton(
                    label: 'Barang Keluar',
                    icon: Icons.north_east_rounded,
                    onPressed: item.active && usable > 0
                        ? () => _open(
                            context,
                            LogisticTransactionFormScreen(
                              type: 'out',
                              initialItemId: item.id,
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _HeroNumber extends StatelessWidget {
  final String value;
  final String label;
  final bool red;
  const _HeroNumber({
    required this.value,
    required this.label,
    this.red = false,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
      decoration: BoxDecoration(
        color: red ? logisticBad.withOpacity(.8) : Colors.white.withOpacity(.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 8.5,
              height: 1.2,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;
  const _InfoRow({required this.label, required this.value, this.last = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: logisticLine)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: logisticMute,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 10.5,
              color: logisticInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _BatchCard extends StatelessWidget {
  final LogisticItem item;
  final LogisticBatch batch;
  const _BatchCard({required this.item, required this.batch});
  @override
  Widget build(BuildContext context) {
    final exp = logisticParseDate(batch.expiry);
    final days = exp == null
        ? null
        : exp
              .difference(
                DateTime(
                  DateTime.now().year,
                  DateTime.now().month,
                  DateTime.now().day,
                ),
              )
              .inDays;
    final expired = days != null && days < 0;
    final critical = days != null && days <= 7 && days >= 0;
    final soon = days != null && days <= 30 && days > 7;
    return LogisticCard(
      padding: const EdgeInsets.all(12),
      borderColor: expired ? logisticBad.withOpacity(.3) : logisticLine,
      color: expired ? logisticBad50.withOpacity(.4) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.hasExpiry
                          ? 'Batch ${batch.batchCode}'
                          : 'Lot penerimaan ${batch.transactionNo}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: logisticNavy,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${logisticWarehouseName(batch.warehouseId)} · diterima ${logisticDate(DateTime.parse(batch.receivedDate))}',
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: logisticMute,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${logisticNumber(batch.remainingQty)} / ${logisticNumber(batch.initialQty)} ${item.unit}',
                style: const TextStyle(
                  fontSize: 11,
                  color: logisticNavy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.hasExpiry
                      ? 'Exp. ${exp == null ? '—' : logisticDate(exp)}${days == null ? '' : ' · ${days < 0
                                  ? 'Lewat ${-days} hari'
                                  : days == 0
                                  ? 'Hari ini'
                                  : '$days hari lagi'}'}'
                      : 'Tanpa tanggal kedaluwarsa',
                  style: const TextStyle(fontSize: 9.5, color: logisticMute),
                ),
              ),
              if (batch.remainingQty <= 0)
                const LogisticBadge(
                  'Habis',
                  background: logisticNavy50,
                  foreground: logisticMute,
                )
              else if (expired)
                const LogisticBadge(
                  'Kedaluwarsa',
                  background: logisticBad50,
                  foreground: logisticBad,
                )
              else if (critical)
                const LogisticBadge(
                  'Kritis',
                  background: logisticBad50,
                  foreground: logisticBad,
                )
              else if (soon)
                const LogisticBadge(
                  'Segera',
                  background: logisticOrange50,
                  foreground: Color(0xFFA84D00),
                )
              else if (item.hasExpiry)
                const LogisticBadge(
                  'Aman',
                  background: logisticOk50,
                  foreground: logisticOk,
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: batch.initialQty <= 0
                  ? 0.0
                  : (batch.remainingQty / batch.initialQty)
                        .clamp(0, 1)
                        .toDouble(),
              minHeight: 5,
              backgroundColor: logisticNavy100,
              color: expired ? logisticBad : logisticNavy,
            ),
          ),
        ],
      ),
    );
  }
}
