
import 'package:flutter/material.dart';

// ============================================================
// LOGISTIC COLORS
// ============================================================

const Color logisticNavy = Color(0xFF002147);
const Color logisticNavy800 = Color(0xFF0D3160);
const Color logisticNavy100 = Color(0xFFDFE7F2);
const Color logisticNavy50 = Color(0xFFF0F4F9);
const Color logisticOrange = Color(0xFFFF8C00);
const Color logisticOrange50 = Color(0xFFFFF3E2);
const Color logisticInk = Color(0xFF0F1B2D);
const Color logisticMute = Color(0xFF566377);
const Color logisticLine = Color(0xFFE2E8F0);
const Color logisticBg = Color(0xFFF4F6FA);
const Color logisticOk = Color(0xFF14753A);
const Color logisticOk50 = Color(0xFFE6F5EC);
const Color logisticWarn = Color(0xFF9A5200);
const Color logisticWarn50 = Color(0xFFFFF1D9);
const Color logisticBad = Color(0xFFB8202A);
const Color logisticBad50 = Color(0xFFFDEBEC);

// ============================================================
// CONSTANT DATA
// ============================================================

const List<String> logisticMonths = <String>[
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> logisticCategories = <String>[
  'Pangan',
  'Sandang & Perlengkapan',
  'Tenda & Hunian',
  'Kebersihan & Kesehatan',
  'Peralatan',
];

const List<String> logisticUnits = <String>[
  'PAKET',
  'BUAH',
  'PCS',
  'KALENG',
  'LEMBAR',
  'PASANG',
  'BOX',
  'DUS',
  'UNIT',
  'SET',
];

const List<String> logisticSources = <String>[
  'BNPB',
  'BPBD Provinsi Jawa Timur',
  'Pemerintah Kabupaten Jember',
  'Lainnya',
];

const List<String> logisticOfficers = <String>[
  'Dewi Lestari',
  'Bagas Pratama',
  'Yoga Santoso',
  'Maya Anggraini',
];

const Map<String, String> logisticWarehouses = <String, String>{
  'G1': 'Gudang 1',
  'G2': 'Gudang 2',
  'G3': 'Gudang 3',
};

// ============================================================
// HELPER FUNCTIONS
// ============================================================

String logisticWarehouseName(String id) =>
    logisticWarehouses[id] ?? id;

String logisticNumber(num value) {
  final raw = value.round().toString();
  return raw.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
}

String logisticDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')} '
      '${logisticMonths[date.month - 1].substring(0, 3)} '
      '${date.year}';
}

String logisticDateLong(DateTime date) {
  const days = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  return '${days[date.weekday - 1]}, '
      '${date.day} '
      '${logisticMonths[date.month - 1]} '
      '${date.year}';
}

String logisticDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime? logisticParseDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

String logisticMonthLabel(DateTime date) =>
    '${logisticMonths[date.month - 1]} ${date.year}';

// ============================================================
// JSON HELPER
// ============================================================

int logisticJsonInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double logisticJsonDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

String logisticJsonString(dynamic value, [String fallback = '']) {
  return value == null ? fallback : value.toString();
}

bool logisticJsonBool(dynamic value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value == 1 || value == '1' || value == 'true') return true;
  if (value == 0 || value == '0' || value == 'false') return false;
  return fallback;
}

