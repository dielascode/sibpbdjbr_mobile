import 'package:flutter/material.dart';

const Color prabencanaNavy = Color(0xFF002147);
const Color prabencanaOrange = Color(0xFFFF8C00);
const Color prabencanaBg = Color(0xFFF5F7FB);
const Color prabencanaInk = Color(0xFF172B4D);
const Color prabencanaMuted = Color(0xFF718096);
const Color prabencanaLine = Color(0xFFE5EAF1);
const Color prabencanaGreen = Color(0xFF1F7A45);
const Color prabencanaRed = Color(0xFFC0392B);

abstract final class PrabencanaProgram {
  static const String destana = 'DESTANA';
  static const String kencana = 'KENCANA';
  static const String pestana = 'PESTANA';
  static const String spab = 'SPAB';

  static const List<String> all = <String>[destana, kencana, pestana, spab];

  static String fullName(String value) {
    switch (value) {
      case destana:
        return 'Desa/Kelurahan Tangguh Bencana';
      case kencana:
        return 'Kecamatan Tangguh Bencana';
      case pestana:
        return 'Pesantren Tangguh Bencana';
      case spab:
        return 'Satuan Pendidikan Aman Bencana';
      default:
        return value;
    }
  }

  static IconData icon(String value) {
    switch (value) {
      case destana:
        return Icons.home_work_outlined;
      case kencana:
        return Icons.account_balance_outlined;
      case pestana:
        return Icons.nightlight_round;
      case spab:
        return Icons.school_outlined;
      default:
        return Icons.shield_outlined;
    }
  }

  static Color color(String value) {
    switch (value) {
      case destana:
        return const Color(0xFFE8EEF7);
      case kencana:
        return const Color(0xFFFFF1DE);
      case pestana:
        return const Color(0xFFE4F4EA);
      case spab:
        return const Color(0xFFEAEAFB);
      default:
        return const Color(0xFFF0F4F9);
    }
  }

  static Color foreground(String value) {
    switch (value) {
      case destana:
        return prabencanaNavy;
      case kencana:
        return const Color(0xFFC26A00);
      case pestana:
        return prabencanaGreen;
      case spab:
        return const Color(0xFF4B4BB5);
      default:
        return prabencanaNavy;
    }
  }
}

abstract final class PrabencanaStatus {
  static const String scheduled = 'Terjadwal';
  static const String ongoing = 'Berlangsung';
  static const String completed = 'Selesai';
  static const String cancelled = 'Dibatalkan';
  static const List<String> all = <String>[
    scheduled,
    ongoing,
    completed,
    cancelled,
  ];
}

class PrabencanaHazard {
  final String type;
  final String? risk;
  final String? note;
  final String? date;

  const PrabencanaHazard({
    required this.type,
    this.risk,
    this.note,
    this.date,
  });
}

class PrabencanaFileInfo {
  final bool available;
  final String name;
  final String? number;
  final String? date;
  final String? format;
  final String? size;
  final String? validFrom;
  final String? validUntil;

  const PrabencanaFileInfo({
    required this.available,
    required this.name,
    this.number,
    this.date,
    this.format,
    this.size,
    this.validFrom,
    this.validUntil,
  });
}

class PrabencanaDocument {
  final String name;
  final String kind;
  final String uploaded;
  final String? size;

  const PrabencanaDocument({
    required this.name,
    required this.kind,
    required this.uploaded,
    this.size,
  });
}

class PrabencanaParticipants {
  final int siswa;
  final int guru;
  final int tendik;

  const PrabencanaParticipants({
    required this.siswa,
    required this.guru,
    required this.tendik,
  });

  int get total => siswa + guru + tendik;
}

class PrabencanaDestana {
  final int id;
  final String village;
  final String subdistrict;
  final String leader;
  final String phone;
  final String? classification;
  final String address;
  final double? latitude;
  final double? longitude;
  final List<PrabencanaHazard> hazards;
  final PrabencanaFileInfo sk;

  const PrabencanaDestana({
    required this.id,
    required this.village,
    required this.subdistrict,
    required this.leader,
    required this.phone,
    this.classification,
    required this.address,
    this.latitude,
    this.longitude,
    required this.hazards,
    required this.sk,
  });
}

class PrabencanaKencana {
  final int id;
  final String subdistrict;
  final String activityName;
  final String description;
  final String status;
  final String? date;
  final String? location;
  final String? personInCharge;

  const PrabencanaKencana({
    required this.id,
    required this.subdistrict,
    required this.activityName,
    required this.description,
    required this.status,
    this.date,
    this.location,
    this.personInCharge,
  });
}

class PrabencanaPestana {
  final int id;
  final String subdistrict;
  final String village;
  final String name;
  final String address;
  final String contact;
  final String description;
  final String status;

  const PrabencanaPestana({
    required this.id,
    required this.subdistrict,
    required this.village,
    required this.name,
    required this.address,
    required this.contact,
    required this.description,
    required this.status,
  });
}

class PrabencanaSpab {
  final int id;
  final String subdistrict;
  final String village;
  final String name;
  final String address;
  final String description;
  final String? youtubeUrl;
  final String institution;
  final String educationLevel;
  final String level;
  final bool active;
  final String? implementationDate;
  final PrabencanaFileInfo certificate;
  final PrabencanaParticipants? participants;
  final List<PrabencanaDocument> documents;

  const PrabencanaSpab({
    required this.id,
    required this.subdistrict,
    required this.village,
    required this.name,
    required this.address,
    required this.description,
    this.youtubeUrl,
    required this.institution,
    required this.educationLevel,
    required this.level,
    required this.active,
    this.implementationDate,
    required this.certificate,
    this.participants,
    required this.documents,
  });
}

class PrabencanaActivity {
  final int id;
  final String program;
  final int refId;
  final String name;
  final String date;
  final String? time;
  final String status;
  final String location;
  final String description;
  final String? result;
  final int? participants;
  final int? volunteers;
  final String? officer;
  final int documents;
  final String? type;
  final PrabencanaParticipants? spabParticipants;

  const PrabencanaActivity({
    required this.id,
    required this.program,
    required this.refId,
    required this.name,
    required this.date,
    this.time,
    required this.status,
    required this.location,
    required this.description,
    this.result,
    this.participants,
    this.volunteers,
    this.officer,
    required this.documents,
    this.type,
    this.spabParticipants,
  });
}

class PrabencanaNotification {
  final int id;
  final String category;
  final String title;
  final String body;
  final String time;
  bool read;
  final int? activityId;

  PrabencanaNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.time,
    required this.read,
    this.activityId,
  });
}
