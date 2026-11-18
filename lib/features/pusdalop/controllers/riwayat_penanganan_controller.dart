import 'package:get/get.dart';

import '../models/pusdalop_models.dart';
import '../services/pusdalop_service.dart';

class RiwayatPenangananController extends GetxController {
  final PusdalopService _service = PusdalopService();
  final LaporanRef laporan;

  final isLoading = true.obs;
  final riwayat = Rxn<RiwayatPenanganan>();

  RiwayatPenangananController({LaporanRef? laporan})
    : laporan = laporan ?? LaporanRef.fromArgs(Get.arguments);

  String get subtitle {
    final r = riwayat.value;
    return r == null ? '' : '${r.idLaporan} • ${r.judul}';
  }

  @override
  void onInit() {
    super.onInit();
    muat();
  }

  Future<void> muat() async {
    isLoading.value = true;
    try {
      riwayat.value = await _service.getRiwayat(laporan.id);
    } catch (_) {
      Get.snackbar('Gagal', 'Riwayat penanganan tidak dapat dimuat.');
    } finally {
      isLoading.value = false;
    }
  }
}
