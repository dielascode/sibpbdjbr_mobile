import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';
import 'logistic_transactions_screen.dart';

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
  late DateTime _date;
  late String _number;
  String _warehouse = 'G1';
  String _officer = 'Dewi Lestari';
  String _source = '';
  String _sourceName = '';
  String _physicalReceiver = '';
  String _recipient = '';
  String _organization = '';
  String _purpose = '';
  String _location = '';
  String _handedOverBy = '';
  String _documentNumber = '';
  String _note = '';
  late final TextEditingController _numberController;
  late final TextEditingController _dateController;
  final TextEditingController _sourceNameController = TextEditingController();
  final TextEditingController _physicalReceiverController =
      TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _handedOverByController = TextEditingController();
  final TextEditingController _documentNumberController =
      TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final List<_LineFormState> _lines = <_LineFormState>[];
  bool _dirty = false;
  String? _error;

  bool get _isIncoming => widget.type == 'in';

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
    _number = LogisticStore.instance.nextTransactionNumber(widget.type, _date);
    _numberController = TextEditingController(text: _number);
    _dateController = TextEditingController(text: logisticDateLong(_date));
    _lines.add(_LineFormState(itemId: widget.initialItemId ?? ''));
    final item = widget.initialItemId == null
        ? null
        : LogisticStore.instance.itemById(widget.initialItemId!);
    if (item != null) _lines.first.unit = item.unit;
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    _numberController.dispose();
    _dateController.dispose();
    _sourceNameController.dispose();
    _physicalReceiverController.dispose();
    _recipientController.dispose();
    _organizationController.dispose();
    _purposeController.dispose();
    _locationController.dispose();
    _handedOverByController.dispose();
    _documentNumberController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _openDatePicker() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: _isIncoming ? 'Tanggal penerimaan' : 'Tanggal pengeluaran',
    );
    if (picked != null && mounted)
      setState(() {
        _date = picked;
        _dateController.text = logisticDateLong(_date);
        _number = LogisticStore.instance.nextTransactionNumber(
          widget.type,
          _date,
        );
        _numberController.text = _number;
        _dirty = true;
      });
  }

  void _markDirty() {
    _dirty = true;
    if (_error != null) setState(() => _error = null);
  }

  void _pickItem(_LineFormState line, String? id) {
    final item = id == null ? null : LogisticStore.instance.itemById(id);
    setState(() {
      line.itemId = id ?? '';
      line.unit = item?.unit ?? '';
      line.batchId = '';
      _markDirty();
    });
  }

  void _addLine() => setState(() {
    _lines.add(_LineFormState());
    _markDirty();
  });
  void _removeLine(_LineFormState line) => setState(() {
    if (_lines.length > 1) {
      _lines.remove(line);
      line.dispose();
      _markDirty();
    }
  });

  bool _validateBeforeReview() {
    if (_number.trim().isEmpty)
      return _showError('Nomor transaksi wajib diisi.');
    if (widget.type == 'in' && _source.isEmpty)
      return _showError('Pilih sumber bantuan.');
    if (widget.type == 'in' &&
        _source == 'Lainnya' &&
        _sourceNameController.text.trim().isEmpty)
      return _showError('Nama sumber bantuan wajib diisi.');
    if (!_isIncoming && _recipientController.text.trim().isEmpty)
      return _showError('Nama penerima wajib diisi.');
    if (!_isIncoming && _organizationController.text.trim().isEmpty)
      return _showError('Instansi atau posko penerima wajib diisi.');
    if (_lines.isEmpty) return _showError('Tambahkan minimal satu barang.');
    for (final line in _lines) {
      final item = LogisticStore.instance.itemById(line.itemId);
      if (item == null) return _showError('Pilih barang di setiap baris.');
      final quantity = int.tryParse(line.quantity.text.trim());
      if (quantity == null || quantity <= 0)
        return _showError('Jumlah barang harus bilangan bulat lebih dari 0.');
      if (item.factorFor(line.unit) == null)
        return _showError(
          'Satuan untuk ${item.name} belum memiliki konversi yang valid.',
        );
      if (_isIncoming && item.hasExpiry && line.batchCode.text.trim().isEmpty)
        return _showError('Nomor batch wajib diisi untuk ${item.name}.');
      if (_isIncoming && item.hasExpiry && line.expiry.isEmpty)
        return _showError(
          'Tanggal kedaluwarsa wajib diisi untuk ${item.name}.',
        );
    }
    return true;
  }

  bool _showError(String value) {
    setState(() => _error = value);
    return false;
  }

  Future<void> _reviewAndSave() async {
    if (!_validateBeforeReview()) return;
    final store = LogisticStore.instance;
    final linesText = _lines
        .map((line) {
          final item = store.itemById(line.itemId)!;
          return '${line.quantity.text.trim()} ${line.unit} · ${item.name}';
        })
        .join('\n');
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              _isIncoming ? 'Ringkasan Penerimaan' : 'Ringkasan Pengeluaran',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: logisticNavy,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _DialogInfo(label: 'Nomor transaksi', value: _number),
                  _DialogInfo(label: 'Tanggal', value: logisticDateLong(_date)),
                  _DialogInfo(
                    label: 'Gudang',
                    value: logisticWarehouseName(_warehouse),
                  ),
                  _DialogInfo(
                    label: _isIncoming ? 'Sumber bantuan' : 'Penerima',
                    value: _isIncoming
                        ? (_source == 'Lainnya'
                              ? _sourceNameController.text
                              : _source)
                        : _recipientController.text,
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Daftar barang',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: logisticNavy,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    linesText,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.6,
                      color: logisticInk,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isIncoming
                        ? 'Stok gudang akan bertambah setelah disimpan.'
                        : 'Stok akan dikurangi setelah validasi stok berhasil.',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: logisticMute,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Ubah'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: logisticNavy,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Konfirmasi & simpan'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;
    final drafts = _lines
        .map(
          (line) => LogisticLineDraft(
            itemId: line.itemId,
            quantity: line.quantity.text.trim(),
            unit: line.unit,
            batchCode: line.batchCode.text.trim(),
            expiry: line.expiry,
            note: line.note.text.trim(),
            batchId: line.batchId,
          ),
        )
        .toList();
    final String? error;
    if (_isIncoming) {
      error = store.addIncoming(
        number: _numberController.text.trim(),
        date: _date,
        warehouseId: _warehouse,
        officer: _officer,
        source: _source,
        sourceName: _sourceNameController.text,
        physicalReceiver: _physicalReceiverController.text,
        documentNumber: _documentNumberController.text,
        note: _noteController.text,
        lines: drafts,
      );
    } else {
      error = store.addOutgoing(
        number: _numberController.text.trim(),
        date: _date,
        warehouseId: _warehouse,
        officer: _officer,
        purpose: _purposeController.text,
        location: _locationController.text,
        recipient: _recipientController.text,
        organization: _organizationController.text,
        handedOverBy: _handedOverByController.text,
        documentNumber: _documentNumberController.text,
        note: _noteController.text,
        lines: drafts,
      );
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            LogisticSuccessScreen(number: _numberController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = LogisticStore.instance;
    final activeItems = store.items.where((i) => i.active).toList();
    return WillPopScope(
      onWillPop: () async {
        if (!_dirty) return true;
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Batalkan pencatatan?'),
                content: const Text(
                  'Isian belum disimpan dan stok tidak berubah.',
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Lanjut mengisi'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: logisticBad,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Ya, batalkan'),
                  ),
                ],
              ),
            ) ??
            false;
      },
      child: Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: _isIncoming ? 'Catat Penerimaan' : 'Catat Pengeluaran',
          subtitle: _isIncoming
              ? 'Barang yang benar-benar diterima gudang'
              : 'Barang yang benar-benar disalurkan',
        ),
        body: LogisticBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: logisticBad50,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: logisticBad,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              const LogisticSectionTitle('1 · Informasi transaksi'),
              LogisticTextField(
                label: 'Nomor transaksi',
                controller: _numberController,
                requiredField: true,
                onChanged: (v) {
                  _number = v;
                  _markDirty();
                },
                suffix: const Icon(
                  Icons.tag_rounded,
                  size: 17,
                  color: logisticMute,
                ),
              ),
              const SizedBox(height: 13),
              LogisticTextField(
                label: _isIncoming
                    ? 'Tanggal penerimaan'
                    : 'Tanggal pengeluaran',
                controller: _dateController,
                readOnly: true,
                onTap: _openDatePicker,
                requiredField: true,
                suffix: const Icon(
                  Icons.calendar_month_outlined,
                  size: 17,
                  color: logisticMute,
                ),
              ),
              const SizedBox(height: 13),
              LogisticDropdown<String>(
                label: _isIncoming ? 'Sumber bantuan' : 'Gudang asal',
                requiredField: true,
                value: _isIncoming
                    ? (_source.isEmpty ? null : _source)
                    : _warehouse,
                items: _isIncoming
                    ? logisticSources
                          .map(
                            (s) => DropdownMenuItem<String>(
                              value: s,
                              child: Text(s),
                            ),
                          )
                          .toList()
                    : logisticWarehouses.entries
                          .map(
                            (e) => DropdownMenuItem<String>(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                onChanged: (v) => setState(() {
                  if (_isIncoming) {
                    _source = v ?? '';
                  } else {
                    _warehouse = v ?? 'G1';
                    for (final line in _lines) {
                      line.batchId = '';
                    }
                  }
                  _markDirty();
                }),
              ),
              if (_isIncoming && _source == 'Lainnya') ...<Widget>[
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Nama sumber bantuan',
                  controller: _sourceNameController,
                  hint: 'mis. Donasi perusahaan / lembaga',
                  requiredField: true,
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
              ],
              if (!_isIncoming) ...<Widget>[
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Tujuan / kegiatan penyaluran',
                  controller: _purposeController,
                  hint: 'mis. Dukungan pengungsi banjir Kec. Panti',
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Lokasi penyaluran',
                  controller: _locationController,
                  hint: 'Desa / kecamatan / lokasi posko',
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Nama penerima',
                  controller: _recipientController,
                  hint: 'Nama petugas atau koordinator penerima',
                  requiredField: true,
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Instansi / posko penerima',
                  controller: _organizationController,
                  hint: 'mis. Posko Kecamatan Panti',
                  requiredField: true,
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Petugas serah terima (opsional)',
                  controller: _handedOverByController,
                  hint: 'Nama petugas penyerah',
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
              ],
              const SizedBox(height: 13),
              LogisticDropdown<String>(
                label: 'Petugas pencatat',
                requiredField: true,
                value: _officer,
                items: logisticOfficers
                    .map(
                      (o) => DropdownMenuItem<String>(value: o, child: Text(o)),
                    )
                    .toList(),
                onChanged: (v) => setState(() {
                  _officer = v ?? logisticOfficers.first;
                  _markDirty();
                }),
              ),
              if (_isIncoming) ...<Widget>[
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Petugas penerima fisik (opsional)',
                  controller: _physicalReceiverController,
                  hint: 'Kosongkan bila sama dengan pencatat',
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
              ],
              const SizedBox(height: 13),
              LogisticTextField(
                label: 'No. bukti / dokumen',
                controller: _documentNumberController,
                hint: 'Nomor berita acara / BAST (opsional)',
                onTap: _markDirty,
                onChanged: (_) => _markDirty(),
              ),
              const SizedBox(height: 13),
              LogisticTextField(
                label: 'Keterangan',
                controller: _noteController,
                hint: 'Catatan transaksi (opsional)',
                maxLines: 2,
                onTap: _markDirty,
                onChanged: (_) => _markDirty(),
              ),
              LogisticSectionTitle(
                '2 · Daftar item ${_isIncoming ? 'diterima' : 'dikeluarkan'} (${_lines.length})',
              ),
              for (int index = 0; index < _lines.length; index++)
                _buildLineCard(_lines[index], index, activeItems, store),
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
              children: <Widget>[
                Expanded(
                  child: LogisticPrimaryButton(
                    label: 'Batal',
                    outline: true,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  flex: 2,
                  child: LogisticPrimaryButton(
                    label: 'Tinjau Ringkasan',
                    icon: Icons.fact_check_outlined,
                    onPressed: _reviewAndSave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLineCard(
    _LineFormState line,
    int index,
    List<LogisticItem> items,
    LogisticStore store,
  ) {
    final selectedItem = store.itemById(line.itemId);
    final availableBatches = selectedItem == null
        ? <LogisticBatch>[]
        : store
              .batchesForItem(
                selectedItem.id,
                warehouseId: _warehouse,
                includeEmpty: false,
              )
              .where((b) => !b.isExpiredAt(_date))
              .toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LogisticCard(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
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
            LogisticDropdown<String>(
              label: 'Nama barang',
              requiredField: true,
              value: items.any((it) => it.id == line.itemId)
                  ? line.itemId
                  : null,
              items: items
                  .map(
                    (it) => DropdownMenuItem<String>(
                      value: it.id,
                      child: Text(
                        '${it.name} (${it.code})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => _pickItem(line, v),
            ),
            if (selectedItem != null) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 3,
                    child: LogisticTextField(
                      label: 'Jumlah',
                      controller: line.quantity,
                      hint: '0',
                      keyboardType: TextInputType.number,
                      requiredField: true,
                      onTap: _markDirty,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    flex: 2,
                    child: LogisticDropdown<String>(
                      label: 'Satuan',
                      requiredField: true,
                      value: selectedItem.transactionUnits.contains(line.unit)
                          ? line.unit
                          : selectedItem.unit,
                      items: selectedItem.transactionUnits
                          .map(
                            (u) => DropdownMenuItem<String>(
                              value: u,
                              child: Text(u),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() {
                        line.unit = v ?? selectedItem.unit;
                        _markDirty();
                      }),
                    ),
                  ),
                ],
              ),
              if (selectedItem.altUnit != null &&
                  selectedItem.conversion == null)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    'Konversi ${selectedItem.altUnit} → ${selectedItem.unit} belum diatur. Hanya satuan utama yang bisa digunakan.',
                    style: const TextStyle(color: logisticWarn, fontSize: 9.5),
                  ),
                ),
              if (_isIncoming && selectedItem.hasExpiry) ...<Widget>[
                const SizedBox(height: 12),
                LogisticTextField(
                  label: 'Nomor batch / lot',
                  controller: line.batchCode,
                  hint: 'mis. AM-1028',
                  requiredField: true,
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: 12),
                LogisticTextField(
                  label: 'Tanggal kedaluwarsa',
                  controller: TextEditingController(
                    text: line.expiry.isEmpty
                        ? ''
                        : logisticDate(logisticParseDate(line.expiry)!),
                  ),
                  hint: 'Pilih tanggal',
                  readOnly: true,
                  onTap: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: _date,
                      lastDate: DateTime(2040),
                      helpText: 'Tanggal kedaluwarsa',
                    );
                    if (selected != null && mounted)
                      setState(() {
                        line.expiry = logisticDateKey(selected);
                        _markDirty();
                      });
                  },
                  suffix: const Icon(
                    Icons.event_outlined,
                    size: 17,
                    color: logisticMute,
                  ),
                  requiredField: true,
                ),
              ] else if (_isIncoming) ...<Widget>[
                const SizedBox(height: 12),
                LogisticTextField(
                  label: 'No. lot (opsional)',
                  controller: line.batchCode,
                  hint: 'Kode lot bila tersedia',
                  onTap: _markDirty,
                  onChanged: (_) => _markDirty(),
                ),
              ],
              if (!_isIncoming && availableBatches.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                LogisticDropdown<String>(
                  label: 'Batch (opsional)',
                  value: line.batchId,
                  items: <DropdownMenuItem<String>>[
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('Otomatis — batch exp. terdekat'),
                    ),
                    ...availableBatches.map(
                      (b) => DropdownMenuItem<String>(
                        value: b.id,
                        child: Text(
                          '${b.batchCode} · sisa ${logisticNumber(b.remainingQty)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() {
                    line.batchId = v ?? '';
                    _markDirty();
                  }),
                ),
              ],
              const SizedBox(height: 12),
              LogisticTextField(
                label: 'Keterangan item (opsional)',
                controller: line.note,
                hint: 'Catatan barang',
                onTap: _markDirty,
                onChanged: (_) => _markDirty(),
              ),
              if (!_isIncoming) ...<Widget>[
                const SizedBox(height: 9),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: logisticNavy50,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    'Stok layak pakai di ${logisticWarehouseName(_warehouse)}: ${logisticNumber(store.usableQuantity(selectedItem.id, _warehouse, asOf: _date))} ${selectedItem.unit}. Batch kedaluwarsa tidak dapat dikeluarkan.',
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: logisticNavy,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _LineFormState {
  String itemId;
  String unit;
  String expiry = '';
  String batchId = '';
  final TextEditingController quantity = TextEditingController();
  final TextEditingController batchCode = TextEditingController();
  final TextEditingController note = TextEditingController();
  _LineFormState({this.itemId = '', this.unit = ''});
  void dispose() {
    quantity.dispose();
    batchCode.dispose();
    note.dispose();
  }
}

class _DialogInfo extends StatelessWidget {
  final String label;
  final String value;
  const _DialogInfo({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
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
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 10.5,
              color: logisticInk,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
