import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';

import '../controllers/logistic_incoming_controller.dart';
import '../controllers/logistic_outgoing_controller.dart';
import '../controllers/logistic_stock_controller.dart';
import '../models/logistic_models.dart';
import '../services/logistic_master_data_service.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_transactions_screen.dart';
import '../controllers/logistic_item_controller.dart';
import '../models/logistic_item_model.dart';

class LogisticTransactionFormScreen extends StatefulWidget {
  final String type;
  final String? initialItemId;

  const LogisticTransactionFormScreen({
    super.key,
    required this.type,
    this.initialItemId,
  });

  @override
  State<LogisticTransactionFormScreen> createState() =>
      _LogisticTransactionFormScreenState();
}

class _LogisticTransactionFormScreenState
    extends State<LogisticTransactionFormScreen> {
  late final LogisticStockController _stockController;
  late final LogisticIncomingController _incomingController;
  late final LogisticOutgoingController _outgoingController;
  late final LogisticMasterDataService _masterService;
  late final LogisticItemController _itemController;

  late DateTime _date;
  final _dateController = TextEditingController();
  final _recipientController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<_TransactionLineState> _lines = <_TransactionLineState>[];
  List<Map<String, dynamic>> _sources = [];
  List<Map<String, dynamic>> _storages = [];
  List<Map<String, dynamic>> _units = [];
  List<Map<String, dynamic>> _incidentReports = [];

  int? _sourceId;
  int? _storageId;
  int? _incidentId;
  bool _isLoadingMaster = false;
  bool _isSubmitting = false;
  String? _error;

  bool get _isIncoming => widget.type == 'in';

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
    _dateController.text = logisticDateLong(_date);

    _stockController = Get.isRegistered<LogisticStockController>()
        ? Get.find<LogisticStockController>()
        : Get.put(LogisticStockController());
    _itemController = Get.isRegistered<LogisticItemController>()
        ? Get.find<LogisticItemController>()
        : Get.put(LogisticItemController());
    _incomingController = Get.isRegistered<LogisticIncomingController>()
        ? Get.find<LogisticIncomingController>()
        : Get.put(LogisticIncomingController());
    _outgoingController = Get.isRegistered<LogisticOutgoingController>()
        ? Get.find<LogisticOutgoingController>()
        : Get.put(LogisticOutgoingController());
    _masterService = LogisticMasterDataService();

    _lines.add(
      _TransactionLineState(itemId: int.tryParse(widget.initialItemId ?? '')),
    );

    _loadMasterData();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _recipientController.dispose();
    _descriptionController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _loadMasterData() async {
    setState(() => _isLoadingMaster = true);

    try {
      await _itemController.fetchItems();

      if (_itemController.errorMessage.value.isNotEmpty) {
        throw Exception(_itemController.errorMessage.value);
      }

      if (_isIncoming) {
        final results = await Future.wait([
          _masterService.getSources(),
          _masterService.getStorages(),
          _masterService.getUnits(),
        ]);

        if (!mounted) return;

        setState(() {
          _sources = results[0];
          _storages = results[1];
          _units = results[2];
        });
      } else {
        final results = await Future.wait([
          _masterService.getIncidentReports(),
          _masterService.getUnits(),
        ]);

        if (!mounted) return;

        setState(() {
          _incidentReports = results[0];
          _units = results[1];
        });
      }

      _applyDefaultUnits();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            'Gagal memuat pilihan form: ${e.toString().replaceFirst('Exception: ', '')}';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingMaster = false);
      }
    }
  }

  void _applyDefaultUnits() {
    for (final line in _lines) {
      if (line.itemId == null || line.unitId != null) {
        continue;
      }

      final item = _itemController.findById(line.itemId);

      if (item != null) {
        line.unitId = item.unitId;
      }
    }

    if (mounted) setState(() {});
  }

  int? _readInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  String _masterLabel(Map<String, dynamic> row) =>
      (row['name'] ?? row['label'] ?? 'Data #${row['id']}').toString();

  String _incidentLabel(Map<String, dynamic> row) {
    final supplied = row['label']?.toString();
    if (supplied != null && supplied.isNotEmpty) return supplied;
    final incident = row['incident'];
    final event = row['event'];
    final village = row['village'];
    final date = row['date']?.toString();
    final parts = <String>[];
    if (incident is Map && incident['name'] != null)
      parts.add(incident['name'].toString());
    if (event is Map && event['name'] != null)
      parts.add(event['name'].toString());
    if (village is Map && village['name'] != null)
      parts.add(village['name'].toString());
    if (date != null && date.isNotEmpty) parts.add(date);
    if (parts.isEmpty) return 'Laporan Insiden #${row['id']}';
    return parts.join(' • ');
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: _isIncoming ? 'Tanggal penerimaan' : 'Tanggal pengeluaran',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _dateController.text = logisticDateLong(picked);
      _error = null;
    });
  }

  void _addLine() => setState(() {
    _lines.add(_TransactionLineState());
    _error = null;
  });

  void _removeLine(_TransactionLineState line) {
    if (_lines.length <= 1) return;
    setState(() {
      _lines.remove(line);
      line.dispose();
      _error = null;
    });
  }

  void _selectItem(_TransactionLineState line, int? itemId) {
    setState(() {
      line.itemId = itemId;
      line.unitId = null;

      line.batchNumberController.clear();
      line.expiredDate = null;
      line.expiredDateController.clear();

      if (itemId != null) {
        final item = _itemController.findById(itemId);

        if (item != null) {
          line.unitId = item.unitId;
        }
      }

      _error = null;
    });
  }

  bool _showError(String message) {
    setState(() => _error = message);
    return false;
  }

  bool _validate() {
    if (_isIncoming) {
      if (_sourceId == null)
        return _showError('Pilih sumber barang terlebih dahulu.');
      if (_storageId == null)
        return _showError('Pilih gudang tujuan terlebih dahulu.');
    } else {
      if (_incidentId == null)
        return _showError('Pilih laporan insiden terlebih dahulu.');
      if (_recipientController.text.trim().isEmpty)
        return _showError('Nama penerima wajib diisi.');
    }
    if (_lines.isEmpty) return _showError('Tambahkan minimal satu barang.');

    for (var i = 0; i < _lines.length; i++) {
      final line = _lines[i];
      if (line.itemId == null)
        return _showError('Pilih barang pada item ${i + 1}.');
      final item = _itemController.findById(line.itemId);
      if (item == null)
        return _showError('Barang pada item ${i + 1} tidak ditemukan.');
      final qty = int.tryParse(line.qtyController.text.trim());
      if (qty == null || qty <= 0)
        return _showError('Jumlah item ${i + 1} harus lebih dari 0.');
      if (line.unitId == null && _isIncoming) {
        return _showError('Pilih satuan untuk ${item.name}.');
      }
      if (_isIncoming && line.batchNumberController.text.trim().isEmpty) {
        return _showError('Nomor batch item ${i + 1} wajib diisi.');
      }
    }
    return true;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final itemPayload = _lines.map((line) {
      final item = <String, dynamic>{
        'item_id': line.itemId,
        'qty': int.parse(line.qtyController.text.trim()),
      };
      if (line.unitId != null) item['unit_id'] = line.unitId;
      if (_isIncoming) {
        item['batch_number'] = line.batchNumberController.text.trim();
        if (line.expiredDate != null) {
          item['expired_date'] = logisticDateKey(line.expiredDate!);
        }
      }
      return item;
    }).toList();

    final Map<String, dynamic> payload = _isIncoming
        ? <String, dynamic>{
            'date': logisticDateKey(_date),
            'source_id': _sourceId,
            'storage_id': _storageId,
            'desc': _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
            'items': itemPayload,
          }
        : <String, dynamic>{
            'date': logisticDateKey(_date),
            'incident_reports_id': _incidentId,
            'recipient': _recipientController.text.trim(),
            'desc': _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
            'items': itemPayload,
          };

    try {
      final response = _isIncoming
          ? await _incomingController.service.create(payload)
          : await _outgoingController.service.create(payload);
      if (response['success'] == false) {
        throw Exception(
          response['message']?.toString() ?? 'Transaksi gagal disimpan.',
        );
      }

      if (_isIncoming) {
        await _incomingController.refreshData();
      } else {
        await _outgoingController.refreshData();
      }
      await _stockController.refreshData();

      final raw = response['data'];
      final data = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      final number =
          (_isIncoming
                  ? (data['rec_number'] ?? data['number'] ?? data['id'])
                  : (data['expen_number'] ?? data['number'] ?? data['id']))
              ?.toString() ??
          'Tersimpan';

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              LogisticSuccessScreen(number: number, type: widget.type),
        ),
      );
    } on DioException catch (e) {
      debugPrint('========== ERROR TRANSAKSI ==========');
      debugPrint('STATUS CODE: ${e.response?.statusCode}');
      debugPrint('RESPONSE DATA: ${e.response?.data}');
      debugPrint('REQUEST DATA: ${e.requestOptions.data}');
      debugPrint('=====================================');

      if (!mounted) return;

      final responseData = e.response?.data;
      String message = 'Transaksi gagal disimpan.';

      if (responseData is Map) {
        final errors = responseData['errors'];

        if (errors is Map) {
          message = errors.entries
              .map((entry) {
                final value = entry.value;
                return '${entry.key}: ${value is List ? value.join(', ') : value}';
              })
              .join('\n');
        } else {
          message = responseData['message']?.toString() ?? message;
        }
      }

      setState(() {
        _error = message;
      });
    } catch (e) {
      debugPrint('ERROR TRANSAKSI: $e');

      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activeItems = _itemController.items.toList();
      return Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: _isIncoming ? 'Catat Penerimaan' : 'Catat Pengeluaran',
          subtitle: _isIncoming
              ? 'Input sesuai data penerimaan logistik'
              : 'Input sesuai data penyaluran logistik',
        ),
        body: LogisticBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) _errorBox(_error!),
              if (_isLoadingMaster)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: logisticNavy,
                ),
              const LogisticSectionTitle('1 · Informasi transaksi'),
              _FormField(
                label: _isIncoming
                    ? 'Tanggal penerimaan'
                    : 'Tanggal pengeluaran',
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                suffix: const Icon(
                  Icons.calendar_month_outlined,
                  size: 17,
                  color: logisticMute,
                ),
              ),
              const SizedBox(height: 13),
              if (_isIncoming) ...[
                _masterDropdown(
                  label: 'Sumber barang',
                  hint: 'Pilih sumber barang',
                  rows: _sources,
                  value: _sourceId,
                  onChanged: (v) => setState(() => _sourceId = v),
                ),
                const SizedBox(height: 13),
                _masterDropdown(
                  label: 'Lokasi penyimpanan',
                  hint: 'Pilih gudang dan rak',
                  rows: _storages,
                  value: _storageId,
                  itemBuilder: _storageOption,
                  onChanged: (v) {
                    setState(() {
                      _storageId = v;
                      _error = null;
                    });
                  },
                ),
              ] else ...[
                _masterDropdown(
                  label: 'Laporan insiden',
                  hint: 'Pilih laporan insiden',
                  rows: _incidentReports,
                  value: _incidentId,
                  labelBuilder: _incidentLabel,
                  onChanged: (v) => setState(() => _incidentId = v),
                ),
                const SizedBox(height: 13),
                _FormField(
                  label: 'Penerima',
                  controller: _recipientController,
                  hint: 'Masukkan nama penerima',
                  requiredField: true,
                ),
              ],
              const SizedBox(height: 13),
              _FormField(
                label: 'Keterangan (opsional)',
                controller: _descriptionController,
                hint: 'Keterangan transaksi',
                maxLines: 3,
              ),
              LogisticSectionTitle(
                '2 · Daftar item ${_isIncoming ? 'diterima' : 'dikeluarkan'} (${_lines.length})',
              ),
              if (_itemController.isLoading.value && activeItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(color: logisticNavy),
                  ),
                )
              else if (_itemController.errorMessage.value.isNotEmpty &&
                  activeItems.isEmpty)
                LogisticCard(
                  child: Column(
                    children: [
                      Text(
                        _itemController.errorMessage.value,
                        style: const TextStyle(
                          color: logisticBad,
                          fontSize: 11,
                        ),
                      ),
                      TextButton(
                        onPressed: _itemController.refreshData,
                        child: const Text('Muat ulang daftar barang'),
                      ),
                    ],
                  ),
                )
              else
                for (var i = 0; i < _lines.length; i++)
                  _buildLineCard(_lines[i], i, activeItems),
              const SizedBox(height: 8),
              LogisticPrimaryButton(
                label: 'Tambah Item',
                outline: true,
                icon: Icons.add_rounded,
                onPressed: _addLine,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: logisticLine)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: LogisticPrimaryButton(
                    label: 'Batal',
                    outline: true,
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.maybePop(context),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  flex: 2,
                  child: LogisticPrimaryButton(
                    label: _isSubmitting ? 'Menyimpan...' : 'Simpan Transaksi',
                    icon: Icons.cloud_upload_outlined,
                    onPressed: _isSubmitting ? null : _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _errorBox(String message) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: logisticBad50,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Text(
      message,
      style: const TextStyle(
        color: logisticBad,
        fontWeight: FontWeight.w800,
        fontSize: 11,
      ),
    ),
  );
  Widget _storageOption(Map<String, dynamic> row) {
    final name = (row['name'] ?? 'Gudang').toString();
    final position = (row['position'] ?? 'Rak belum ditentukan').toString();

    return Row(
      children: [
        const Icon(Icons.warehouse_outlined, size: 19, color: logisticNavy),
        const SizedBox(width: 10),

        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: logisticNavy,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: logisticNavy.withOpacity(0.07),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            position,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: logisticNavy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _masterDropdown({
    required String label,
    required String hint,
    required List<Map<String, dynamic>> rows,
    required int? value,
    required ValueChanged<int?> onChanged,
    String Function(Map<String, dynamic>)? labelBuilder,
    Widget Function(Map<String, dynamic>)? itemBuilder,
  }) {
    final validValue = rows.any((r) => _readInt(r['id']) == value)
        ? value
        : null;

    return DropdownButtonFormField<int>(
      value: validValue,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: logisticMute),
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
      decoration: _inputDecoration(label),
      hint: Text(
        hint,
        style: const TextStyle(fontSize: 13, color: logisticMute),
      ),
      items: rows
          .map((row) {
            final id = _readInt(row['id']);

            if (id == null) return null;

            return DropdownMenuItem<int>(
              value: id,
              child:
                  itemBuilder?.call(row) ??
                  Text(
                    labelBuilder?.call(row) ?? _masterLabel(row),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: logisticNavy),
                  ),
            );
          })
          .whereType<DropdownMenuItem<int>>()
          .toList(),
      onChanged: _isLoadingMaster ? null : onChanged,
    );
  }

  Widget _buildLineCard(
    _TransactionLineState line,
    int index,
    List<LogisticItemApi> items,
  ) {
    final selectedItem = items.firstWhereOrNull(
      (item) => item.id == line.itemId,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LogisticCard(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'ITEM ${index + 1}',
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: .7,
                      color: logisticMute,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (_lines.length > 1)
                  IconButton(
                    onPressed: () => _removeLine(line),
                    constraints: const BoxConstraints.tightFor(
                      width: 30,
                      height: 30,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: 'Hapus item',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: logisticBad,
                      size: 19,
                    ),
                  ),
              ],
            ),
            DropdownButtonFormField<int>(
              value: items.any((item) => item.id == line.itemId)
                  ? line.itemId
                  : null,
              isExpanded: true,
              decoration: _inputDecoration('Barang'),
              hint: const Text('Pilih barang'),
              items: items
                  .map(
                    (item) => DropdownMenuItem<int>(
                      value: item.id,
                      child: Text(
                        '${item.name} (${item.itemCode})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => _selectItem(line, value),
            ),
            if (selectedItem != null) ...[
              const SizedBox(height: 10),
              Text(
                'Kategori: ${selectedItem.categoryName}',
                style: const TextStyle(color: logisticMute, fontSize: 10),
              ),
              const SizedBox(height: 10),
              _FormField(
                label: 'Jumlah',
                controller: line.qtyController,
                hint: '1',
                keyboardType: TextInputType.number,
                requiredField: true,
              ),
              const SizedBox(height: 10),
              _unitDropdown(line),
              if (_isIncoming) ...[
                const SizedBox(height: 12),
                _FormField(
                  label: 'Nomor batch',
                  controller: line.batchNumberController,
                  hint: 'Masukkan nomor batch',
                  requiredField: true,
                ),
                const SizedBox(height: 12),
                _FormField(
                  label: 'Tanggal kedaluwarsa (opsional)',
                  controller: line.expiredDateController,
                  hint: 'Pilih tanggal',
                  readOnly: true,
                  onTap: () => _pickExpiry(line),
                  suffix: const Icon(
                    Icons.event_outlined,
                    size: 17,
                    color: logisticMute,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _unitDropdown(_TransactionLineState line) {
    final validValue = _units.any((u) => _readInt(u['id']) == line.unitId)
        ? line.unitId
        : null;
    return DropdownButtonFormField<int>(
      value: validValue,
      isExpanded: true,
      decoration: _inputDecoration('Satuan'),
      hint: const Text('Pilih satuan'),
      items: _units
          .map((unit) {
            final id = _readInt(unit['id']);
            if (id == null) return null;
            return DropdownMenuItem<int>(
              value: id,
              child: Text(_masterLabel(unit)),
            );
          })
          .whereType<DropdownMenuItem<int>>()
          .toList(),
      onChanged: (value) => setState(() => line.unitId = value),
    );
  }

  Future<void> _pickExpiry(_TransactionLineState line) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: line.expiredDate ?? _date,
      firstDate: _date,
      lastDate: DateTime(2045),
      helpText: 'Tanggal kedaluwarsa',
    );
    if (picked == null || !mounted) return;
    setState(() {
      line.expiredDate = picked;
      line.expiredDateController.text = logisticDate(picked);
    });
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: logisticMute, fontSize: 11),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: logisticLine),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: logisticLine),
    ),
  );
}

class _TransactionLineState {
  int? itemId;
  int? unitId;
  DateTime? expiredDate;
  final TextEditingController qtyController = TextEditingController(text: '1');
  final TextEditingController batchNumberController = TextEditingController();
  final TextEditingController expiredDateController = TextEditingController();

  _TransactionLineState({this.itemId});

  void dispose() {
    qtyController.dispose();
    batchNumberController.dispose();
    expiredDateController.dispose();
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool requiredField;
  final int maxLines;
  final VoidCallback? onTap;
  final Widget? suffix;

  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.readOnly = false,
    this.requiredField = false,
    this.maxLines = 1,
    this.onTap,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: readOnly,
    keyboardType: keyboardType,
    maxLines: maxLines,
    onTap: onTap,
    decoration: InputDecoration(
      labelText: requiredField ? '$label *' : label,
      hintText: hint,
      labelStyle: const TextStyle(color: logisticMute, fontSize: 11),
      hintStyle: const TextStyle(color: logisticMute, fontSize: 10),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: logisticLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: logisticLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: logisticNavy),
      ),
    ),
  );
}
