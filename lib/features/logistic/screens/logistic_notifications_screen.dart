import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/logistic_stock_controller.dart';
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
  late final LogisticStockController _stockController;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _stockController = Get.isRegistered<LogisticStockController>()
        ? Get.find<LogisticStockController>()
        : Get.put(LogisticStockController());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LogisticStore.instance,
      builder: (context, _) {
        final store = LogisticStore.instance;

        return Obx(() {
          // Gabungkan notifikasi dari stok riil API
          final apiNotices = <LogisticNotice>[];
          for (final stock in _stockController.stocks) {
            if (stock.totalQtyAvailable <= 0) {
              apiNotices.add(
                LogisticNotice(
                  id: 'api-empty-${stock.id}',
                  kind: 'empty',
                  itemId: stock.id.toString(),
                  warehouseId: 'Gudang Utama',
                  quantity: 0,
                  minimum: 10,
                ),
              );
            } else if (stock.totalQtyAvailable <= 10) {
              apiNotices.add(
                LogisticNotice(
                  id: 'api-low-${stock.id}',
                  kind: 'low',
                  itemId: stock.id.toString(),
                  warehouseId: 'Gudang Utama',
                  quantity: stock.totalQtyAvailable.toInt(),
                  minimum: 10,
                ),
              );
            }
          }

          final all = <LogisticNotice>[
            ...apiNotices,
            ...store.visibleNotices,
          ];

          final list = all.where((n) {
            if (_filter == 'all') return true;
            if (_filter == 'upcoming') {
              return <String>{'critical', 'soon', 'watch'}.contains(n.kind);
            }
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
            const MapEntry('empty', 'Kosong'),
            const MapEntry('low', 'Menipis'),
            const MapEntry('expired', 'Kedaluwarsa'),
            const MapEntry('critical', 'Kritis'),
            const MapEntry('soon', 'Segera'),
            const MapEntry('watch', 'Dipantau'),
          ];

          return Scaffold(
            backgroundColor: logisticBg,
            appBar: LogisticAppBar(
              title: 'Notifikasi',
              subtitle: '${list.length} peringatan stok',
              actions: <Widget>[
                IconButton(
                  onPressed: () {
                    store.markAllNoticesRead();
                    _stockController.refreshData();
                  },
                  tooltip: 'Segarkan data',
                  icon: const Icon(Icons.refresh_rounded, color: logisticNavy),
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
                      'Peringatan otomatis berdasarkan stok aktif & batas minimum barang.',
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
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final notice = list[index];

                            // Cek apakah item dari API stocks
                            final apiItem = _stockController.stocks
                                .firstWhereOrNull(
                              (s) => s.id.toString() == notice.itemId,
                            );

                            final storeItem = store.itemById(notice.itemId);
                            final itemName = apiItem?.name ??
                                storeItem?.name ??
                                'Barang #${notice.itemId}';

                            final detail = notice.kind == 'empty'
                                ? 'Stok barang kosong (0 tersedia). Segera ajukan pengadaan barang masuk.'
                                : notice.kind == 'low'
                                ? 'Sisa stok ${notice.quantity} unit. Sudah mendekati batas minimum stok.'
                                : 'Peringatan batch kadaluwarsa / pemantauan logistik.';

                            return LogisticCard(
                              padding: const EdgeInsets.all(12),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LogisticStockScreen(),
                                  ),
                                );
                              },
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    margin: const EdgeInsets.only(top: 5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _noticeDot(notice.kind),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                itemName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                  color: logisticNavy,
                                                ),
                                              ),
                                            ),
                                            LogisticBadge(
                                              notice.label,
                                              background: _noticeDot(
                                                notice.kind,
                                              ).withValues(alpha: 0.15),
                                              foreground: _noticeDot(
                                                notice.kind,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          detail,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: logisticMute,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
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
        });
      },
    );
  }

  Color _noticeDot(String kind) {
    if (kind == 'expired' || kind == 'critical' || kind == 'empty') {
      return logisticBad;
    }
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
