import 'package:get/get.dart';

import '../models/pusdalop_models.dart';
import '../services/pusdalop_service.dart';

class DokumentasiController extends GetxController {
  static const maksFoto = 3;

  final PusdalopService _service = PusdalopService();
  final LaporanRef laporan = LaporanRef.fromArgs(Get.arguments);

  final isLoading = true.obs;
  final isEditing = false.obs;
  final isSaving = false.obs;
  final fotos = <FotoLapangan>[].obs;

  @override
  void onInit() {
    super.onInit();
    muat();
  }

  Future<void> muat() async {
    isLoading.value = true;
    try {
      fotos.assignAll(await _service.getFoto(laporan.id));
    } catch (_) {
      Get.snackbar('Gagal', 'Dokumentasi tidak dapat dimuat.');
    } finally {
      isLoading.value = false;
    }
  }

  String _jamSekarang() {
    final n = DateTime.now();
    final h = n.hour.toString().padLeft(2, '0');
    final m = n.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }

  /// TODO: ganti dengan image_picker (kamera/galeri). Untuk sekarang menambah
  /// foto placeholder supaya alur UI bisa dites.
  void ambilFoto() {
    if (fotos.length >= maksFoto) {
      Get.snackbar('Batas foto', 'Maksimal $maksFoto foto pendukung.');
      return;
    }
    fotos.add(FotoLapangan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      waktu: _jamSekarang(),
    ));
  }

  void hapusFoto(String id) => fotos.removeWhere((f) => f.id == id);

  Future<void> tombolUtama() async {
    if (!isEditing.value) {
      isEditing.value = true;
      return;
    }
    isSaving.value = true;
    try {
      await _service.simpanFoto(laporan.id, fotos.toList());
      isEditing.value = false;
      Get.snackbar('Tersimpan', 'Dokumentasi berhasil diperbarui.');
    } catch (_) {
      Get.snackbar('Gagal', 'Perubahan tidak dapat disimpan. Coba lagi.');
    } finally {
      isSaving.value = false;
    }
  }
}
