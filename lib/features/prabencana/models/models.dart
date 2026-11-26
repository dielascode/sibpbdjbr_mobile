import 'package:flutter/material.dart';

const Color prabencanaNavy = Color(0xFF002147);
const Color prabencanaOrange = Color(0xFFFF8C00);
const Color prabencanaBg = Color(0xFFF5F7FB);
const Color prabencanaInk = Color(0xFF172B4D);
const Color prabencanaMuted = Color(0xFF718096);
const Color prabencanaLine = Color(0xFFE5EAF1);
const Color prabencanaGreen = Color(0xFF1F7A45);
const Color prabencanaRed = Color(0xFFC0392B);

int _toInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _toIntNullable(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _toDoubleNullable(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

String? _toDateOnly(dynamic value) {
  if (value == null) return null;
  final raw = value.toString().trim();
  if (raw.isEmpty) return null;
  if (raw.length >= 10 && raw[4] == '-' && raw[7] == '-') {
    return raw.substring(0, 10);
  }
  return raw;
}

String _fileNameFromPath(String? pathOrUrl, String fallback) {
  if (pathOrUrl == null || pathOrUrl.trim().isEmpty) return fallback;
  final segments = pathOrUrl.split('/');
  return segments.isNotEmpty && segments.last.isNotEmpty
      ? segments.last
      : fallback;
}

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

// ============================================================================
// AUTH & MASTER DATA MODELS
// ============================================================================

class PrabencanaUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? position;
  final String? phoneNumber;

  const PrabencanaUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.position,
    this.phoneNumber,
  });

  factory PrabencanaUser.fromJson(Map<String, dynamic> json) {
    return PrabencanaUser(
      id: _toInt(json['id']),
      name: (json['name'] ?? '-').toString(),
      email: (json['email'] ?? '-').toString(),
      role: (json['role'] ?? '-').toString(),
      position: json['position']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'position': position,
    'phone_number': phoneNumber,
  };
}

class PrabencanaSubdistrict {
  final int id;
  final String name;

  const PrabencanaSubdistrict({required this.id, required this.name});

  factory PrabencanaSubdistrict.fromJson(Map<String, dynamic> json) {
    return PrabencanaSubdistrict(
      id: _toInt(json['id']),
      name: (json['name'] ?? '-').toString(),
    );
  }
}

class PrabencanaVillage {
  final int id;
  final int subdistrictId;
  final String name;

  const PrabencanaVillage({
    required this.id,
    required this.subdistrictId,
    required this.name,
  });

  factory PrabencanaVillage.fromJson(Map<String, dynamic> json) {
    return PrabencanaVillage(
      id: _toInt(json['id']),
      subdistrictId: _toInt(json['subdistrict_id']),
      name: (json['name'] ?? '-').toString(),
    );
  }
}

class PrabencanaOption {
  final String value;
  final String label;

  const PrabencanaOption({required this.value, required this.label});

