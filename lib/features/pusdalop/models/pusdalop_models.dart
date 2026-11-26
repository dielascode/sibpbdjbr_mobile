/// Model data layar Pusdalops: Detail Dampak, Dokumentasi,
/// Riwayat Penanganan, dan Ekspor Laporan.

/// Referensi laporan yang sedang dibuka. Kirim lewat `arguments` GetX:
/// `Get.toNamed(AppRoutes.pusdalopDampak, arguments: LaporanRef(...))`
class LaporanRef {
  final String id;
  final String kategori;

  const LaporanRef({required this.id, required this.kategori});

  static const demo = LaporanRef(id: '#TRC-2026-0941', kategori: 'Darurat');

  static LaporanRef fromArgs(dynamic args) => args is LaporanRef ? args : demo;

  String get subtitle => 'ID Lap: $id • $kategori';
}

class DampakLain {
  final String nama;
  final int rusakRingan;
  final int rusakSedang;
  final int rusakBerat;
  final int jumlah;
  final String luas;
  final String keterangan;

  const DampakLain({
    required this.nama,
    required this.rusakRingan,
    required this.rusakSedang,
    required this.rusakBerat,
    required this.jumlah,
    required this.luas,
    required this.keterangan,
  });
}

class FotoLapangan {
  final String id;

  /// URL foto dari server. Null = tampilkan placeholder.
  final String? url;

  /// Contoh: "08:14 WIB"
  final String waktu;

  const FotoLapangan({required this.id, this.url, required this.waktu});
}

class RiwayatStep {
  final String judul;
  final String waktu;
  final String keterangan;

  const RiwayatStep({
    required this.judul,
    required this.waktu,
    required this.keterangan,
  });

  String get subtitle => '$waktu • $keterangan';
}

class UmpanBalik {
  final String judul;
  final String deskripsi;
  final int jumlahFoto;

  const UmpanBalik({
    required this.judul,
    required this.deskripsi,
    required this.jumlahFoto,
  });
}

class RiwayatPenanganan {
  final String idLaporan;
  final String judul;
  final String durasi;
  final String statusLabel;

  /// Urut dari terbaru ke terlama.
  final List<RiwayatStep> steps;
  final UmpanBalik umpanBalik;

  const RiwayatPenanganan({
    required this.idLaporan,
    required this.judul,
    required this.durasi,
    required this.statusLabel,
    required this.steps,
    required this.umpanBalik,
  });
}

class PusdalopMasterItem {
  final int id;
  final String name;
  final int? parentId;

  const PusdalopMasterItem({
    required this.id,
    required this.name,
    this.parentId,
  });

  factory PusdalopMasterItem.fromJson(Map<String, dynamic> json,
      {String? parentKey}) {
    return PusdalopMasterItem(
      id: int.parse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      parentId: parentKey == null || json[parentKey] == null
          ? null
          : int.tryParse(json[parentKey].toString()),
    );
  }
}

class PusdalopMasterData {
  final List<PusdalopMasterItem> events;
  final List<PusdalopMasterItem> incidents;
  final List<PusdalopMasterItem> spots;
  final List<PusdalopMasterItem> subdistricts;
  final List<PusdalopMasterItem> villages;

  const PusdalopMasterData({
    required this.events,
    required this.incidents,
    required this.spots,
    required this.subdistricts,
    required this.villages,
  });

  factory PusdalopMasterData.fromJson(Map<String, dynamic> json) {
    List<PusdalopMasterItem> parseList(
      dynamic value, {
      String? parentKey,
    }) {
      if (value is! List) return [];

      return value
          .whereType<Map>()
          .map((item) => PusdalopMasterItem.fromJson(
                Map<String, dynamic>.from(item),
                parentKey: parentKey,
              ))
          .toList();
    }

    return PusdalopMasterData(
      events: parseList(json['events']),
      incidents: parseList(
        json['incidents'],
        parentKey: 'event_id',
      ),
      spots: parseList(
        json['spots'],
        parentKey: 'incident_id',
      ),
      subdistricts: parseList(json['subdistricts']),
      villages: parseList(
        json['villages'],
        parentKey: 'subdistrict_id',
      ),
    );
  }
}
