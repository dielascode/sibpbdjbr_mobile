import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/logistic_incoming_controller.dart';
import '../controllers/logistic_outgoing_controller.dart';
import '../models/logistic_models.dart';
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
  late final LogisticIncomingController _incoming;
  late final LogisticOutgoingController _outgoing;
  String _period = 'all';

  @override
  void initState() {
    super.initState();
    _incoming = Get.isRegistered<LogisticIncomingController>()
        ? Get.find<LogisticIncomingController>()
        : Get.put(LogisticIncomingController());
    _outgoing = Get.isRegistered<LogisticOutgoingController>()
        ? Get.find<LogisticOutgoingController>()
        : Get.put(LogisticOutgoingController());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final now = DateTime.now();
      final query = _search.text.toLowerCase().trim();

      final transactions = <_ApiTransaction>[
        if (widget.type == null || widget.type == 'in')
          ..._incoming.transactions.map(
            (json) => _ApiTransaction(json: json, isIncoming: true),
          ),
        if (widget.type == null || widget.type == 'out')
          ..._outgoing.transactions.map(
            (json) => _ApiTransaction(json: json, isIncoming: false),
          ),
      ];

      transactions.sort((a, b) {
        final aDate = DateTime.tryParse(a.date) ?? DateTime(1900);
        final bDate = DateTime.tryParse(b.date) ?? DateTime(1900);
        return bDate.compareTo(aDate);
      });

      final data = transactions.where((tx) {
        if (_period == 'month' &&
            !tx.date.startsWith(
              '${now.year}-${now.month.toString().padLeft(2, '0')}',
            )) {
          return false;
        }
        if (query.isEmpty) return true;

        return tx.number.toLowerCase().contains(query) ||
            tx.itemNames.toLowerCase().contains(query) ||
            tx.date.toLowerCase().contains(query) ||
            tx.description.toLowerCase().contains(query) ||
            tx.recipient.toLowerCase().contains(query) ||
            tx.sourceName.toLowerCase().contains(query);
      }).toList();

      final isLoading =
          ((widget.type == null || widget.type == 'in') &&
              _incoming.isLoading.value) ||
          ((widget.type == null || widget.type == 'out') &&
              _outgoing.isLoading.value);

      final error = [
        if ((widget.type == null || widget.type == 'in') &&
            _incoming.errorMessage.value.isNotEmpty)
          _incoming.errorMessage.value,
        if ((widget.type == null || widget.type == 'out') &&
            _outgoing.errorMessage.value.isNotEmpty)
          _outgoing.errorMessage.value,
      ].join('\n');

      final title = widget.type == 'in'
          ? 'Barang Masuk'
          : widget.type == 'out'
          ? 'Barang Keluar'
          : 'Riwayat Transaksi';

      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: title,
          subtitle: '${data.length} transaksi ditampilkan',
          showBack: !widget.rootTab,
          actions: <Widget>[
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded, color: logisticNavy),
            ),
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
                  hintText: 'Cari nomor, barang, penerima, keterangan…',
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
            if (widget.type == null)
              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(15, 9, 15, 0),
                  children: <Widget>[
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
                  ],
                ),
              ),
            Expanded(
              child: isLoading && transactions.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: logisticNavy),
                    )
                  : error.isNotEmpty && transactions.isEmpty
                  ? _TransactionsError(message: error, onRetry: _refresh)
                  : data.isEmpty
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
                              'Transaksi dari API akan tampil di halaman ini.',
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
                  : RefreshIndicator(
                      color: logisticNavy,
                      onRefresh: _refresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(15, 12, 15, 18),
                        itemCount: data.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final tx = data[index];
                          return _TransactionCard(
                            tx: tx,
                            onTap: () => _open(
                              LogisticTransactionDetailScreen(
                                number: tx.number,
                                isIncoming: tx.isIncoming,
                              ),
                            ),
                          );
                        },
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
    });
  }

  Future<void> _refresh() async {
    if (widget.type == null || widget.type == 'in') {
      await _incoming.refreshData();
    }
    if (widget.type == null || widget.type == 'out') {
      await _outgoing.refreshData();
    }
  }
}

class _ApiTransaction {
  final Map<String, dynamic> json;
  final bool isIncoming;