// ============================================================
// LOGISTIC ITEM - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticItem {
  final String id;
  final String code;
  final String name;
  final String category;
  final String description;
  final String unit;
  final String? altUnit;
  final int? conversion;
  final int minimum;
  final bool hasExpiry;
  final bool active;

  const LogisticItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.description,
    required this.unit,
    this.altUnit,
    this.conversion,
    required this.minimum,
    required this.hasExpiry,
    this.active = true,
  });

  LogisticItem copyWith({
    String? id,
    String? code,
    String? name,
    String? category,
    String? description,
    String? unit,
    String? altUnit,
    bool clearAltUnit = false,
    int? conversion,
    bool clearConversion = false,
    int? minimum,
    bool? hasExpiry,
    bool? active,
  }) =>
      LogisticItem(
        id: id ?? this.id,
        code: code ?? this.code,
        name: name ?? this.name,
        category: category ?? this.category,
        description: description ?? this.description,
        unit: unit ?? this.unit,
        altUnit: clearAltUnit ? null : (altUnit ?? this.altUnit),
        conversion: clearConversion ? null : (conversion ?? this.conversion),
        minimum: minimum ?? this.minimum,
        hasExpiry: hasExpiry ?? this.hasExpiry,
        active: active ?? this.active,
      );

  int? factorFor(String inputUnit) {
    if (inputUnit == unit) return 1;

    if (inputUnit == altUnit &&
        conversion != null &&
        conversion! > 0) {
      return conversion;
    }

    return null;
  }

  List<String> get transactionUnits =>
      altUnit != null && conversion != null && conversion! > 0
          ? <String>[unit, altUnit!]
          : <String>[unit];
}

// ============================================================
// LOGISTIC BATCH - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticBatch {
  final String id;
  final String itemId;
  final String warehouseId;
  final String batchCode;
  final String? expiry;
  final String receivedDate;
  final int initialQty;
  int remainingQty;
  final String transactionNo;

  LogisticBatch({
    required this.id,
    required this.itemId,
    required this.warehouseId,
    required this.batchCode,
    required this.expiry,
    required this.receivedDate,
    required this.initialQty,
    required this.remainingQty,
    required this.transactionNo,
  });

  bool get isEmpty => remainingQty <= 0;

  bool get isExpired =>
      expiry != null &&
      expiry!.compareTo(logisticDateKey(DateTime.now())) < 0;

  bool isExpiredAt(DateTime date) =>
      expiry != null &&
      expiry!.compareTo(logisticDateKey(date)) < 0;

  bool isUsableAt(DateTime date) =>
      remainingQty > 0 && !isExpiredAt(date);
}

// ============================================================
// LOGISTIC LINE DRAFT - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticLineDraft {
  String itemId;
  String quantity;
  String unit;
  String batchCode;
  String expiry;
  String note;
  String batchId;

  LogisticLineDraft({
    this.itemId = '',
    this.quantity = '',
    this.unit = '',
    this.batchCode = '',
    this.expiry = '',
    this.note = '',
    this.batchId = '',
  });
}

// ============================================================
// LOGISTIC TRANSACTION LINE - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticTxLine {
  final String itemId;
  final int quantity;
  final int inputQuantity;
  final String inputUnit;
  final String? batchCode;
  final String? expiry;
  final String? note;
  final List<String> allocatedBatchIds;

  const LogisticTxLine({
    required this.itemId,
    required this.quantity,
    required this.inputQuantity,
    required this.inputUnit,
    this.batchCode,
    this.expiry,
    this.note,
    this.allocatedBatchIds = const <String>[],
  });
}

// ============================================================
// LOGISTIC TRANSACTION - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticTransaction {
  final String number;
  final String type;
  final String date;
  final String time;
  final String warehouseId;
  final String officer;
  final String? documentNumber;
  final String? note;
  final String? source;
  final String? sourceName;
  final String? physicalReceiver;
  final String? purpose;
  final String? location;
  final String? recipient;
  final String? organization;
  final String? handedOverBy;
  final List<LogisticTxLine> lines;

  const LogisticTransaction({
    required this.number,
    required this.type,
    required this.date,
    required this.time,
    required this.warehouseId,
    required this.officer,
    required this.lines,
    this.documentNumber,
    this.note,
    this.source,
    this.sourceName,
    this.physicalReceiver,
    this.purpose,
    this.location,
    this.recipient,
    this.organization,
    this.handedOverBy,
  });

  bool get isIncoming => type == 'in';

  String get sourceLabel =>
      source == 'Lainnya' ? (sourceName ?? 'Lainnya') : (source ?? '—');
}

