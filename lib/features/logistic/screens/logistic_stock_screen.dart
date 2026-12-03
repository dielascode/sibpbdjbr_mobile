import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../services/logistic_stock_service.dart';
import '../controllers/logistic_stock_controller.dart';
import '../models/logistic_models.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_item_form_screen.dart';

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
  late final LogisticStockController _controller;

  String _status = 'all';
  String _category = 'all';

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus ?? 'all';

    _controller = Get.isRegistered<LogisticStockController>()
        ? Get.find<LogisticStockController>()
        : Get.put(LogisticStockController());

    // Memastikan data stok terbaru diminta saat halaman dibuka.
    _controller.refreshData();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allRows = _controller.stocks.toList();
      final query = _search.text.toLowerCase().trim();

      final categories =
          allRows
              .map((item) => item.categoryName.trim())
              .where((category) => category.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

      final rows = allRows.where((item) {
        final matchStatus =
            _status == 'all' ||
            (_status == 'empty' && item.totalQtyAvailable <= 0) ||
            (_status == 'low' &&
                item.totalQtyAvailable > 0 &&
                item.totalQtyAvailable <= 10);

        final matchCategory =
            _category == 'all' || item.categoryName == _category;

        final matchSearch =
            query.isEmpty ||
            item.name.toLowerCase().contains(query) ||
            item.itemCode.toLowerCase().contains(query);

        return matchStatus && matchCategory && matchSearch;
      }).toList();

      final emptyCount = allRows
          .where((item) => item.totalQtyAvailable <= 0)
          .length;
      final activeCount = allRows.where((item) => item.isActive).length;

      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Daftar Stok',
          subtitle:
              '${rows.length} dari ${allRows.length} barang · seluruh lokasi',
          showBack: !widget.rootTab,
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
                        value: categories.contains(_category)
                            ? _category
                            : 'all',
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
                          ...categories.map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(
                                category,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _category = value ?? 'all'),
                      ),
                    ),
                  ),
                  if (_category != 'all' ||
                      _status != 'all' ||
                      _search.text.isNotEmpty)
                    IconButton(
                      onPressed: () => setState(() {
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
              child: _controller.isLoading.value && allRows.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: logisticNavy),
                    )
                  : _controller.errorMessage.value.isNotEmpty && allRows.isEmpty
                  ? _StockErrorState(
                      message: _controller.errorMessage.value,
                      onRetry: _controller.refreshData,
                    )
                  : rows.isEmpty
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
                  : RefreshIndicator(
                      color: logisticNavy,
                      onRefresh: _controller.refreshData,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(15, 4, 15, 20),
                        itemCount: rows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 9),
                        itemBuilder: (context, index) {
                          final item = rows[index];
                          final isEmpty = item.totalQtyAvailable <= 0;

                          return LogisticCard(
                            padding: const EdgeInsets.all(13),
                            onTap: () => _open(
                              context,
                              LogisticStockDetailScreen(
                                itemId: item.id.toString(),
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
                                            item.name,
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
                                            '${item.itemCode} · ${item.categoryName}',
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: <Widget>[
                                        Text(
                                          logisticNumber(
                                            item.totalQtyAvailable.round(),
                                          ),
                                          style: TextStyle(
                                            fontSize: 21,
                                            height: 1,
                                            fontWeight: FontWeight.w900,
                                            color: isEmpty
                                                ? logisticBad
                                                : logisticNavy,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.unitName,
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
                                    LogisticBadge.stock(
                                      isEmpty ? 'empty' : 'available',
                                    ),
                                    LogisticBadge(
                                      item.isActive ? 'Aktif' : 'Nonaktif',
                                      background: item.isActive
                                          ? logisticOk50
                                          : logisticNavy50,
                                      foreground: item.isActive
                                          ? logisticOk
                                          : logisticMute,
                                    ),
                                    LogisticBadge(
                                      '${item.totalBatches} batch',
                                      background: logisticNavy50,
                                      foreground: logisticNavy,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 9),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        'Total masuk: ${logisticNumber(item.totalQtyIn.round())} ${item.unitName}',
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
            ),
          ],
        ),
      );
    });
  }
}

