import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;

import '../models/logistic_models.dart';

class LogisticStore extends ChangeNotifier {
  LogisticStore._() {
    _seedItems();
    _seedBatches();
    _seedTransactions();
  }

  static final LogisticStore instance = LogisticStore._();

  final List<LogisticItem> _items = <LogisticItem>[];
  final List<LogisticBatch> _batches = <LogisticBatch>[];
  final List<LogisticTransaction> _transactions = <LogisticTransaction>[];
  final Set<String> _readNotices = <String>{};

  bool notificationsForStock = true;
  int criticalDays = 7;
  int soonDays = 30;
  int watchDays = 90;
  String officerName = 'Dewi Lestari';
  final String officerEmail = 'petugas.logistik@contoh.go.id';

  List<LogisticItem> get items => List<LogisticItem>.unmodifiable(_items);
  List<LogisticBatch> get batches => List<LogisticBatch>.unmodifiable(_batches);
  List<LogisticTransaction> get transactions =>
      List<LogisticTransaction>.unmodifiable(_transactions);
  List<LogisticTransaction> get recentTransactions {
    final list = List<LogisticTransaction>.of(_transactions);
    list.sort((a, b) => '${b.date}${b.time}'.compareTo('${a.date}${a.time}'));
    return list;
  }

  int get unreadCount =>
      notices.where((n) => !_readNotices.contains(n.id)).length;
  bool isNoticeRead(String id) => _readNotices.contains(id);
  List<LogisticNotice> get notices {
    final out = <LogisticNotice>[];
    final today = DateTime.now();
    for (final batch in _batches) {
      final item = itemById(batch.itemId);
      if (item == null ||
          !item.hasExpiry ||
          batch.remainingQty <= 0 ||
          batch.expiry == null)
        continue;
      final date = logisticParseDate(batch.expiry);
      if (date == null) continue;
      final days = date
          .difference(DateTime(today.year, today.month, today.day))
          .inDays;
      String? kind;
      if (days < 0) {
        kind = 'expired';
      } else if (days <= criticalDays) {
        kind = 'critical';
      } else if (days <= soonDays) {
        kind = 'soon';
      } else if (days <= watchDays) {
        kind = 'watch';
      }
      if (kind != null) {
        out.add(
          LogisticNotice(
            id: 'exp:${batch.id}',
            kind: kind,
            itemId: batch.itemId,
            warehouseId: batch.warehouseId,
            quantity: batch.remainingQty,
            days: days,
            batch: batch,
          ),
        );
      }
    }
    for (final row in stockSummaries) {
      if (row.status == 'empty') {
        out.add(
          LogisticNotice(
            id: 'empty:${row.item.id}:${row.warehouseId}',
            kind: 'empty',
            itemId: row.item.id,
            warehouseId: row.warehouseId,
            quantity: 0,
            minimum: row.item.minimum,
          ),
        );
      } else if (row.status == 'low') {
        out.add(
          LogisticNotice(
            id: 'low:${row.item.id}:${row.warehouseId}',
            kind: 'low',
            itemId: row.item.id,
            warehouseId: row.warehouseId,
            quantity: row.usable,
            minimum: row.item.minimum,
          ),
        );
      }
    }
    const rank = <String, int>{
      'expired': 0,
      'critical': 1,
      'empty': 2,
      'soon': 3,
      'low': 4,
      'watch': 5,
    };
    out.sort((a, b) => (rank[a.kind] ?? 9).compareTo(rank[b.kind] ?? 9));
    return out;
  }

  LogisticItem? itemById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<LogisticStockSummary> get stockSummaries {
    final now = DateTime.now();
    final out = <LogisticStockSummary>[];
    for (final item in _items) {
      for (final warehouseId in logisticWarehouses.keys) {
        final bs = _batches
            .where((b) => b.itemId == item.id && b.warehouseId == warehouseId)
            .toList();
        if (bs.isEmpty) continue;
        final live = bs.where((b) => b.remainingQty > 0).toList();
        final expired = live
            .where((b) => b.isExpiredAt(now))
            .fold<int>(0, (s, b) => s + b.remainingQty);
        final usable = live
            .where((b) => !b.isExpiredAt(now))
            .fold<int>(0, (s, b) => s + b.remainingQty);
        final status = usable <= 0
            ? 'empty'
            : (usable <= item.minimum ? 'low' : 'normal');
        out.add(
          LogisticStockSummary(
            item: item,
            warehouseId: warehouseId,
            usable: usable,
            expired: expired,
            total: usable + expired,
            batches: bs,
            status: status,
          ),
        );
      }
    }
    return out;
  }