  const _ApiTransaction({required this.json, required this.isIncoming});

  String get number => _firstText(
    json,
    isIncoming
        ? ['rec_number', 'receipt_number', 'number']
        : ['expen_number', 'expense_number', 'number'],
    fallback: '-',
  );

  String get date => _firstText(json, ['date', 'created_at']);

  String get description => _firstText(json, ['desc', 'description']);

  String get recipient => _firstText(json, ['recipient']);

  String get sourceName {
    final relation = json['source'];
    if (relation is Map)
      return _firstText(Map<String, dynamic>.from(relation), ['name']);
    return _firstText(json, ['source_name']);
  }

  String get itemNames {
    final details = json['details'] ?? json['items'];
    if (details is! List) return '';
    return details
        .map((detail) {
          if (detail is! Map) return '';
          final map = Map<String, dynamic>.from(detail);
          final item = map['item'];
          if (item is Map) {
            return _firstText(Map<String, dynamic>.from(item), [
              'name',
              'item_name',
            ]);
          }
          return _firstText(map, ['item_name', 'name']);
        })
        .where((name) => name.isNotEmpty)
        .join(', ');
  }

  int? get id => int.tryParse(json['id']?.toString() ?? '');
}

String _firstText(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString();
    }
  }
  return fallback;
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
  final _ApiTransaction tx;
  final VoidCallback onTap;

  const _TransactionCard({required this.tx, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isIn = tx.isIncoming;
    final date = DateTime.tryParse(tx.date);
    final subtitle = [
      if (date != null) logisticDate(date),
      if (tx.sourceName.isNotEmpty) tx.sourceName,
      if (tx.recipient.isNotEmpty) tx.recipient,
    ].join(' · ');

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
              color: isIn ? logisticOk50 : logisticNavy100,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              isIn ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: isIn ? logisticOk : logisticNavy,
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
                      isIn ? 'Masuk' : 'Keluar',
                      background: isIn ? logisticOk50 : logisticNavy100,
                      foreground: isIn ? logisticOk : logisticNavy,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  tx.itemNames.isEmpty
                      ? 'Rincian barang belum tersedia'
                      : tx.itemNames,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: logisticInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: logisticMute),
                  ),
                if (tx.description.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    tx.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: logisticMute),
                  ),
                ],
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
  final bool? isIncoming;

  const LogisticTransactionDetailScreen({
    super.key,
    required this.number,
    this.isIncoming,
  });

  @override
  Widget build(BuildContext context) {
    final incoming = Get.isRegistered<LogisticIncomingController>()
        ? Get.find<LogisticIncomingController>()
        : Get.put(LogisticIncomingController());
    final outgoing = Get.isRegistered<LogisticOutgoingController>()
        ? Get.find<LogisticOutgoingController>()
        : Get.put(LogisticOutgoingController());

    return Obx(() {
      final incomingJson = incoming.transactions.firstWhereOrNull(
        (json) =>
            _firstText(json, ['rec_number', 'receipt_number', 'number']) ==
            number,
      );
      final outgoingJson = outgoing.transactions.firstWhereOrNull(
        (json) =>
            _firstText(json, ['expen_number', 'expense_number', 'number']) ==
            number,
      );

      final useIncoming = isIncoming ?? (incomingJson != null);
      final json = useIncoming ? incomingJson : outgoingJson;

      if (json == null) {
        return Scaffold(
          backgroundColor: logisticBg,
          appBar: const LogisticAppBar(title: 'Detail Transaksi'),
          body: const Center(
            child: Text('Transaksi tidak ditemukan pada data yang dimuat.'),
          ),
        );
      }

      final tx = _ApiTransaction(json: json, isIncoming: useIncoming);
      final details = json['details'] ?? json['items'];
      final itemRows = details is List ? details : <dynamic>[];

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
                        useIncoming ? 'Barang Masuk' : 'Barang Keluar',
                        background: useIncoming
                            ? logisticOk50
                            : logisticOrange50,
                        foreground: useIncoming
                            ? logisticOk
                            : const Color(0xFFA84D00),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tx.date.isEmpty ? 'Tanggal tidak tersedia' : tx.date,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${itemRows.length} jenis item',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'rincian barang',
                    style: TextStyle(color: Colors.white70, fontSize: 9.5),
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Informasi transaksi'),
            LogisticCard(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
              child: Column(
                children: <Widget>[
                  _DetailRow(label: 'Nomor transaksi', value: tx.number),
                  _DetailRow(label: 'Tanggal', value: tx.date),
                  if (useIncoming) ...<Widget>[
                    _DetailRow(
                      label: 'Sumber bantuan',
                      value: tx.sourceName.isEmpty ? '—' : tx.sourceName,
                    ),
                    _DetailRow(
                      label: 'Gudang penyimpanan',
                      value: _relationName(json, 'storage'),
                    ),
                  ] else ...<Widget>[
                    _DetailRow(
                      label: 'Nama penerima',
                      value: tx.recipient.isEmpty ? '—' : tx.recipient,
                    ),
                    _DetailRow(
                      label: 'Laporan kejadian',
                      value: json['incident_reports_id']?.toString() ?? '—',
                    ),
                  ],
                  _DetailRow(
                    label: 'Petugas pencatat',
                    value: _relationName(json, 'user'),
                  ),
                  _DetailRow(
                    label: 'Keterangan',
                    value: tx.description.isEmpty ? '—' : tx.description,
                    last: true,
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Daftar barang'),
            if (itemRows.isEmpty)
              const LogisticCard(
                child: Text(
                  'Detail barang tidak disertakan dalam respons daftar transaksi.',
                  style: TextStyle(fontSize: 11, color: logisticMute),
                ),
              ),
            for (final raw in itemRows)
              if (raw is Map)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TransactionItemDetail(
                    json: Map<String, dynamic>.from(raw),
                  ),
                ),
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
    });
  }
}

String _relationName(Map<String, dynamic> json, String relationKey) {
  final relation = json[relationKey];
  if (relation is Map) {
    return _firstText(Map<String, dynamic>.from(relation), [
      'name',
    ], fallback: '—');
  }
  return '—';
}

class _TransactionItemDetail extends StatelessWidget {
  final Map<String, dynamic> json;

  const _TransactionItemDetail({required this.json});

  @override
  Widget build(BuildContext context) {
    final item = json['item'];
    final itemMap = item is Map
        ? Map<String, dynamic>.from(item)
        : <String, dynamic>{};
    final name = _firstText(itemMap, [
      'name',
    ], fallback: _firstText(json, ['item_name'], fallback: 'Barang'));
    final qty = json['qty'] ?? json['quantity'] ?? '—';
    final unit = json['unit'];
    final unitMap = unit is Map
        ? Map<String, dynamic>.from(unit)
        : <String, dynamic>{};
    final unitName = _firstText(unitMap, ['name'], fallback: '');

    return LogisticCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: logisticNavy,
                  ),
                ),
                if (json['batch_number'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Batch ${json['batch_number']}',
                      style: const TextStyle(fontSize: 10, color: logisticMute),
                    ),
                  ),
                if (json['expired_date'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'Kedaluwarsa ${json['expired_date']}',
                      style: const TextStyle(fontSize: 10, color: logisticMute),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '$qty${unitName.isEmpty ? '' : ' $unitName'}',
            style: const TextStyle(
              fontSize: 12,
              color: logisticNavy,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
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
  final String type;

  const LogisticSuccessScreen({
    super.key,
    required this.number,
    this.type = 'in',
  });

  @override
  Widget build(BuildContext context) {
    final isIn = type == 'in';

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
                isIn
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
                'Data transaksi berhasil dikirim ke server.',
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
                label: 'Lihat Riwayat Transaksi',
                icon: Icons.receipt_long_outlined,
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => LogisticTransactionsScreen(type: type),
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

class _TransactionsError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _TransactionsError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.cloud_off_rounded, color: logisticBad, size: 35),
          const SizedBox(height: 10),
          const Text(
            'Gagal memuat transaksi',
            style: TextStyle(color: logisticNavy, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: logisticMute, fontSize: 11),
          ),
          const SizedBox(height: 12),
          LogisticPrimaryButton(
            label: 'Coba lagi',
            icon: Icons.refresh_rounded,
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}