// ============================================================
// LOGISTIC STOCK SUMMARY - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticStockSummary {
  final LogisticItem item;
  final String warehouseId;
  final int usable;
  final int expired;
  final int total;
  final List<LogisticBatch> batches;
  final String status;

  const LogisticStockSummary({
    required this.item,
    required this.warehouseId,
    required this.usable,
    required this.expired,
    required this.total,
    required this.batches,
    required this.status,
  });
}

// ============================================================
// LOGISTIC NOTICE - MODEL LAMA DIPERTAHANKAN
// ============================================================

class LogisticNotice {
  final String id;
  final String kind;
  final String itemId;
  final String warehouseId;
  final int quantity;
  final int? days;
  final int? minimum;
  final LogisticBatch? batch;

  const LogisticNotice({
    required this.id,
    required this.kind,
    required this.itemId,
    required this.warehouseId,
    required this.quantity,
    this.days,
    this.minimum,
    this.batch,
  });

  String get label {
    switch (kind) {
      case 'expired':
        return 'Kedaluwarsa';
      case 'critical':
        return 'Kritis';
      case 'soon':
        return 'Segera';
      case 'watch':
        return 'Perlu dipantau';
      case 'low':
        return 'Menipis';
      case 'empty':
        return 'Kosong';
      default:
        return 'Aman';
    }
  }
}

// ============================================================
// API STOCK MODEL - MODEL BARU
// Tidak menggantikan LogisticStockSummary
// ============================================================

class LogisticStockApi {
  final int id;
  final String itemCode;
  final String name;
  final bool isActive;
  final String categoryName;
  final String unitName;
  final double totalQtyIn;
  final double totalQtyAvailable;
  final int totalBatches;

  const LogisticStockApi({
    required this.id,
    required this.itemCode,
    required this.name,
    required this.isActive,
    required this.categoryName,
    required this.unitName,
    required this.totalQtyIn,
    required this.totalQtyAvailable,
    required this.totalBatches,
  });

  factory LogisticStockApi.fromJson(Map<String, dynamic> json) {
    return LogisticStockApi(
      id: logisticJsonInt(json['id']),
      itemCode: logisticJsonString(json['item_code']),
      name: logisticJsonString(json['name']),
      isActive: logisticJsonBool(json['is_active']),
      categoryName: logisticJsonString(json['category_name'], '-'),
      unitName: logisticJsonString(json['unit_name'], '-'),
      totalQtyIn: logisticJsonDouble(json['total_qty_in']),
      totalQtyAvailable:
          logisticJsonDouble(json['total_qty_available']),
      totalBatches: logisticJsonInt(json['total_batches']),
    );
  }
}

// ============================================================
// API PAGINATION MODEL
// ============================================================

class LogisticApiPagination<T> {
  final List<T> data;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final String? nextPageUrl;
  final String? previousPageUrl;

  const LogisticApiPagination({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    this.nextPageUrl,
    this.previousPageUrl,
  });

  factory LogisticApiPagination.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parser,
  ) {
    final rows = json['data'] as List? ?? [];

    return LogisticApiPagination<T>(
      data: rows
          .whereType<Map>()
          .map(
            (item) => parser(Map<String, dynamic>.from(item)),
          )
          .toList(),
      currentPage: logisticJsonInt(json['current_page'], 1),
      lastPage: logisticJsonInt(json['last_page'], 1),
      total: logisticJsonInt(json['total']),
      perPage: logisticJsonInt(json['per_page'], 10),
      nextPageUrl: json['next_page_url']?.toString(),
      previousPageUrl: json['prev_page_url']?.toString(),
    );
  }
}

// ============================================================
// API RESPONSE MODEL
// ============================================================

class LogisticApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  const LogisticApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory LogisticApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? parser,
  ) {
    final rawData = json['data'];

    return LogisticApiResponse<T>(
      success: logisticJsonBool(json['success']),
      message: logisticJsonString(json['message']),
      data: parser != null && rawData != null
          ? parser(rawData)
          : null,
    );
  }
}



typedef LogisticPage<T> = LogisticApiPagination<T>;

typedef LogisticStock = LogisticStockApi;