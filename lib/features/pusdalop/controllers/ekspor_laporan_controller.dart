import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/pusdalop_service.dart';
import '../widgets/pusdalop_ui.dart';

enum FormatEkspor { pdf, excel }

class EksporLaporanController extends GetxController {
  static const semuaJenis = 'Semua jenis bencana';
  static const semuaKecamatan = 'Semua kecamatan';
  static const semuaStatus = 'Semua status';

  static const daftarJenis = [
    semuaJenis,
    'Banjir',
    'Tanah longsor',
    'Angin kencang',
    'Kebakaran',
    'Gempa bumi',
  ];
  static const daftarKecamatan = [
    semuaKecamatan,
    'Ajung',
    'Ambulu',
    'Arjasa',
    'Balung',
    'Kaliwates',
    'Patrang',
    'Sumberbaru',
    'Sumbersari',
    'Tanggul',
    'Wuluhan',
  ];
  static const daftarStatus = [
    semuaStatus,
    'Laporan dibuat',
    'Laporan terverifikasi',
    'Tim ditugaskan',
    'Menuju lokasi',
    'Dalam penanganan',
    'Selesai',
  ];

  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const _bulanPendek = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  final PusdalopService _service = PusdalopService();

  static DateTimeRange _bulanIni() {
    final n = DateTime.now();
    return DateTimeRange(
      start: DateTime(n.year, n.month, 1),
      end: DateTime(n.year, n.month + 1, 0),
    );
  }

  final periode = _bulanIni().obs;
  final jenis = semuaJenis.obs;
  final kecamatan = semuaKecamatan.obs;
  final status = semuaStatus.obs;
  final format = FormatEkspor.pdf.obs;

  final jumlah = 0.obs;
  final isCounting = false.obs;
  final isDownloading = false.obs;

  String _d(int n) => n.toString().padLeft(2, '0');

  String get periodeLabel {
    final s = periode.value.start;
    final e = periode.value.end;
    if (s.year == e.year && s.month == e.month) {
      return '${_d(s.day)}–${_d(e.day)} ${_bulan[s.month - 1]} ${s.year}';
    }
    return '${_d(s.day)} ${_bulanPendek[s.month - 1]} ${s.year} – '
        '${_d(e.day)} ${_bulanPendek[e.month - 1]} ${e.year}';
  }

  String get namaFile {
    final s = periode.value.start;
    final e = periode.value.end;
    final ext = format.value == FormatEkspor.pdf ? 'pdf' : 'xlsx';
    final bagian = (s.year == e.year && s.month == e.month)
        ? '${_bulanPendek[s.month - 1]}_${s.year}'
        : '${_d(s.day)}${_bulanPendek[s.month - 1]}-'
            '${_d(e.day)}${_bulanPendek[e.month - 1]}_${e.year}';
    return 'Laporan_Pusdalops_$bagian.$ext';
  }

  String get formatLabel => format.value == FormatEkspor.pdf ? 'PDF' : 'Excel';

  String get ukuranLabel {
    final mb = format.value == FormatEkspor.pdf
        ? jumlah.value * 0.07
        : jumlah.value * 0.012;
    return 'sekitar ${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
  }

  @override
  void onInit() {
    super.onInit();
    everAll([periode, jenis, kecamatan, status], (_) => hitung());
    hitung();
  }

  String? _filter(String nilai, String semua) => nilai == semua ? null : nilai;

  Future<void> hitung() async {
    isCounting.value = true;
    try {
      jumlah.value = await _service.hitungLaporan(
        mulai: periode.value.start,
        selesai: periode.value.end,
        jenis: _filter(jenis.value, semuaJenis),
        kecamatan: _filter(kecamatan.value, semuaKecamatan),
        status: _filter(status.value, semuaStatus),
      );
    } finally {
      isCounting.value = false;
    }
  }

  Future<void> pilihPeriode(BuildContext context) async {
    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: periode.value,
      helpText: 'Pilih periode',
      saveText: 'Terapkan',
      builder: (ctx, child) {
        final theme = Theme.of(ctx);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(primary: PdColors.orange),
          ),
          child: child!,
        );
      },
    );
    if (hasil != null) periode.value = hasil;
  }

  Future<void> pilih({
    required String judul,
    required List<String> opsi,
    required RxString target,
  }) async {
    final hasil = await Get.bottomSheet<String>(
      PdPilihanSheet(judul: judul, opsi: opsi, terpilih: target.value),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
    if (hasil != null) target.value = hasil;
  }

  Future<void> unduh() async {
    if (jumlah.value == 0) {
      Get.snackbar('Tidak ada data', 'Tidak ada laporan pada filter ini.');
      return;
    }
    isDownloading.value = true;
    try {
      await _service.eksporLaporan(
        mulai: periode.value.start,
        selesai: periode.value.end,
        jenis: _filter(jenis.value, semuaJenis),
        kecamatan: _filter(kecamatan.value, semuaKecamatan),
        status: _filter(status.value, semuaStatus),
        format: format.value == FormatEkspor.pdf ? 'pdf' : 'xlsx',
        namaFile: namaFile,
      );
      Get.snackbar(
        'Mode demo',
        'Berkas $namaFile belum dibuat karena endpoint Laravel belum terhubung.',
      );
    } catch (_) {
      Get.snackbar('Gagal', 'Berkas tidak dapat dibuat. Coba lagi.');
    } finally {
      isDownloading.value = false;
    }
  }
}