  factory PrabencanaOption.fromJson(Map<String, dynamic> json) {
    return PrabencanaOption(
      value: (json['value'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
    );
  }
}

class PrabencanaMasterData {
  final List<PrabencanaSubdistrict> subdistricts;
  final List<PrabencanaVillage> villages;
  final List<PrabencanaOption> spabInstitutions;
  final List<String> spabEducationLevels;

  const PrabencanaMasterData({
    required this.subdistricts,
    required this.villages,
    required this.spabInstitutions,
    required this.spabEducationLevels,
  });

  factory PrabencanaMasterData.empty() => const PrabencanaMasterData(
    subdistricts: [],
    villages: [],
    spabInstitutions: [],
    spabEducationLevels: [],
  );

  factory PrabencanaMasterData.fromJson(Map<String, dynamic> json) {
    return PrabencanaMasterData(
      subdistricts: (json['subdistricts'] as List<dynamic>? ?? [])
          .map((e) => PrabencanaSubdistrict.fromJson(e as Map<String, dynamic>))
          .toList(),
      villages: (json['villages'] as List<dynamic>? ?? [])
          .map((e) => PrabencanaVillage.fromJson(e as Map<String, dynamic>))
          .toList(),
      spabInstitutions: (json['spab_institutions'] as List<dynamic>? ?? [])
          .map((e) => PrabencanaOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      spabEducationLevels:
          (json['spab_education_levels'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
    );
  }

  List<PrabencanaVillage> villagesBySubdistrict(int? subdistrictId) {
    if (subdistrictId == null) return villages;
    return villages.where((v) => v.subdistrictId == subdistrictId).toList();
  }

  String institutionLabel(String value) {
    final found = spabInstitutions.where((e) => e.value == value);
    return found.isNotEmpty ? found.first.label : value;
  }
}

// ============================================================================
// SHARED NESTED MODELS
// ============================================================================

class PrabencanaHazard {
  final String type;
  final String? risk;
  final String? note;
  final String? date;

  const PrabencanaHazard({required this.type, this.risk, this.note, this.date});

  factory PrabencanaHazard.fromJson(Map<String, dynamic> json) {
    return PrabencanaHazard(
      type: (json['type'] ?? '-').toString(),
      risk: json['risk']?.toString(),
      note: json['note']?.toString(),
      date: _toDateOnly(json['date']),
    );
  }
}

class PrabencanaFileInfo {
  final bool available;
  final String name;
  final String? url;
  final String? number;
  final String? date;
  final String? format;
  final String? size;
  final String? validFrom;
  final String? validUntil;

  const PrabencanaFileInfo({
    required this.available,
    required this.name,
    this.url,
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
  final String? url;

  const PrabencanaDocument({
    required this.name,
    required this.kind,
    required this.uploaded,
    this.size,
    this.url,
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

// ============================================================================
// 4 PILAR MODELS (DESTANA, KENCANA, PESTANA, SPAB)
// ============================================================================

class PrabencanaDestana {
  final int id;
  final int? villageId;
  final int? subdistrictId;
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
    this.villageId,
    this.subdistrictId,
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

  factory PrabencanaDestana.fromJson(Map<String, dynamic> json) {
    final villageName = (json['village_name'] ?? json['village'] ?? '-')
        .toString();
    final subdistrictName =
        (json['subdistrict_name'] ?? json['subdistrict'] ?? '-').toString();
    final fileUrl = json['file_sk_url']?.toString();
    final filePath = json['file_sk']?.toString();
    final hasFile = fileUrl != null && fileUrl.isNotEmpty;

    return PrabencanaDestana(
      id: _toInt(json['id']),
      villageId: _toIntNullable(json['village_id']),
      subdistrictId: _toIntNullable(json['subdistrict_id']),
      village: villageName,
      subdistrict: subdistrictName,
      leader: (json['leader_name'] ?? json['leader'] ?? '-').toString(),
      phone: (json['phone_number'] ?? json['phone'] ?? '-').toString(),
      classification: json['classification']?.toString(),
      address: (json['address'] ?? '$villageName, Kec. $subdistrictName')
          .toString(),
      latitude: _toDoubleNullable(json['latitude']),
      longitude: _toDoubleNullable(json['longitude']),
      hazards: (json['hazards'] as List<dynamic>? ?? [])
          .map((e) => PrabencanaHazard.fromJson(e as Map<String, dynamic>))
          .toList(),
      sk: PrabencanaFileInfo(
        available: hasFile,
        name: _fileNameFromPath(
          filePath ?? fileUrl,
          'SK Ketua Destana $villageName',
        ),
        url: fileUrl,
        date: _toDateOnly(json['updated_at'] ?? json['created_at']),
        format: hasFile ? fileUrl.split('.').last.toUpperCase() : null,
      ),
    );
  }
}

class PrabencanaKencana {
  final int id;
  final int? subdistrictId;
  final String subdistrict;
  final String activityName;
  final String description;
  final String status;
  final String? date;
  final String? location;
  final String? personInCharge;

  const PrabencanaKencana({
    required this.id,
    this.subdistrictId,
    required this.subdistrict,
    required this.activityName,
    required this.description,
    required this.status,
    this.date,
    this.location,
    this.personInCharge,
  });

  factory PrabencanaKencana.fromJson(Map<String, dynamic> json) {
    final subdistrictName =
        (json['subdistrict_name'] ?? json['subdistrict'] ?? '-').toString();

    return PrabencanaKencana(
      id: _toInt(json['id']),
      subdistrictId: _toIntNullable(json['subdistrict_id']),
      subdistrict: subdistrictName,
      activityName: (json['activity_name'] ?? '-').toString(),
      description: (json['desc'] ?? json['description'] ?? '-').toString(),
      status: (json['status'] ?? '-').toString(),
      date: _toDateOnly(json['date'] ?? json['created_at']),
      location: (json['location'] ?? 'Kecamatan $subdistrictName').toString(),
      personInCharge: json['person_in_charge']?.toString(),
    );
  }
}

class PrabencanaPestana {
  final int id;
  final int? subdistrictId;
  final int? villageId;
  final String subdistrict;
  final String village;
  final String name;
  final String address;
  final String contact;
  final String description;
  final String status;

  const PrabencanaPestana({
    required this.id,
    this.subdistrictId,
    this.villageId,
    required this.subdistrict,
    required this.village,
    required this.name,
    required this.address,
    required this.contact,
    required this.description,
    required this.status,
  });

  factory PrabencanaPestana.fromJson(Map<String, dynamic> json) {
    return PrabencanaPestana(
      id: _toInt(json['id']),
      subdistrictId: _toIntNullable(json['subdistrict_id']),
      villageId: _toIntNullable(json['village_id']),
      subdistrict: (json['subdistrict_name'] ?? json['subdistrict'] ?? '-')
          .toString(),
      village: (json['village_name'] ?? json['village'] ?? '-').toString(),
      name: (json['name'] ?? '-').toString(),
      address: (json['address'] ?? '-').toString(),
      contact: (json['contact'] ?? '-').toString(),
      description: (json['description'] ?? json['desc'] ?? '-').toString(),
      status: (json['status'] ?? '-').toString(),
    );
  }
}

class PrabencanaSpab {
  final int id;
  final int? subdistrictId;
  final int? villageId;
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
    this.subdistrictId,
    this.villageId,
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

  factory PrabencanaSpab.fromJson(Map<String, dynamic> json) {
    final schoolName = (json['name'] ?? '-').toString();
    final rawStatus = (json['status'] ?? '-').toString();
    final docUrl = json['dokumen_spab_url']?.toString();
    final docPath = json['dokumen_spab']?.toString();
    final hasDoc = docUrl != null && docUrl.isNotEmpty;
    final uploadedDate =
        _toDateOnly(json['tanggal_pelaksanaan'] ?? json['updated_at']) ?? '-';

    final siswa = _toInt(json['jumlah_siswa']);
    final guru = _toInt(json['jumlah_guru']);
    final tendik = _toInt(json['jumlah_tenaga_kependidikan']);

    return PrabencanaSpab(
      id: _toInt(json['id']),
      subdistrictId: _toIntNullable(json['subdistrict_id']),
      villageId: _toIntNullable(json['village_id']),
      subdistrict: (json['subdistrict_name'] ?? json['subdistrict'] ?? '-')
          .toString(),
      village: (json['village_name'] ?? json['village'] ?? '-').toString(),
      name: schoolName,
      address: (json['address'] ?? '-').toString(),
      description: (json['desc'] ?? json['description'] ?? '-').toString(),
      youtubeUrl: json['youtube_url']?.toString(),
      institution: (json['institution'] ?? '-').toString(),
      educationLevel:
          (json['level_education'] ?? json['education_level'] ?? '-')
              .toString(),
      level: (json['level'] ?? rawStatus).toString(),
      active: json['active'] is bool
          ? json['active'] as bool
          : rawStatus.toLowerCase() != 'nonaktif',
      implementationDate: _toDateOnly(json['tanggal_pelaksanaan']),
      certificate: PrabencanaFileInfo(
        available: hasDoc,
        name: _fileNameFromPath(docPath ?? docUrl, 'Dokumen SPAB $schoolName'),
        url: docUrl,
        date: uploadedDate,
        format: hasDoc ? docUrl.split('.').last.toUpperCase() : null,
      ),
      participants: PrabencanaParticipants(
        siswa: siswa,
        guru: guru,
        tendik: tendik,
      ),
      documents: hasDoc
          ? <PrabencanaDocument>[
              PrabencanaDocument(
                name: _fileNameFromPath(docPath ?? docUrl, 'Dokumen SPAB'),
                kind: 'Dokumen pendukung',
                uploaded: uploadedDate,
                url: docUrl,
              ),
            ]
          : const <PrabencanaDocument>[],
    );
  }
}

// ============================================================================
// ACTIVITY & NOTIFICATION MODELS
// ============================================================================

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

  factory PrabencanaActivity.fromKencana(PrabencanaKencana item) {
    return PrabencanaActivity(
      id: 10000 + item.id,
      program: PrabencanaProgram.kencana,
      refId: item.id,
      name: item.activityName,
      date: item.date ?? '2026-01-01',
      status: item.status,
      location: item.location ?? 'Kec. ${item.subdistrict}',
      description: item.description,
      officer: item.personInCharge,
      documents: 0,
      type: 'Kegiatan Kencana',
    );
  }

  factory PrabencanaActivity.fromSpab(PrabencanaSpab item) {
    return PrabencanaActivity(
      id: 20000 + item.id,
      program: PrabencanaProgram.spab,
      refId: item.id,
      name: 'Pelaksanaan SPAB - ${item.name}',
      date: item.implementationDate ?? '2026-01-01',
      status: item.active
          ? PrabencanaStatus.completed
          : PrabencanaStatus.scheduled,
      location: '${item.name}, ${item.subdistrict}',
      description: item.description,
      participants: item.participants?.total,
      documents: item.documents.length,
      type: 'SPAB (${item.educationLevel})',
      spabParticipants: item.participants,
    );
  }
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