class LogisticStockDetailScreen extends StatefulWidget {
  final String itemId;

  const LogisticStockDetailScreen({
    super.key,
    required this.itemId,
    String? initialWarehouse,
  });

  @override
  State<LogisticStockDetailScreen> createState() =>
      _LogisticStockDetailScreenState();
}

class _LogisticStockDetailScreenState extends State<LogisticStockDetailScreen> {
  late final LogisticStockService _service;

  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _service = LogisticStockService(Get.find<ApiService>());

    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final id = int.tryParse(widget.itemId);

    if (id == null) {
      setState(() {
        _loading = false;
        _error = 'ID barang tidak valid.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.getDetail(id);

      if (!mounted) return;

      setState(() {
        _data = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> _list(String key) {
    final rawBatches = _data?['batches'];

    // Ambil data batch dari Laravel paginator.
    List<dynamic> batchSource = [];

    if (rawBatches is Map && rawBatches['data'] is List) {
      batchSource = rawBatches['data'] as List;
    } else if (rawBatches is List) {
      batchSource = rawBatches;
    }

    final item = _data?['item'] is Map
        ? Map<String, dynamic>.from(_data!['item'])
        : <String, dynamic>{};

    final unitName = item['unit']?.toString() ?? '—';

    // Normalisasi data batch.
    final batches = batchSource.whereType<Map>().map((e) {
      final batch = Map<String, dynamic>.from(e);

      final receiptDetail = batch['receipt_detail'] is Map
          ? Map<String, dynamic>.from(batch['receipt_detail'])
          : <String, dynamic>{};

      final receipt = receiptDetail['receipt'] is Map
          ? Map<String, dynamic>.from(receiptDetail['receipt'])
          : <String, dynamic>{};

      final storage = receipt['storage'] is Map
          ? Map<String, dynamic>.from(receipt['storage'])
          : <String, dynamic>{};

      return <String, dynamic>{
        ...batch,
        'qty_available': batch['qty_avb'] ?? 0,
        'unit_name': unitName,
        'storage_id': storage['id'],
        'storage_name': storage['name'] ?? 'Gudang tidak diketahui',
        'position': storage['position'] ?? 'Rak tidak diketahui',
        'date_in': batch['date_in'],
        'date_exp': batch['date_exp'],
        'transaction_number': receipt['rec_number'],
        'receipt_date': receipt['date'],
        'receipt_desc': receipt['desc'],
        'receipt_status': receipt['status'],
        'source_id': receipt['source_id'],
      };
    }).toList();

    // DATA BATCH
    if (key == 'batches') {
      return batches;
    }

    // DATA PERGUDANGAN
    if (key == 'locations') {
      final Map<String, Map<String, dynamic>> grouped = {};

      for (final batch in batches) {
        final storageId = batch['storage_id'];
        final storageName = batch['storage_name'];
        final position = batch['position'];

        final groupKey = '$storageId-$storageName-$position';

        grouped.putIfAbsent(groupKey, () {
          return {
            'storage_id': storageId,
            'storage_name': storageName,
            'position': position,
            'qty_available': 0.0,
            'unit_name': unitName,
            'total_batches': 0,
          };
        });

        grouped[groupKey]!['qty_available'] =
            (grouped[groupKey]!['qty_available'] as double) +
            _number(batch['qty_available']);

        grouped[groupKey]!['total_batches'] =
            (grouped[groupKey]!['total_batches'] as int) + 1;
      }

      return grouped.values.toList();
    }

    // RIWAYAT BARANG MASUK
    // Dibentuk dari relasi receipt yang tersedia di setiap batch.
    if (key == 'incoming_history') {
      return batches.where((batch) => batch['transaction_number'] != null).map((
        batch,
      ) {
        return {
          'transaction_number': batch['transaction_number'],
          'date': batch['receipt_date'] ?? batch['date_in'],
          'qty': batch['qty_in'] ?? 0,
          'source_name': batch['source_id'] != null
              ? 'Sumber #${batch['source_id']}'
              : '—',
          'storage_name': batch['storage_name'],
          'batch_number': batch['batch_number'],
          'desc': batch['receipt_desc'],
          'status': batch['receipt_status'],
        };
      }).toList();
    }

    // RIWAYAT BARANG KELUAR
    // Mengambil data jika API sudah menyediakan key tersebut.
    if (key == 'outgoing_history') {
      final raw = _data?[key];

      List<dynamic> source = [];

      if (raw is Map && raw['data'] is List) {
        source = raw['data'] as List;
      } else if (raw is List) {
        source = raw;
      }

      return source
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return [];
  }

  String _text(dynamic value, [String fallback = '—']) {
    if (value == null || value.toString().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _qty(dynamic value) {
    final number = _number(value);
    return number == number.roundToDouble()
        ? logisticNumber(number.toInt())
        : number.toString();
  }

  String _date(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return '—';
    }

    final parsed = DateTime.tryParse(value.toString());

    if (parsed == null) return value.toString();

    return logisticDate(parsed);
  }

  Widget _section(String title, {String? subtitle, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(top: 21, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: logisticNavy,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: logisticMute, fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return LogisticCard(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
      child: Column(children: children),
    );
  }

  Widget _infoRow(
    String label,
    dynamic value, {
    bool last = false,
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: logisticLine)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: logisticMute,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _text(value),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 10.5,
                color: color ?? logisticInk,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationCard(Map<String, dynamic> location) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: LogisticCard(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: logisticNavy50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.warehouse_outlined,
                    color: logisticNavy,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _text(location['storage_name'], 'Gudang'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: logisticNavy,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Rak: ${_text(location['position'])}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: logisticMute,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _qty(location['qty_available']),
                      style: const TextStyle(
                        fontSize: 19,
                        color: logisticNavy,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      _text(location['unit_name']),
                      style: const TextStyle(fontSize: 9, color: logisticMute),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _batchCard(Map<String, dynamic> batch) {
    final available = _number(batch['qty_available']);
    final expired =
        batch['date_exp'] != null &&
        DateTime.tryParse(batch['date_exp'].toString()) != null &&
        DateTime.parse(batch['date_exp'].toString()).isBefore(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: LogisticCard(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: logisticNavy,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _text(batch['batch_number'], 'Batch tanpa nomor'),
                    style: const TextStyle(
                      color: logisticNavy,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
                LogisticBadge(
                  expired
                      ? 'Kedaluwarsa'
                      : available <= 0
                      ? 'Habis'
                      : 'Tersedia',
                  background: expired || available <= 0
                      ? logisticBad50
                      : logisticOk50,
                  foreground: expired || available <= 0
                      ? logisticBad
                      : logisticOk,
                ),
              ],
            ),
            const Divider(color: logisticLine, height: 20),
            _infoRow('Gudang', batch['storage_name']),
            _infoRow('Posisi rak', batch['position']),
            _infoRow('Tanggal masuk', _date(batch['date_in'])),
            _infoRow('Kedaluwarsa', _date(batch['date_exp'])),
            _infoRow(
              'Jumlah awal',
              '${_qty(batch['qty_in'])} ${_text(batch['unit_name'])}',
            ),
            _infoRow(
              'Sisa stok',
              '${_qty(batch['qty_available'])} ${_text(batch['unit_name'])}',
              last: true,
              color: available <= 0 ? logisticBad : logisticOk,
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyCard(Map<String, dynamic> history, {required bool incoming}) {
    final color = incoming ? logisticOk : logisticBad;

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: LogisticCard(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: incoming ? logisticOk50 : logisticBad50,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    incoming
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: color,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _text(history['transaction_number'], 'Transaksi'),
                        style: const TextStyle(
                          color: logisticNavy,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _date(history['date']),
                        style: const TextStyle(
                          color: logisticMute,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${incoming ? '+' : '-'}${_qty(history['qty'])}',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
            const Divider(color: logisticLine, height: 20),
            _infoRow(
              incoming ? 'Sumber barang' : 'Penerima',
              incoming ? history['source_name'] : history['recipient'],
            ),
            _infoRow('Gudang', history['storage_name']),
            _infoRow('Nomor batch', history['batch_number']),
            _infoRow('Keterangan', history['desc'], last: true),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String message) {
    return LogisticCard(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, color: logisticMute, size: 30),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: logisticMute, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: const LogisticAppBar(title: 'Detail Stok'),
        body: const Center(
          child: CircularProgressIndicator(color: logisticNavy),
        ),
      );
    }

    if (_error != null || _data == null) {
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: const LogisticAppBar(title: 'Detail Stok'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 40,
                  color: logisticBad,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gagal memuat detail stok',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: logisticNavy,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _error ?? 'Data tidak ditemukan',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: logisticMute, fontSize: 11),
                ),
                const SizedBox(height: 14),
                LogisticPrimaryButton(
                  label: 'Coba lagi',
                  icon: Icons.refresh,
                  onPressed: _loadDetail,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rawItem = _data!['item'];

    final item = rawItem is Map
        ? Map<String, dynamic>.from(rawItem)
        : <String, dynamic>{};

    final locations = _list('locations');
    final batches = _list('batches');
    final incoming = _list('incoming_history');
    final outgoing = _list('outgoing_history');

    final totalAvailable = _number(_data!['total_qty_available']);

    final totalIncoming = _number(_data!['total_qty_in']);

    final totalBatches = batches.length;

    return Scaffold(
      backgroundColor: logisticBg,
      appBar: LogisticAppBar(
        title: 'Detail Stok',
        subtitle: _text(item['item_code']),
      ),
      body: RefreshIndicator(
        color: logisticNavy,
        onRefresh: _loadDetail,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(15, 14, 15, 25),
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: logisticNavy,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text(item['name']),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_text(item['item_code'])} · ${_text(item['category'])}',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _DetailNumber(
                        value: _qty(totalAvailable),
                        label: 'Stok tersedia',
                      ),
                      _DetailNumber(
                        value: _qty(totalIncoming),
                        label: 'Total masuk',
                      ),
                      _DetailNumber(
                        value: '$totalBatches',
                        label: 'Jumlah batch',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            _section('Informasi barang'),
            _infoCard([
              _infoRow('Kode barang', item['item_code']),
              _infoRow('Nama barang', item['name']),
              _infoRow('Kategori', item['category']),
              _infoRow('Satuan', item['unit']),
            ]),

            _section(
              'Informasi pergudangan',
              subtitle: '${locations.length} lokasi penyimpanan',
            ),
            if (locations.isEmpty)
              _emptyState('Belum ada data lokasi penyimpanan.')
            else
              ...locations.map(_locationCard),

            _section(
              'Informasi batch',
              subtitle: '$totalBatches batch tercatat',
            ),
            if (batches.isEmpty)
              _emptyState('Belum ada batch barang.')
            else
              ...batches.map(_batchCard),

            _section(
              'Riwayat barang masuk',
              subtitle: '${incoming.length} transaksi',
            ),
            if (incoming.isEmpty)
              _emptyState('Belum ada riwayat barang masuk.')
            else
              ...incoming.map((row) => _historyCard(row, incoming: true)),

            _section(
              'Riwayat barang keluar',
              subtitle: '${outgoing.length} transaksi',
            ),
            if (outgoing.isEmpty)
              _emptyState('Belum ada riwayat barang keluar.')
            else
              ...outgoing.map((row) => _historyCard(row, incoming: false)),
          ],
        ),
      ),
    );
  }
}

class _DetailNumber extends StatelessWidget {
  final String value;
  final String label;

  const _DetailNumber({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9, color: Colors.white70),
          ),
        ],
      ),
    );
  }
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

class _HeroNumber extends StatelessWidget {
  final String value;
  final String label;

  const _HeroNumber({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.1),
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
  final Color? valueColor;
  final double valueFontSize;

  const _InfoRow({
    required this.label,
    required this.value,
    this.last = false,
    this.valueColor,
    this.valueFontSize = 10.5,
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
            style: TextStyle(
              fontSize: valueFontSize,
              color: valueColor ?? logisticInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _StockErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _StockErrorState({required this.message, required this.onRetry});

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
            'Gagal memuat data stok',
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
