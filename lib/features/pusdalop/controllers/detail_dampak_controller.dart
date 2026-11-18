import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/pusdalop_models.dart';
import '../services/pusdalop_service.dart';

class DetailDampakController extends GetxController {
  final PusdalopService _service = PusdalopService();
  final LaporanRef laporan = LaporanRef.fromArgs(Get.arguments);

  final isLoading = true.obs;
  final isEditing = false.obs;
  final isSaving = false.obs;

  final namaC = TextEditingController();
  final luasC = TextEditingController();
  final ketC = TextEditingController();

  final rusakRingan = 0.obs;
  final rusakSedang = 0.obs;
  final rusakBerat = 0.obs;
  final jumlah = 0.obs;

  @override
  void onInit() {
    super.onInit();
    muat();
  }

  Future<void> muat() async {
    isLoading.value = true;
    try {
      final d = await _service.getDampak(laporan.id);
      namaC.text = d.nama;
      luasC.text = d.luas;
      ketC.text = d.keterangan;
      rusakRingan.value = d.rusakRingan;
      rusakSedang.value = d.rusakSedang;
      rusakBerat.value = d.rusakBerat;
      jumlah.value = d.jumlah;
    } catch (_) {
      Get.snackbar('Gagal', 'Data dampak tidak dapat dimuat.');
    } finally {
      isLoading.value = false;
    }
  }

  void ubahAngka(RxInt target, int delta) {
    final n = target.value + delta;
    if (n >= 0) target.value = n;
  }

  /// Tombol kanan atas: mode lihat -> mode ubah, mode ubah -> simpan.
  Future<void> tombolUtama() async {
    if (!isEditing.value) {
      isEditing.value = true;
      return;
    }
    await simpan();
  }

  Future<void> simpan() async {
    if (namaC.text.trim().isEmpty) {
      Get.snackbar('Data belum lengkap', 'Nama dampak wajib diisi.');
      return;
    }
    isSaving.value = true;
    try {
      await _service.simpanDampak(
        laporan.id,
        DampakLain(
          nama: namaC.text.trim(),
          rusakRingan: rusakRingan.value,
          rusakSedang: rusakSedang.value,
          rusakBerat: rusakBerat.value,
          jumlah: jumlah.value,
          luas: luasC.text.trim(),
          keterangan: ketC.text.trim(),
        ),
      );
      isEditing.value = false;
      Get.snackbar('Tersimpan', 'Data dampak berhasil diperbarui.');
    } catch (_) {
      Get.snackbar('Gagal', 'Perubahan tidak dapat disimpan. Coba lagi.');
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    namaC.dispose();
    luasC.dispose();
    ketC.dispose();
    super.onClose();
  }
}