  LogisticStockSummary? stockFor(String itemId, String warehouseId) {
    for (final row in stockSummaries) {
      if (row.item.id == itemId && row.warehouseId == warehouseId) return row;
    }
    return null;
  }

  int usableQuantity(String itemId, String warehouseId, {DateTime? asOf}) {
    final date = asOf ?? DateTime.now();
    return _batches
        .where(
          (b) =>
              b.itemId == itemId &&
              b.warehouseId == warehouseId &&
              b.remainingQty > 0 &&
              !b.isExpiredAt(date),
        )
        .fold<int>(0, (sum, b) => sum + b.remainingQty);
  }

  List<LogisticBatch> batchesForItem(
    String itemId, {
    String? warehouseId,
    bool includeEmpty = true,
  }) {
    final result = _batches
        .where(
          (b) =>
              b.itemId == itemId &&
              (warehouseId == null || b.warehouseId == warehouseId) &&
              (includeEmpty || b.remainingQty > 0),
        )
        .toList();
    result.sort(
      (a, b) => (a.expiry ?? '9999-12-31').compareTo(b.expiry ?? '9999-12-31'),
    );
    return result;
  }

  void markNoticeRead(String id) {
    _readNotices.add(id);
    notifyListeners();
  }

  void markAllNoticesRead() {
    _readNotices.addAll(notices.map((n) => n.id));
    notifyListeners();
  }

  void saveItem(LogisticItem item) {
    final index = _items.indexWhere((x) => x.id == item.id);
    if (index == -1) {
      _items.add(item);
    } else {
      _items[index] = item;
    }
    notifyListeners();
  }

  String? addIncoming({
    required String number,
    required DateTime date,
    required String warehouseId,
    required String officer,
    required String source,
    required String sourceName,
    required String physicalReceiver,
    required String documentNumber,
    required String note,
    required List<LogisticLineDraft> lines,
  }) {
    final duplicate = _transactions.any(
      (t) => t.number.toLowerCase() == number.trim().toLowerCase(),
    );
    if (number.trim().isEmpty) return 'Nomor transaksi wajib diisi.';
    if (duplicate) return 'Nomor transaksi $number sudah digunakan.';
    if (!logisticWarehouses.containsKey(warehouseId))
      return 'Pilih gudang tujuan terlebih dahulu.';
    if (source.isEmpty) return 'Pilih sumber bantuan.';
    if (lines.isEmpty) return 'Tambahkan minimal satu barang.';
    final dateKey = logisticDateKey(date);
    final builtLines = <LogisticTxLine>[];
    for (final line in lines) {
      final item = itemById(line.itemId);
      if (item == null || !item.active)
        return 'Pilih barang yang terdaftar dan masih aktif.';
      final qty = int.tryParse(line.quantity);
      if (qty == null || qty <= 0)
        return 'Jumlah setiap barang harus bilangan bulat lebih dari 0.';
      final factor = item.factorFor(line.unit);
      if (factor == null)
        return 'Satuan ${line.unit} belum memiliki konversi yang valid untuk ${item.name}.';
      if (item.hasExpiry) {
        if (line.batchCode.trim().isEmpty)
          return 'Nomor batch wajib diisi untuk ${item.name}.';
        final exp = logisticParseDate(line.expiry);
        if (exp == null)
          return 'Tanggal kedaluwarsa wajib diisi untuk ${item.name}.';
        if (logisticDateKey(exp).compareTo(dateKey) < 0)
          return 'Tanggal kedaluwarsa ${item.name} tidak boleh sebelum tanggal penerimaan.';
      }
      builtLines.add(
        LogisticTxLine(
          itemId: item.id,
          quantity: qty * factor,
          inputQuantity: qty,
          inputUnit: line.unit,
          batchCode: line.batchCode.trim().isEmpty
              ? null
              : line.batchCode.trim(),
          expiry: line.expiry.isEmpty ? null : line.expiry,
          note: line.note.trim().isEmpty ? null : line.note.trim(),
        ),
      );
    }
    final tx = LogisticTransaction(
      number: number.trim(),
      type: 'in',
      date: dateKey,
      time:
          '${TimeOfDay.now().hour.toString().padLeft(2, '0')}:${TimeOfDay.now().minute.toString().padLeft(2, '0')}',
      warehouseId: warehouseId,
      officer: officer,
      source: source,
      sourceName: source == 'Lainnya' ? sourceName.trim() : null,
      physicalReceiver: physicalReceiver.trim().isEmpty
          ? null
          : physicalReceiver.trim(),
      documentNumber: documentNumber.trim().isEmpty
          ? null
          : documentNumber.trim(),
      note: note.trim().isEmpty ? null : note.trim(),
      lines: builtLines,
    );
    _transactions.add(tx);
    for (var i = 0; i < builtLines.length; i++) {
      final line = builtLines[i];
      final item = itemById(line.itemId)!;
      _batches.add(
        LogisticBatch(
          id: '${tx.number}#$i',
          itemId: line.itemId,
          warehouseId: warehouseId,
          batchCode: line.batchCode ?? '—',
          expiry: item.hasExpiry ? line.expiry : null,
          receivedDate: dateKey,
          initialQty: line.quantity,
          remainingQty: line.quantity,
          transactionNo: tx.number,
        ),
      );
    }
    notifyListeners();
    return null;
  }

