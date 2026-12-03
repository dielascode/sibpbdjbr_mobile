import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'trc_store.dart';

Future<void> trcCallPusdalops() async {
  if (trcPusdalopsPhone.trim().isEmpty) {
    Get.find<TrcStore>().showMessage('Nomor resmi Pusdalops belum dikonfigurasi. Tambahkan --dart-define=PUSDALOPS_PHONE=nomor_resmi.');
    return;
  }
  final Uri uri = Uri(scheme: 'tel', path: trcPusdalopsPhone.trim());
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    Get.find<TrcStore>().showMessage('Perangkat tidak dapat membuka aplikasi telepon.');
  }
}

Future<void> trcOpenMaps(String url) async {
  final Uri uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    Get.find<TrcStore>().showMessage(
      'Google Maps tidak dapat dibuka pada perangkat ini.',
    );
  }
}

Future<void> trcCopy(String text, {String successMessage = 'Disalin ke clipboard.'}) async {
  await Clipboard.setData(ClipboardData(text: text));
  Get.find<TrcStore>().showMessage(successMessage);
}
