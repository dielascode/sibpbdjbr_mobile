import 'package:flutter/material.dart';

enum LaporanStatusType { baru, menuju, ditangani, selesai }

class LaporanItemModel {
  final String reportCode;
  final String disasterType;
  final String subdistrict;
  final String village;
  final String reportedTime;
  final String dayGroup; // 'Hari ini' atau 'Kemarin'
  final LaporanStatusType statusType;
  final String validationStatus;
  final IconData icon;

  const LaporanItemModel({
    required this.reportCode,
    required this.disasterType,
    required this.subdistrict,
    required this.village,
    required this.reportedTime,
    required this.dayGroup,
    required this.statusType,
    this.validationStatus = '',
    required this.icon,
  });

  String get validationStatusLabel {
    switch (validationStatus.toLowerCase()) {
      case 'approved':
        return 'Laporan sudah divalidasi';
      case 'rejected':
        return 'Laporan ditolak';
      case 'pending':
        return 'Menunggu validasi';
      default:
        return '';
    }
  }

  String get statusBadgeText {
    switch (statusType) {
      case LaporanStatusType.baru:
        return 'BARU';
      case LaporanStatusType.menuju:
        return 'MENUJU';
      case LaporanStatusType.ditangani:
        return 'DITANGANI';
      case LaporanStatusType.selesai:
        return 'SELESAI';
    }
  }

  String get detailHeroStatusText {
    switch (statusType) {
      case LaporanStatusType.baru:
        return 'LAPORAN BARU';
      case LaporanStatusType.menuju:
        return 'TIM MENUJU TKP';
      case LaporanStatusType.ditangani:
        return 'DALAM PENANGANAN';
      case LaporanStatusType.selesai:
        return 'PENANGANAN SELESAI';
    }
  }
}