  String? addOutgoing({
    required String number,
    required DateTime date,
    required String warehouseId,
    required String officer,
    required String purpose,
    required String location,
    required String recipient,
    required String organization,
    required String handedOverBy,
    required String documentNumber,
    required String note,
    required List<LogisticLineDraft> lines,
  }) {
    if (number.trim().isEmpty) return 'Nomor transaksi wajib diisi.';
    if (_transactions.any(
      (t) => t.number.toLowerCase() == number.trim().toLowerCase(),
    ))
      return 'Nomor transaksi $number sudah digunakan.';
    if (!logisticWarehouses.containsKey(warehouseId))
      return 'Pilih gudang asal terlebih dahulu.';
    if (recipient.trim().isEmpty) return 'Nama penerima wajib diisi.';
    if (organization.trim().isEmpty)
      return 'Instansi/posko penerima wajib diisi.';
    if (lines.isEmpty) return 'Tambahkan minimal satu barang.';

    // Validasi seluruh baris lebih dahulu agar stok tidak berkurang sebagian jika satu baris gagal.
    final plan = <MapEntry<LogisticLineDraft, List<MapEntry<String, int>>>>[];
    final working = <String, int>{
      for (final b in _batches) b.id: b.remainingQty,
    };
    final dateKey = logisticDateKey(date);
    for (final line in lines) {
      final item = itemById(line.itemId);
      if (item == null || !item.active)
        return 'Pilih barang yang terdaftar dan masih aktif.';
      final qty = int.tryParse(line.quantity);
      if (qty == null || qty <= 0)
        return 'Jumlah setiap barang harus bilangan bulat lebih dari 0.';
      final factor = item.factorFor(line.unit);
      if (factor == null)
        return 'Satuan ${line.unit} belum memiliki konversi yang valid untuk ${item.name}.';
      final baseQty = qty * factor;
      final candidates =
          _batches
              .where(
                (b) =>
                    b.itemId == item.id &&
                    b.warehouseId == warehouseId &&
                    working[b.id]! > 0 &&
                    !b.isExpiredAt(date) &&
                    (line.batchId.isEmpty || b.id == line.batchId),
              )
              .toList()
            ..sort(
              (a, b) => (a.expiry ?? '9999-12-31').compareTo(
                b.expiry ?? '9999-12-31',
              ),
            );
      final available = candidates.fold<int>(
        0,
        (sum, b) => sum + working[b.id]!,
      );
      if (baseQty > available)
        return 'Stok ${item.name} tidak cukup. Tersedia ${logisticNumber(available)} ${item.unit} di ${logisticWarehouseName(warehouseId)}.';
      var remainingNeed = baseQty;
      final allocations = <MapEntry<String, int>>[];
      for (final batch in candidates) {
        if (remainingNeed <= 0) break;
        final take = remainingNeed < working[batch.id]!
            ? remainingNeed
            : working[batch.id]!;
        allocations.add(MapEntry<String, int>(batch.id, take));
        working[batch.id] = working[batch.id]! - take;
        remainingNeed -= take;
      }
      plan.add(
        MapEntry<LogisticLineDraft, List<MapEntry<String, int>>>(
          line,
          allocations,
        ),
      );
    }

    final builtLines = <LogisticTxLine>[];
    for (final entry in plan) {
      final draft = entry.key;
      final item = itemById(draft.itemId)!;
      final inputQty = int.parse(draft.quantity);
      final factor = item.factorFor(draft.unit)!;
      final allocations = entry.value;
      for (final allocation in allocations) {
        final batch = _batches.firstWhere((b) => b.id == allocation.key);
        batch.remainingQty -= allocation.value;
      }
      builtLines.add(
        LogisticTxLine(
          itemId: item.id,
          quantity: inputQty * factor,
          inputQuantity: inputQty,
          inputUnit: draft.unit,
          note: draft.note.trim().isEmpty ? null : draft.note.trim(),
          allocatedBatchIds: allocations.map((a) => a.key).toList(),
        ),
      );
    }
    final tx = LogisticTransaction(
      number: number.trim(),
      type: 'out',
      date: dateKey,
      time:
          '${TimeOfDay.now().hour.toString().padLeft(2, '0')}:${TimeOfDay.now().minute.toString().padLeft(2, '0')}',
      warehouseId: warehouseId,
      officer: officer,
      purpose: purpose.trim().isEmpty
          ? 'Penyaluran bantuan logistik'
          : purpose.trim(),
      location: location.trim().isEmpty ? null : location.trim(),
      recipient: recipient.trim(),
      organization: organization.trim(),
      handedOverBy: handedOverBy.trim().isEmpty ? null : handedOverBy.trim(),
      documentNumber: documentNumber.trim().isEmpty
          ? null
          : documentNumber.trim(),
      note: note.trim().isEmpty ? null : note.trim(),
      lines: builtLines,
    );
    _transactions.add(tx);
    notifyListeners();
    return null;
  }

