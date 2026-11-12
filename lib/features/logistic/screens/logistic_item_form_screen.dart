import 'package:flutter/material.dart';

import '../models/logistic_models.dart';
import '../services/logistic_store.dart';
import '../widgets/logistic_widgets.dart';

class LogisticItemFormScreen extends StatefulWidget {
  final String? itemId;
  const LogisticItemFormScreen({super.key, this.itemId});

  @override
  State<LogisticItemFormScreen> createState() => _LogisticItemFormScreenState();
}

class _LogisticItemFormScreenState extends State<LogisticItemFormScreen> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _description = TextEditingController();
  final _conversion = TextEditingController();
  final _minimum = TextEditingController();
  String _category = '';
  String _unit = '';
  String _altUnit = '';
  bool _hasExpiry = false;
  bool _active = true;
  bool _loaded = false;
  bool _dirty = false;
  bool _hasHistory = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final store = LogisticStore.instance;
    final existing = widget.itemId == null
        ? null
        : store.itemById(widget.itemId!);
    if (existing != null) {
      _name.text = existing.name;
      _code.text = existing.code;
      _description.text = existing.description;
      _conversion.text = existing.conversion?.toString() ?? '';
      _minimum.text = existing.minimum.toString();
      _category = existing.category;
      _unit = existing.unit;
      _altUnit = existing.altUnit ?? '';
      _hasExpiry = existing.hasExpiry;
      _active = existing.active;
      _hasHistory = store.transactions.any(
        (tx) => tx.lines.any((line) => line.itemId == existing.id),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _description.dispose();
    _conversion.dispose();
    _minimum.dispose();
    super.dispose();
  }

  void _changed() => _dirty = true;
  void _textChanged(String _) {
    setState(() {
      _dirty = true;
      _error = null;
    });
  }

  Future<void> _save() async {
    final store = LogisticStore.instance;
    final name = _name.text.trim();
    final code = _code.text.trim().toUpperCase();
    final min = int.tryParse(_minimum.text.trim());
    final conv = _conversion.text.trim().isEmpty
        ? null
        : int.tryParse(_conversion.text.trim());
    String? error;
    if (name.isEmpty)
      error = 'Nama barang wajib diisi.';
    else if (code.isEmpty)
      error = 'Kode barang wajib diisi.';
    else if (store.items.any(
      (it) =>
          it.id != widget.itemId && it.code.toLowerCase() == code.toLowerCase(),
    ))
      error = 'Kode barang sudah dipakai barang lain.';
    else if (_category.isEmpty)
      error = 'Pilih kategori barang.';
    else if (_unit.isEmpty)
      error = 'Pilih satuan utama.';
    else if (_altUnit.isNotEmpty && _altUnit == _unit)
      error = 'Satuan kemasan harus berbeda dari satuan utama.';
    else if (_conversion.text.trim().isNotEmpty &&
        (_altUnit.isEmpty || conv == null || conv <= 0))
      error = 'Konversi harus bilangan bulat lebih dari 0 dan satuan kemasan harus dipilih.';
    else if (min == null || min < 0)
      error = 'Batas minimum harus bilangan bulat 0 atau lebih.';
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final id = widget.itemId ?? 'i${DateTime.now().microsecondsSinceEpoch}';
    final item = LogisticItem(
      id: id,
      code: code,
      name: name,
      category: _category,
      description: _description.text.trim(),
      unit: _unit,
      altUnit: _altUnit.isEmpty ? null : _altUnit,
      conversion: _altUnit.isEmpty ? null : conv,
      minimum: min!,
      hasExpiry: _hasExpiry,
      active: _active,
    );
    store.saveItem(item);
    if (!mounted) return;
    logisticMessage(
      context,
      widget.itemId == null
          ? 'Barang baru berhasil ditambahkan.'
          : 'Data barang berhasil diperbarui.',
    );
    Navigator.pop(context);
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Batalkan perubahan?'),
            content: const Text('Perubahan belum disimpan.'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Lanjut mengisi'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: logisticBad,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Batalkan'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final store = LogisticStore.instance;
    return WillPopScope(
      onWillPop: _confirmLeave,
      child: Scaffold(
        backgroundColor: logisticBg,
        appBar: LogisticAppBar(
          title: widget.itemId == null ? 'Tambah Barang' : 'Edit Barang',
          subtitle: 'Identitas barang — bukan transaksi',
        ),
        body: LogisticBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (_error != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: logisticBad50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: logisticBad,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              const LogisticSectionTitle('Identitas'),
              LogisticTextField(
                label: 'Nama barang',
                controller: _name,
                hint: 'mis. Air mineral 600 ml',
                requiredField: true,
                onTap: _changed,
                onChanged: _textChanged,
              ),
              const SizedBox(height: 13),
              LogisticTextField(
                label: 'Kode barang',
                controller: _code,
                hint: 'mis. LOG-016',
                requiredField: true,
                onTap: _changed,
                onChanged: _textChanged,
              ),
              const SizedBox(height: 13),
              LogisticDropdown<String>(
                label: 'Kategori',
                requiredField: true,
                value: logisticCategories.contains(_category)
                    ? _category
                    : null,
                items: logisticCategories
                    .map(
                      (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
                    )
                    .toList(),
                onChanged: (v) => setState(() {
                  _category = v ?? '';
                  _changed();
                }),
              ),
              const SizedBox(height: 13),
              LogisticTextField(
                label: 'Deskripsi / spesifikasi',
                controller: _description,
                hint: 'Isi, ukuran, atau spesifikasi barang',
                maxLines: 3,
                onTap: _changed,
                onChanged: _textChanged,
              ),
              const LogisticSectionTitle('Satuan & konversi'),
              LogisticDropdown<String>(
                label: 'Satuan utama',
                requiredField: true,
                value: logisticUnits.contains(_unit) ? _unit : null,
                items: logisticUnits
                    .map(
                      (u) => DropdownMenuItem<String>(value: u, child: Text(u)),
                    )
                    .toList(),
                enabled: !_hasHistory,
                onChanged: (v) => setState(() {
                  _unit = v ?? '';
                  if (_altUnit == _unit) _altUnit = '';
                  _changed();
                }),
              ),
              if (_hasHistory)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    'Satuan utama dikunci karena barang telah memiliki transaksi.',
                    style: TextStyle(fontSize: 9.5, color: logisticWarn),
                  ),
                ),
              const SizedBox(height: 13),
              LogisticDropdown<String>(
                label: 'Satuan kemasan alternatif',
                value: _altUnit,
                items: <DropdownMenuItem<String>>[
                  const DropdownMenuItem<String>(
                    value: '',
                    child: Text('Tidak ada'),
                  ),
                  ...logisticUnits
                      .where((u) => u != _unit)
                      .map(
                        (u) =>
                            DropdownMenuItem<String>(value: u, child: Text(u)),
                      ),
                ],
                onChanged: (v) => setState(() {
                  _altUnit = v ?? '';
                  if (_altUnit.isEmpty) _conversion.clear();
                  _changed();
                }),
              ),
              if (_altUnit.isNotEmpty) ...<Widget>[
                const SizedBox(height: 13),
                LogisticTextField(
                  label: 'Konversi (jumlah satuan utama dalam 1 kemasan)',
                  controller: _conversion,
                  hint: 'mis. 50',
                  keyboardType: TextInputType.number,
                  onTap: _changed,
                  onChanged: _textChanged,
                ),
                const SizedBox(height: 5),
                Text(
                  _conversion.text.trim().isEmpty
                      ? 'Konversi belum diketahui. Satuan kemasan tidak dapat dipakai pada transaksi.'
                      : '1 $_altUnit = ${_conversion.text} $_unit',
                  style: const TextStyle(
                    color: logisticWarn,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const LogisticSectionTitle('Stok & status'),
              LogisticTextField(
                label:
                    'Batas minimum stok per gudang (${_unit.isEmpty ? 'satuan' : _unit})',
                controller: _minimum,
                hint: '0',
                keyboardType: TextInputType.number,
                requiredField: true,
                onTap: _changed,
                onChanged: _textChanged,
              ),
              const SizedBox(height: 7),
              const Text(
                'Stok menipis bila jumlah layak pakai kurang dari atau sama dengan batas ini.',
                style: TextStyle(
                  color: logisticMute,
                  fontSize: 9.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              LogisticCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: logisticNavy,
                      title: const Text(
                        'Lacak kedaluwarsa per batch',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: logisticNavy,
                        ),
                      ),
                      subtitle: const Text(
                        'Gunakan untuk barang yang memiliki tanggal kedaluwarsa.',
                        style: TextStyle(fontSize: 9.5, color: logisticMute),
                      ),
                      value: _hasExpiry,
                      onChanged: (v) => setState(() {
                        _hasExpiry = v;
                        _changed();
                      }),
                    ),
                    const Divider(height: 1, color: logisticLine),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: logisticNavy,
                      title: const Text(
                        'Barang aktif',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: logisticNavy,
                        ),
                      ),
                      subtitle: const Text(
                        'Barang nonaktif tidak dapat dipakai dalam transaksi baru.',
                        style: TextStyle(fontSize: 9.5, color: logisticMute),
                      ),
                      value: _active,
                      onChanged: (v) => setState(() {
                        _active = v;
                        _changed();
                      }),
                    ),
                  ],
                ),
              ),
              if (widget.itemId != null &&
                  store.itemById(widget.itemId!) != null)
                const Padding(
                  padding: EdgeInsets.only(top: 13),
                  child: Text(
                    'Perhatian: perubahan identitas tidak mengubah transaksi historis yang sudah dicatat.',
                    style: TextStyle(
                      color: logisticMute,
                      fontSize: 9.5,
                      height: 1.4,
                    ),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.all(13),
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
                    onPressed: () async {
                      if (await _confirmLeave() && context.mounted)
                        Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: LogisticPrimaryButton(
                    label: 'Simpan Barang',
                    icon: Icons.save_outlined,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
