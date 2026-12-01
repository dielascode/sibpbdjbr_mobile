import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allRows = _controller.stocks.toList();
      final query = _search.text.toLowerCase().trim();

      final categories = allRows
          .map((item) => item.categoryName.trim())
          .where((category) => category.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

      final rows = allRows.where((item) {
        final matchStatus = _status == 'all' ||
            (_status == 'empty' && item.totalQtyAvailable <= 0) ||
            (_status == 'low' &&
                item.totalQtyAvailable > 0 &&
                item.totalQtyAvailable <= 10);

        final matchCategory =
            _category == 'all' || item.categoryName == _category;

        final matchSearch = query.isEmpty ||
            item.name.toLowerCase().contains(query) ||
            item.itemCode.toLowerCase().contains(query);

        return matchStatus && matchCategory && matchSearch;
      }).toList();

      final emptyCount =
          allRows.where((item) => item.totalQtyAvailable <= 0).length;
      final activeCount = allRows.where((item) => item.isActive).length;

      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Daftar Stok',
          subtitle: '${rows.length} dari ${allRows.length} barang · seluruh lokasi',
          showBack: !widget.rootTab,
          actions: <Widget>[
            IconButton(
              onPressed: () =>
                  _open(context, const LogisticItemFormScreen()),
              tooltip: 'Tambah barang',
              icon: const Icon(Icons.add_box_outlined, color: logisticNavy),
            ),
            IconButton(
              onPressed: _controller.refreshData,
              tooltip: 'Muat ulang',
              icon: const Icon(Icons.refresh_rounded, color: logisticNavy),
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
                  hintStyle:
                      const TextStyle(fontSize: 12, color: logisticMute),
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
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12),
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

            // Endpoint stok saat ini memberikan agregat total, bukan stok per gudang.
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(15, 9, 15, 3),
                children: <Widget>[
                  _FilterChip(
                    label: 'Semua lokasi',
                    selected: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(15, 4, 15, 0),
              child: Row(
                children: <Widget>[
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
                    label: '$activeCount aktif',
                    selected: false,
                    color: logisticOk50,
                    onTap: () {},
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
                            borderSide:
                                const BorderSide(color: logisticLine),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide:
                                const BorderSide(color: logisticLine),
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
                        onChanged: (value) => setState(
                          () => _category = value ?? 'all',
                        ),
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
                  : _controller.errorMessage.value.isNotEmpty &&
                          allRows.isEmpty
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
                                padding:
                                    const EdgeInsets.fromLTRB(15, 4, 15, 20),
                                itemCount: rows.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 9),
                                itemBuilder: (context, index) {
                                  final item = rows[index];
                                  final isEmpty =
                                      item.totalQtyAvailable <= 0;

                                  return LogisticCard(
                                    padding: const EdgeInsets.all(13),
                                    onTap: () => _open(
                                      context,
                                      LogisticStockDetailScreen(
                                        itemId: item.id.toString(),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(
                                                    item.name,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: logisticNavy,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${item.itemCode} · ${item.categoryName}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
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
                                                    item.totalQtyAvailable
                                                        .round(),
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 21,
                                                    height: 1,
                                                    fontWeight:
                                                        FontWeight.w900,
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
                                                    fontWeight:
                                                        FontWeight.w800,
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
                                              item.isActive
                                                  ? 'Aktif'
                                                  : 'Nonaktif',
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

class LogisticStockDetailScreen extends StatelessWidget {
  final String itemId;

  const LogisticStockDetailScreen({
    super.key,
    required this.itemId,
    String? initialWarehouse,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LogisticStockController>()
        ? Get.find<LogisticStockController>()
        : Get.put(LogisticStockController());

    return Obx(() {
      final parsedId = int.tryParse(itemId);
      final item = parsedId == null
          ? null
          : controller.stocks.firstWhereOrNull(
              (stock) => stock.id == parsedId,
            );

      if (item == null) {
        return Scaffold(
          backgroundColor: logisticBg,
          appBar: const LogisticAppBar(title: 'Detail Stok'),
          body: Center(
            child: controller.isLoading.value
                ? const CircularProgressIndicator(color: logisticNavy)
                : const Text('Barang tidak ditemukan pada data stok.'),
          ),
        );
      }

      final isEmpty = item.totalQtyAvailable <= 0;

      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: 'Detail Stok',
          subtitle: item.itemCode,
          actions: <Widget>[
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LogisticItemFormScreen(
                      itemId: item.id.toString(),
                    ),
                  ),
                );
              },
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
                      if (!item.isActive)
                        const LogisticBadge(
                          'Nonaktif',
                          background: Colors.white24,
                          foreground: Colors.white,
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.categoryName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Row(
                    children: <Widget>[
                      _HeroNumber(
                        value: logisticNumber(
                          item.totalQtyAvailable.round(),
                        ),
                        label: 'Stok tersedia (${item.unitName})',
                      ),
                      const SizedBox(width: 7),
                      _HeroNumber(
                        value: logisticNumber(item.totalQtyIn.round()),
                        label: 'Total barang masuk',
                      ),
                      const SizedBox(width: 7),
                      _HeroNumber(
                        value: logisticNumber(item.totalBatches),
                        label: 'Jumlah batch',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Informasi barang'),
            LogisticCard(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 2,
              ),
              child: Column(
                children: <Widget>[
                  _InfoRow(label: 'Kode barang', value: item.itemCode),
                  _InfoRow(label: 'Nama barang', value: item.name),
                  _InfoRow(
                    label: 'Kategori',
                    value: item.categoryName.isEmpty
                        ? '—'
                        : item.categoryName,
                  ),
                  _InfoRow(
                    label: 'Satuan utama',
                    value: item.unitName.isEmpty ? '—' : item.unitName,
                  ),
                  _InfoRow(
                    label: 'Status barang',
                    value: item.isActive ? 'Aktif' : 'Nonaktif',
                    last: true,
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Ringkasan stok'),
            LogisticCard(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Total stok tersedia',
                          style: TextStyle(
                            color: logisticMute,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${logisticNumber(item.totalQtyAvailable.round())} ${item.unitName}',
                        style: TextStyle(
                          color: isEmpty ? logisticBad : logisticNavy,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: logisticLine, height: 18),
                  _InfoRow(
                    label: 'Total barang masuk',
                    value:
                        '${logisticNumber(item.totalQtyIn.round())} ${item.unitName}',
                  ),
                  _InfoRow(
                    label: 'Jumlah batch',
                    value: logisticNumber(item.totalBatches),
                    last: true,
                  ),
                ],
              ),
            ),
            const LogisticSectionTitle('Informasi per gudang & batch'),
            const LogisticCard(
              padding: EdgeInsets.all(13),
              child: Text(
                'API stok saat ini hanya menyediakan jumlah stok keseluruhan dan jumlah batch. Rincian stok per gudang, sisa setiap batch, serta tanggal kedaluwarsa belum tersedia pada respons API ini.',
                style: TextStyle(
                  fontSize: 11,
                  color: logisticMute,
                  height: 1.5,
                ),
              ),
            ),
            const LogisticSectionTitle('Riwayat masuk & keluar'),
            const LogisticCard(
              padding: EdgeInsets.all(13),
              child: Text(
                'Riwayat transaksi per barang belum ditampilkan di halaman ini karena data stok tidak menyertakan rincian transaksi. Data riwayat dapat dihubungkan setelah struktur detail transaksi masuk dan keluar digunakan.',
                style: TextStyle(
                  fontSize: 11,
                  color: logisticMute,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    });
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
            border: Border.all(
              color: selected ? logisticNavy : logisticLine,
            ),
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
              color: selected
                  ? logisticNavy.withOpacity(.3)
                  : logisticLine,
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

  const _HeroNumber({
    required this.value,
    required this.label,
  });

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

  const _InfoRow({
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
              : const Border(
                  bottom: BorderSide(color: logisticLine),
                ),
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

class _StockErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _StockErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.cloud_off_rounded,
                color: logisticBad,
                size: 35,
              ),
              const SizedBox(height: 10),
              const Text(
                'Gagal memuat data stok',
                style: TextStyle(
                  color: logisticNavy,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: logisticMute,
                  fontSize: 11,
                ),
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