  String nextTransactionNumber(String type, DateTime date) {
    final prefix = type == 'in' ? 'IN' : 'OUT';
    final month = '${date.year}-${date.month.toString().padLeft(2, '0')}';
    var number =
        _transactions
            .where((t) => t.type == type && t.date.startsWith(month))
            .length +
        1;
    String candidate() => '$prefix-$month-${number.toString().padLeft(3, '0')}';
    while (_transactions.any((t) => t.number == candidate())) {
      number++;
    }
    return candidate();
  }

  LogisticTransaction? transactionByNumber(String number) {
    for (final tx in _transactions) {
      if (tx.number == number) return tx;
    }
    return null;
  }

  void updateAlertSettings({
    bool? stock,
    int? critical,
    int? soon,
    int? watch,
  }) {
    if (stock != null) notificationsForStock = stock;
    if (critical != null) criticalDays = critical;
    if (soon != null) soonDays = soon;
    if (watch != null) watchDays = watch;
    notifyListeners();
  }

  List<LogisticNotice> get visibleNotices => notificationsForStock
      ? notices
      : notices.where((n) => n.kind != 'low' && n.kind != 'empty').toList();

  void _seedItems() {
    _items.addAll(const <LogisticItem>[
      LogisticItem(
        id: 'i1',
        code: 'LOG-001',
        name: 'Air mineral 600 ml',
        category: 'Pangan',
        description: 'Air minum dalam kemasan botol 600 ml.',
        unit: 'DUS',
        minimum: 100,
        hasExpiry: true,
      ),
      LogisticItem(
        id: 'i2',
        code: 'LOG-002',
        name: 'Makanan siap saji',
        category: 'Pangan',
        description: 'Paket makanan siap santap untuk pengungsi.',
        unit: 'PAKET',
        minimum: 150,
        hasExpiry: true,
      ),
      LogisticItem(
        id: 'i3',
        code: 'LOG-003',
        name: 'Lauk pauk',
        category: 'Pangan',
        description: 'Lauk kaleng (sarden, kornet, dan sejenisnya).',
        unit: 'KALENG',
        minimum: 200,
        hasExpiry: true,
      ),
      LogisticItem(
        id: 'i4',
        code: 'LOG-004',
        name: 'Makanan tambahan gizi',
        category: 'Pangan',
        description: 'Makanan tambahan gizi untuk balita dan ibu hamil.',
        unit: 'KALENG',
        minimum: 300,
        hasExpiry: true,
      ),
      LogisticItem(
        id: 'i5',
        code: 'LOG-005',
        name: 'Biskuit energi',
        category: 'Pangan',
        description: 'Biskuit energi tinggi.',
        unit: 'BOX',
        altUnit: 'DUS',
        minimum: 50,
        hasExpiry: true,
      ),
      LogisticItem(
        id: 'i6',
        code: 'LOG-006',
        name: 'Paket kebersihan keluarga',
        category: 'Kebersihan & Kesehatan',
        description: 'Sabun, sikat gigi, pasta gigi, handuk, deterjen.',
        unit: 'PAKET',
        minimum: 50,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i7',
        code: 'LOG-007',
        name: 'Family kit',
        category: 'Sandang & Perlengkapan',
        description: 'Perlengkapan keluarga: alat makan, alat masak, perlengkapan tidur.',
        unit: 'PAKET',
        minimum: 50,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i8',
        code: 'LOG-008',
        name: 'Baby kit',
        category: 'Sandang & Perlengkapan',
        description: 'Perlengkapan bayi.',
        unit: 'PAKET',
        minimum: 20,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i9',
        code: 'LOG-009',
        name: 'Selimut',
        category: 'Sandang & Perlengkapan',
        description: 'Selimut dewasa.',
        unit: 'BUAH',
        minimum: 100,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i10',
        code: 'LOG-010',
        name: 'Kasur lipat',
        category: 'Tenda & Hunian',
        description: 'Kasur lipat portabel.',
        unit: 'BUAH',
        minimum: 50,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i11',
        code: 'LOG-011',
        name: 'Tenda gulung',
        category: 'Tenda & Hunian',
        description: 'Tenda gulung darurat per unit.',
        unit: 'PCS',
        minimum: 25,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i12',
        code: 'LOG-012',
        name: 'Jas hujan',
        category: 'Sandang & Perlengkapan',
        description: 'Jas hujan ponco.',
        unit: 'PCS',
        minimum: 100,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i13',
        code: 'LOG-013',
        name: 'Sepatu boot',
        category: 'Sandang & Perlengkapan',
        description: 'Sepatu boot karet.',
        unit: 'PASANG',
        minimum: 50,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i14',
        code: 'LOG-014',
        name: 'Jerigen 20 L',
        category: 'Peralatan',
        description: 'Jerigen air kapasitas 20 liter.',
        unit: 'BUAH',
        minimum: 30,
        hasExpiry: false,
      ),
      LogisticItem(
        id: 'i15',
        code: 'LOG-015',
        name: 'Masker medis',
        category: 'Kebersihan & Kesehatan',
        description: 'Masker medis 3 ply.',
        unit: 'PCS',
        altUnit: 'BOX',
        conversion: 50,
        minimum: 500,
        hasExpiry: true,
      ),
    ]);
  }

