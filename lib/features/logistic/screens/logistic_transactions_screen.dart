import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_transaction_form_screen.dart';

class LogisticTransactionsScreen extends StatefulWidget {
  final bool rootTab;
  final String? type;
  const LogisticTransactionsScreen({
    super.key,
    this.rootTab = false,
    this.type,
  });

  @override
  State<LogisticTransactionsScreen> createState() =>
      _LogisticTransactionsScreenState();
}

class _LogisticTransactionsScreenState
    extends State<LogisticTransactionsScreen> {
  final TextEditingController _search = TextEditingController();
  String _period = 'all';
  String _warehouse = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      final now = DateTime.now();
      final query = _search.text.toLowerCase().trim();
      final data = store.recentTransactions.where((tx) {
        if (widget.type != null && tx.type != widget.type) return false;
        if (_warehouse != 'all' && tx.warehouseId != _warehouse) return false;
        if (_period == 'month' &&
            !tx.date.startsWith(
              '${now.year}-${now.month.toString().padLeft(2, '0')}',
            ))
          return false;
        if (query.isEmpty) return true;
        final itemNames = tx.lines
            .map((line) => store.itemById(line.itemId)?.name ?? '')
            .join(' ');
        return tx.number.toLowerCase().contains(query) ||
            itemNames.toLowerCase().contains(query) ||
            tx.officer.toLowerCase().contains(query) ||
            (tx.recipient ?? '').toLowerCase().contains(query) ||
            tx.sourceLabel.toLowerCase().contains(query) ||
            (tx.documentNumber ?? '').toLowerCase().contains(query);
      }).toList();
      final title = widget.type == 'in'
          ? 'Barang Masuk'
          : (widget.type == 'out' ? 'Barang Keluar' : 'Riwayat Transaksi');
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: title,
          subtitle: '${data.length} transaksi tercatat',
          showBack: !widget.rootTab,
          actions: <Widget>[
            if (widget.type != null)
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: logisticNavy,
                ),
                onSelected: (value) =>
                    _open(LogisticTransactionFormScreen(type: value)),
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'in',
                    child: Text('Catat barang masuk'),
                  ),
                  PopupMenuItem<String>(
                    value: 'out',
                    child: Text('Catat barang keluar'),
                  ),
                ],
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
                  hintText: 'Cari nomor, barang, petugas, penerima…',
                  hintStyle: const TextStyle(fontSize: 11, color: logisticMute),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: logisticMute,
                    size: 19,
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 17),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: logisticLine),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: logisticLine),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(15, 9, 15, 0),
                children: <Widget>[
                  if (widget.type == null) ...<Widget>[
                    _Pill(
                      label: 'Semua',
                      selected: _period == 'all',
                      onTap: () => setState(() => _period = 'all'),
                    ),
                    const SizedBox(width: 7),
                    _Pill(
                      label: 'Bulan ini',
                      selected: _period == 'month',
                      onTap: () => setState(() => _period = 'month'),
                    ),
                    const SizedBox(width: 7),
                  ],
                  _Pill(
                    label: 'Semua gudang',
                    selected: _warehouse == 'all',
                    onTap: () => setState(() => _warehouse = 'all'),
                  ),
                  const SizedBox(width: 7),
                  for (final entry in logisticWarehouses.entries) ...<Widget>[
                    _Pill(
                      label: entry.value,
                      selected: _warehouse == entry.key,
                      onTap: () => setState(() => _warehouse = entry.key),
                    ),
                    const SizedBox(width: 7),
                  ],
                ],
              ),
            ),
            Expanded(
              child: data.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 36,
                              color: logisticMute,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Belum ada transaksi',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: logisticNavy,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Transaksi akan tampil setelah penerimaan atau pengeluaran dicatat.',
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
                      padding: const EdgeInsets.fromLTRB(15, 12, 15, 18),
                      itemCount: data.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, index) => _TransactionCard(
                        tx: data[index],
                        onTap: () => _open(
                          LogisticTransactionDetailScreen(
                            number: data[index].number,
                          ),
                        ),
                      ),
                    ),
            ),
            if (widget.type == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: LogisticPrimaryButton(
                        label: 'Barang Masuk',
                        icon: Icons.south_west_rounded,
                        outline: true,
                        onPressed: () => _open(
                          const LogisticTransactionFormScreen(type: 'in'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LogisticPrimaryButton(
                        label: 'Barang Keluar',
                        icon: Icons.north_east_rounded,
                        onPressed: () => _open(
                          const LogisticTransactionFormScreen(type: 'out'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? logisticNavy : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? logisticNavy : logisticLine),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: selected ? Colors.white : logisticMute,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _TransactionCard extends StatelessWidget {
  final LogisticTransaction tx;
  final VoidCallback onTap;
  const _TransactionCard({required this.tx, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final store = LogisticStore.instance;
    final names = tx.lines
        .map((line) => store.itemById(line.itemId)?.name ?? 'Barang')
        .toList();
    final summary = names.length <= 2
        ? names.join(', ')
        : '${names.take(2).join(', ')} +${names.length - 2} lainnya';
    return LogisticCard(
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: tx.isIncoming ? logisticOk50 : logisticNavy100,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              tx.isIncoming
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded,
              color: tx.isIncoming ? logisticOk : logisticNavy,
              size: 19,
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
                      background: tx.isIncoming
                          ? logisticOk50
                          : logisticNavy100,
                      foreground: tx.isIncoming ? logisticOk : logisticNavy,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: logisticInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${logisticDate(DateTime.parse(tx.date))} · ${tx.time} · ${logisticWarehouseName(tx.warehouseId)}',
                  style: const TextStyle(fontSize: 9.5, color: logisticMute),
                ),
                const SizedBox(height: 4),
                Text(
                  tx.isIncoming
                      ? tx.sourceLabel
                      : '${tx.recipient ?? '—'} · ${tx.organization ?? '—'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9.5, color: logisticMute),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: logisticMute,
          ),
        ],
      ),
    );
  }
}

class LogisticTransactionDetailScreen extends StatelessWidget {
  final String number;
  const LogisticTransactionDetailScreen({super.key, required this.number});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: LogisticStore.instance,
    builder: (context, _) {
      final store = LogisticStore.instance;
      final tx = store.transactionByNumber(number);
      if (tx == null)
        return Scaffold(
          appBar: const LogisticAppBar(title: 'Detail Transaksi'),
          body: const Center(child: Text('Transaksi tidak ditemukan.')),
        );
      final isIn = tx.isIncoming;
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(title: 'Detail Transaksi', subtitle: tx.number),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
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
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          tx.number,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      LogisticBadge(
                        isIn ? 'Barang Masuk' : 'Barang Keluar',
                        background: isIn ? logisticOk50 : logisticOrange50,
                        foreground: isIn ? logisticOk : const Color(0xFFA84D00),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${logisticDateLong(DateTime.parse(tx.date))} · ${tx.time}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${tx.lines.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Text(
                              'jenis item',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              logisticWarehouseName(tx.warehouseId),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Text(
                              'gudang',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Informasi transaksi'),
            LogisticCard(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
              child: Column(
                children: <Widget>[
                  _DetailRow(
                    label: 'Tanggal',
                    value: logisticDateLong(DateTime.parse(tx.date)),
                  ),
                  _DetailRow(
                    label: 'Gudang ${isIn ? 'tujuan' : 'asal'}',
                    value: logisticWarehouseName(tx.warehouseId),
                  ),
                  _DetailRow(label: 'Petugas pencatat', value: tx.officer),
                  if (isIn)
                    _DetailRow(label: 'Sumber bantuan', value: tx.sourceLabel),
                  if (isIn && tx.physicalReceiver != null)
                    _DetailRow(
                      label: 'Petugas penerima fisik',
                      value: tx.physicalReceiver!,
                    ),
                  if (!isIn)
                    _DetailRow(
                      label: 'Tujuan kegiatan',
                      value: tx.purpose ?? '—',
                    ),
                  if (!isIn && tx.location != null)
                    _DetailRow(label: 'Lokasi', value: tx.location!),
                  if (!isIn)
                    _DetailRow(
                      label: 'Nama penerima',
                      value: tx.recipient ?? '—',
                    ),
                  if (!isIn)
                    _DetailRow(
                      label: 'Instansi / posko',
                      value: tx.organization ?? '—',
                    ),
                  if (!isIn && tx.handedOverBy != null)
                    _DetailRow(
                      label: 'Petugas penyerah',
                      value: tx.handedOverBy!,
                    ),
                  if (tx.documentNumber != null)
                    _DetailRow(label: 'No. dokumen', value: tx.documentNumber!),
                  if (tx.note != null)
                    _DetailRow(
                      label: 'Keterangan',
                      value: tx.note!,
                      last: true,
                    ),
                ],
              ),
            ),
            const LogisticSectionTitle('Daftar barang'),
            for (int i = 0; i < tx.lines.length; i++) ...<Widget>[
              LogisticCard(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            store.itemById(tx.lines[i].itemId)?.name ??
                                'Barang tidak ditemukan',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              color: logisticNavy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${isIn ? '+' : '−'}${logisticNumber(tx.lines[i].inputQuantity)} ${tx.lines[i].inputUnit}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: isIn ? logisticOk : logisticNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    if (store.itemById(tx.lines[i].itemId) != null &&
                        tx.lines[i].inputUnit !=
                            store.itemById(tx.lines[i].itemId)!.unit)
                      Text(
                        'Setara ${logisticNumber(tx.lines[i].quantity)} ${store.itemById(tx.lines[i].itemId)!.unit}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: logisticMute,
                        ),
                      ),
                    if (tx.lines[i].batchCode != null ||
                        tx.lines[i].expiry != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'Batch ${tx.lines[i].batchCode ?? '—'}${tx.lines[i].expiry == null ? '' : ' · exp. ${logisticDate(DateTime.parse(tx.lines[i].expiry!))}'}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: logisticMute,
                          ),
                        ),
                      ),
                    if (tx.lines[i].note != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          tx.lines[i].note!,
                          style: const TextStyle(
                            fontSize: 10,
                            color: logisticMute,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (i < tx.lines.length - 1) const SizedBox(height: 8),
            ],
            const SizedBox(height: 12),
            LogisticPrimaryButton(
              label: 'Kembali ke riwayat',
              outline: true,
              icon: Icons.arrow_back_rounded,
              onPressed: () => Navigator.maybePop(context),
            ),
          ],
        ),
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;
  const _DetailRow({
    required this.label,
    required this.value,
    this.last = false,
  });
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
          width: 125,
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

class LogisticSuccessScreen extends StatelessWidget {
  final String number;
  const LogisticSuccessScreen({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    final tx = LogisticStore.instance.transactionByNumber(number);
    return Scaffold(
      backgroundColor: logisticBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  color: logisticOk50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: logisticOk,
                  size: 56,
                ),
              ),
              const SizedBox(height: 21),
              Text(
                tx?.isIncoming == true
                    ? 'Barang masuk berhasil disimpan'
                    : 'Barang keluar berhasil disimpan',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  color: logisticNavy,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Nomor transaksi sudah tercatat pada prototipe ini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: logisticMute,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: logisticLine),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: <Widget>[
                    const Text(
                      'NOMOR TRANSAKSI',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: .9,
                        color: logisticMute,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: logisticNavy,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              LogisticPrimaryButton(
                label: 'Lihat Detail Transaksi',
                icon: Icons.receipt_long_outlined,
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        LogisticTransactionDetailScreen(number: number),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              LogisticPrimaryButton(
                label: 'Kembali ke Dashboard',
                outline: true,
                icon: Icons.space_dashboard_outlined,
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