  void _addSeedBatch(
    String id,
    String itemId,
    String warehouseId,
    int quantity,
    String? expiry,
    String code,
  ) {
    _batches.add(
      LogisticBatch(
        id: id,
        itemId: itemId,
        warehouseId: warehouseId,
        batchCode: code,
        expiry: expiry,
        receivedDate: '2026-10-01',
        initialQty: quantity,
        remainingQty: quantity,
        transactionNo: 'IN-2026-10-001',
      ),
    );
  }

  void _seedBatches() {
    _addSeedBatch('b1', 'i1', 'G1', 160, '2027-04-10', 'AM-1026');
    _addSeedBatch('b2', 'i1', 'G2', 70, '2026-11-20', 'AM-0926');
    _addSeedBatch('b3', 'i2', 'G1', 120, '2026-11-15', 'MSS-0826');
    _addSeedBatch('b4', 'i2', 'G2', 50, '2026-11-08', 'MSS-1015');
    _addSeedBatch('b5', 'i3', 'G1', 50, '2026-10-05', 'LP-0426');
    _addSeedBatch('b6', 'i3', 'G2', 250, '2027-03-01', 'LP-0918');
    _addSeedBatch('b7', 'i4', 'G2', 330, '2027-01-20', 'MTG-0926');
    _addSeedBatch('b8', 'i5', 'G1', 35, '2026-10-30', 'BS-0926');
    _addSeedBatch('b9', 'i5', 'G2', 75, '2027-01-15', 'BS-1015');
    _addSeedBatch('b10', 'i6', 'G1', 40, null, 'LOT-KB-01');
    _addSeedBatch('b11', 'i6', 'G2', 80, null, 'LOT-KB-02');
    _addSeedBatch('b12', 'i7', 'G1', 125, null, 'LOT-FK-01');
    _addSeedBatch('b13', 'i8', 'G1', 0, null, 'LOT-BK-01');
    _addSeedBatch('b14', 'i9', 'G1', 130, null, 'LOT-SL-01');
    _addSeedBatch('b15', 'i9', 'G2', 90, null, 'LOT-SL-02');
    _addSeedBatch('b16', 'i10', 'G1', 40, null, 'LOT-KS-01');
    _addSeedBatch('b17', 'i10', 'G2', 70, null, 'LOT-KS-02');
    _addSeedBatch('b18', 'i11', 'G1', 12, null, 'LOT-TD-01');
    _addSeedBatch('b19', 'i11', 'G2', 32, null, 'LOT-TD-02');
    _addSeedBatch('b20', 'i12', 'G1', 120, null, 'LOT-JH-01');
    _addSeedBatch('b21', 'i13', 'G2', 20, null, 'LOT-SB-01');
    _addSeedBatch('b22', 'i14', 'G1', 35, null, 'LOT-JR-01');
    _addSeedBatch('b23', 'i15', 'G2', 120, '2026-12-30', 'MSK-0926');
  }

  void _seedTransactions() {
    _transactions.addAll(<LogisticTransaction>[
      LogisticTransaction(
        number: 'IN-2026-10-002',
        type: 'in',
        date: '2026-10-15',
        time: '15:20',
        warehouseId: 'G2',
        officer: 'Dewi Lestari',
        source: 'BNPB',
        documentNumber: 'BA-BNPB/1015/2026',
        lines: const [
          LogisticTxLine(
            itemId: 'i2',
            quantity: 250,
            inputQuantity: 250,
            inputUnit: 'PAKET',
            batchCode: 'MSS-1015',
            expiry: '2026-11-08',
          ),
          LogisticTxLine(
            itemId: 'i5',
            quantity: 100,
            inputQuantity: 100,
            inputUnit: 'BOX',
            batchCode: 'BS-1015',
            expiry: '2027-01-15',
          ),
          LogisticTxLine(
            itemId: 'i12',
            quantity: 100,
            inputQuantity: 100,
            inputUnit: 'PCS',
          ),
        ],
      ),
      LogisticTransaction(
        number: 'OUT-2026-10-003',
        type: 'out',
        date: '2026-10-21',
        time: '10:00',
        warehouseId: 'G2',
        officer: 'Maya Anggraini',
        purpose: 'Dukungan kesehatan pengungsi banjir Kec. Ambulu',
        location: 'Kec. Ambulu',
        recipient: 'Koordinator Posko Kesehatan',
        organization: 'Dinas Kesehatan (Posko Ambulu)',
        documentNumber: 'BAST/1021/2026',
        lines: const [
          LogisticTxLine(
            itemId: 'i15',
            quantity: 600,
            inputQuantity: 12,
            inputUnit: 'BOX',
          ),
          LogisticTxLine(
            itemId: 'i5',
            quantity: 30,
            inputQuantity: 30,
            inputUnit: 'BOX',
          ),
          LogisticTxLine(
            itemId: 'i1',
            quantity: 80,
            inputQuantity: 80,
            inputUnit: 'DUS',
          ),
        ],
      ),
      LogisticTransaction(
        number: 'OUT-2026-10-002',
        type: 'out',
        date: '2026-10-18',
        time: '13:40',
        warehouseId: 'G1',
        officer: 'Dewi Lestari',
        purpose: 'Penanganan rumah roboh di Kel. Kepatihan',
        location: 'Kel. Kepatihan, Kec. Kaliwates',
        recipient: 'Lurah Kepatihan',
        organization: 'Kelurahan Kepatihan',
        documentNumber: 'BAST/1018/2026',
        lines: const [
          LogisticTxLine(
            itemId: 'i6',
            quantity: 25,
            inputQuantity: 25,
            inputUnit: 'PAKET',
          ),
          LogisticTxLine(
            itemId: 'i7',
            quantity: 30,
            inputQuantity: 30,
            inputUnit: 'PAKET',
          ),
          LogisticTxLine(
            itemId: 'i9',
            quantity: 60,
            inputQuantity: 60,
            inputUnit: 'BUAH',
          ),
        ],
      ),
      LogisticTransaction(
        number: 'IN-2026-10-001',
        type: 'in',
        date: '2026-10-06',
        time: '11:00',
        warehouseId: 'G1',
        officer: 'Bagas Pratama',
        source: 'BPBD Provinsi Jawa Timur',
        documentNumber: 'BA-PROV/1006/2026',
        lines: const [
          LogisticTxLine(
            itemId: 'i1',
            quantity: 200,
            inputQuantity: 200,
            inputUnit: 'DUS',
            batchCode: 'AM-1026',
            expiry: '2027-04-10',
          ),
          LogisticTxLine(
            itemId: 'i10',
            quantity: 80,
            inputQuantity: 80,
            inputUnit: 'BUAH',
          ),
          LogisticTxLine(
            itemId: 'i6',
            quantity: 100,
            inputQuantity: 100,
            inputUnit: 'PAKET',
          ),
        ],
      ),
      LogisticTransaction(
        number: 'IN-2026-09-002',
        type: 'in',
        date: '2026-09-18',
        time: '14:30',
        warehouseId: 'G1',
        officer: 'Maya Anggraini',
        source: 'Pemerintah Kabupaten Jember',
        documentNumber: 'BA-PEMKAB/0918/2026',
        lines: const [
          LogisticTxLine(
            itemId: 'i2',
            quantity: 400,
            inputQuantity: 400,
            inputUnit: 'PAKET',
          ),
          LogisticTxLine(
            itemId: 'i3',
            quantity: 600,
            inputQuantity: 600,
            inputUnit: 'KALENG',
          ),
        ],
      ),
      LogisticTransaction(
        number: 'OUT-2026-09-001',
        type: 'out',
        date: '2026-09-08',
        time: '08:50',
        warehouseId: 'G1',
        officer: 'Yoga Santoso',
        purpose: 'Penanganan kebakaran rumah di Kel. Banjarsengon',
        location: 'Kel. Banjarsengon, Kec. Patrang',
        recipient: 'Sekretaris Camat Patrang',
        organization: 'Kecamatan Patrang',
        documentNumber: 'BAST/0908/2026',
        lines: const [
          LogisticTxLine(
            itemId: 'i2',
            quantity: 100,
            inputQuantity: 100,
            inputUnit: 'PAKET',
          ),
          LogisticTxLine(
            itemId: 'i3',
            quantity: 120,
            inputQuantity: 120,
            inputUnit: 'KALENG',
          ),
        ],
      ),
    ]);
  }
}
