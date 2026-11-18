import '../models/models.dart';

/// Belum terhubung ke database atau API BPBD.
abstract final class PrabencanaStore {
  static const String userName = 'Rina Wulandari';
  static const String userEmail = 'rina.w@jemberkab.go.id';
  static const String userRole = 'Petugas Kesiapsiagaan';
  static const String officeName = 'Kantor BPBD Kabupaten Jember';

  static final List<PrabencanaDestana> destanas = <PrabencanaDestana>[
    PrabencanaDestana(
      id: 1,
      village: 'Desa Wonoasri',
      subdistrict: 'Tempurejo',
      leader: 'Bpk. Sugeng Wiluya, S.Pd',
      phone: '081234567890',
      classification: 'Madya',
      address: 'Desa Wonoasri, Kec. Tempurejo, Kab. Jember',
      latitude: null,
      longitude: null,
      hazards: const <PrabencanaHazard>[
        PrabencanaHazard(
          type: 'Banjir',
          risk: 'Tinggi',
          note: 'Luapan sungai pada musim hujan.',
          date: '2025-08-12',
        ),
        PrabencanaHazard(
          type: 'Tanah longsor',
          risk: 'Sedang',
          note: 'Lereng di dusun bagian utara.',
          date: '2025-08-12',
        ),
        PrabencanaHazard(type: 'Angin kencang'),
      ],
      sk: const PrabencanaFileInfo(
        available: true,
        name: 'SK Ketua Destana Wonoasri',
        number: 'SK-DUMMY/001/2024',
        date: '2024-03-04',
        format: 'PDF',
        size: '320 KB',
      ),
    ),
    PrabencanaDestana(
      id: 2,
      village: 'Desa Sumberjo',
      subdistrict: 'Ambulu',
      leader: 'Bpk. Hadi Santoso',
      phone: '081298765432',
      classification: 'Pratama',
      address: 'Desa Sumberjo, Kec. Ambulu, Kab. Jember',
      latitude: null,
      longitude: null,
      hazards: const <PrabencanaHazard>[
        PrabencanaHazard(
          type: 'Abrasi',
          risk: 'Sedang',
          note: 'Garis pantai selatan.',
          date: '2025-06-20',
        ),
        PrabencanaHazard(type: 'Gempa bumi'),
      ],
      sk: const PrabencanaFileInfo(
        available: false,
        name: 'SK Ketua Destana Sumberjo',
      ),
    ),
    PrabencanaDestana(
      id: 3,
      village: 'Kelurahan Kepatihan',
      subdistrict: 'Kaliwates',
      leader: 'Ibu Dwi Rahayu',
      phone: '082134567811',
      address: 'Kel. Kepatihan, Kec. Kaliwates, Kab. Jember',
      latitude: null,
      longitude: null,
      hazards: const <PrabencanaHazard>[
        PrabencanaHazard(
          type: 'Kebakaran',
          risk: 'Rendah',
          date: '2025-05-02',
        ),
      ],
      sk: const PrabencanaFileInfo(
        available: true,
        name: 'SK Ketua Destana Kepatihan',
        number: 'SK-DUMMY/014/2025',
        date: '2025-01-15',
        format: 'PDF',
        size: '288 KB',
      ),
    ),
  ];

  static final List<PrabencanaKencana> kencanas = <PrabencanaKencana>[
    PrabencanaKencana(
      id: 1,
      subdistrict: 'Tempurejo',
      activityName: 'Simulasi Evakuasi Banjir',
      description:
          'Pelaksanaan simulasi evakuasi mandiri warga kawasan sungai saat debit air meningkat drastis, meliputi peringatan dini, evakuasi, dan titik kumpul.',
      status: PrabencanaStatus.scheduled,
      date: '2026-02-12',
      location: 'Balai Kecamatan Tempurejo',
      personInCharge: 'Kasi Kesiapsiagaan',
    ),
    PrabencanaKencana(
      id: 2,
      subdistrict: 'Ambulu',
      activityName: 'Sosialisasi Jalur Evakuasi Tsunami',
      description:
          'Sosialisasi jalur dan titik kumpul evakuasi tsunami bagi warga pesisir.',
      status: PrabencanaStatus.completed,
      date: '2025-11-08',
      location: 'Pantai Watu Ulo',
    ),
    PrabencanaKencana(
      id: 3,
      subdistrict: 'Kaliwates',
      activityName: 'Pelatihan Tim Siaga Kecamatan',
      description: 'Pelatihan dasar tim siaga bencana tingkat kecamatan.',
      status: PrabencanaStatus.ongoing,
      date: '2026-01-20',
      location: 'Aula Kecamatan Kaliwates',
    ),
  ];

  static final List<PrabencanaPestana> pestanas = <PrabencanaPestana>[
    PrabencanaPestana(
      id: 1,
      subdistrict: 'Tempurejo',
      village: 'Desa Wonoasri',
      name: 'PP. Al-Hidayah Wonoasri',
      address: 'Jl. Raya Tempurejo No. 48, Desa Wonoasri',
      contact: '081234567890',
      description:
          'Pondok pesantren memiliki santri yang bermukim di kompleks asrama dan perlu pemahaman jalur evakuasi.',
      status: 'Aktif',
    ),
    PrabencanaPestana(
      id: 2,
      subdistrict: 'Ambulu',
      village: 'Desa Sumberjo',
      name: 'PP. Nurul Huda',
      address: 'Jl. Pesantren No. 5, Desa Sumberjo',
      contact: '082245671234',
      description: 'Pesantren salaf di wilayah pesisir selatan.',
      status: 'Aktif',
    ),
    PrabencanaPestana(
      id: 3,
      subdistrict: 'Kaliwates',
      village: 'Kelurahan Kepatihan',
      name: 'PP. Darus Salam',
      address: 'Jl. Kyai Mojo No. 12, Kepatihan',
      contact: '081377788899',
      description: 'Pesantren di kawasan perkotaan.',
      status: 'Nonaktif',
    ),
  ];

  static final List<PrabencanaSpab> spabs = <PrabencanaSpab>[
    PrabencanaSpab(
      id: 1,
      subdistrict: 'Tempurejo',
      village: 'Desa Wonoasri',
      name: 'SMAN 1 Tempurejo',
      address: 'Jl. Sudirman No. 12, Desa Wonoasri, Kec. Tempurejo',
      description:
          'Sekolah telah menyelenggarakan simulasi bencana berkala bersama BPBD dan membentuk tim siaga sekolah.',
      // Tautan di source Figma Make adalah data dummy; jangan dibuka sebagai video resmi.
      youtubeUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      institution: 'Dinas Pendidikan Provinsi Jawa Timur',
      educationLevel: 'SMA/Sederajat',
      level: 'TANGKAS',
      active: true,
      implementationDate: '2025-10-02',
      certificate: const PrabencanaFileInfo(
        available: true,
        name: 'Sertifikat SPAB SMAN 1 Tempurejo',
        number: 'SPAB-DUMMY/2025/017',
        date: '2025-10-30',
        validFrom: '2025-10-30',
        validUntil: '2028-10-30',
        format: 'PDF',
        size: '512 KB',
      ),
      participants: const PrabencanaParticipants(
        siswa: 120,
        guru: 14,
        tendik: 6,
      ),
      documents: const <PrabencanaDocument>[
        PrabencanaDocument(
          name: 'Foto simulasi evakuasi',
          kind: 'Foto kegiatan',
          uploaded: '2025-10-02',
          size: '2,4 MB',
        ),
        PrabencanaDocument(
          name: 'Laporan simulasi 2025',
          kind: 'Laporan kegiatan',
          uploaded: '2025-10-05',
          size: '640 KB',
        ),
      ],
    ),
    PrabencanaSpab(
      id: 2,
      subdistrict: 'Ambulu',
      village: 'Desa Sumberjo',
      name: 'SMPN 2 Pantai',
      address: 'Jl. Pantai Selatan No. 3, Desa Sumberjo',
      description: 'Sekolah di kawasan pesisir yang baru memulai program SPAB.',
      institution: 'Dinas Pendidikan Kab. Jember',
      educationLevel: 'SMP/Sederajat',
      level: 'TANGGAP',
      active: true,
      certificate: const PrabencanaFileInfo(
        available: false,
        name: 'Sertifikat SPAB',
      ),
      documents: const <PrabencanaDocument>[],
    ),
    PrabencanaSpab(
      id: 3,
      subdistrict: 'Kaliwates',
      village: 'Kelurahan Kepatihan',
      name: 'SDN Kepatihan 1',
      address: 'Jl. Gajah Mada No. 20, Kepatihan',
      description: 'Sekolah dasar dengan program rutin simulasi gempa bumi.',
      youtubeUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      institution: 'Dinas Pendidikan Kab. Jember',
      educationLevel: 'SD/Sederajat',
      level: 'TANGGUH',
      active: false,
      implementationDate: '2025-04-15',
      certificate: const PrabencanaFileInfo(
        available: true,
        name: 'Sertifikat SPAB SDN Kepatihan 1',
        number: 'SPAB-DUMMY/2024/003',
        date: '2024-05-10',
        validFrom: '2024-05-10',
        validUntil: '2025-05-10',
        format: 'PDF',
        size: '470 KB',
      ),
      participants: const PrabencanaParticipants(
        siswa: 210,
        guru: 18,
        tendik: 8,
      ),
      documents: const <PrabencanaDocument>[
        PrabencanaDocument(
          name: 'Sertifikat scan',
          kind: 'Dokumen pendukung',
          uploaded: '2024-05-12',
          size: '1,1 MB',
        ),
      ],
    ),
  ];

  static final List<PrabencanaActivity> activities = <PrabencanaActivity>[
    const PrabencanaActivity(
      id: 1,
      program: PrabencanaProgram.spab,
      refId: 2,
      name: 'Simulasi SPAB',
      date: '2026-12-02',
      time: '09:00',
      status: PrabencanaStatus.scheduled,
      location: 'SMPN 2 Pantai, Ambulu',
      description: 'Simulasi gempa bumi dan evakuasi ke titik kumpul.',
      documents: 0,
      type: 'Simulasi',
    ),
    const PrabencanaActivity(
      id: 2,
      program: PrabencanaProgram.destana,
      refId: 1,
      name: 'Pelatihan Destana',
      date: '2026-12-06',
      time: '08:00',
      status: PrabencanaStatus.scheduled,
      location: 'Balai Desa Wonoasri',
      description: 'Pelatihan relawan desa tangguh bencana.',
      documents: 0,
      type: 'Pelatihan',
    ),
    const PrabencanaActivity(
      id: 3,
      program: PrabencanaProgram.kencana,
      refId: 1,
      name: 'Simulasi Evakuasi Banjir',
      date: '2026-02-12',
      time: '09:00',
      status: PrabencanaStatus.ongoing,
      location: 'Balai Kecamatan Tempurejo',
      description: 'Simulasi evakuasi mandiri warga kawasan sungai.',
      documents: 2,
      participants: 60,
      officer: 'Rina Wulandari',
      type: 'Simulasi',
    ),
    const PrabencanaActivity(
      id: 4,
      program: PrabencanaProgram.destana,
      refId: 1,
      name: 'Simulasi evakuasi mandiri',
      date: '2026-08-13',
      time: '08:00',
      status: PrabencanaStatus.completed,
      location: 'Lapangan Desa Wonoasri',
      description: 'Simulasi evakuasi mandiri warga menuju titik kumpul.',
      result: 'Seluruh peserta mencapai titik kumpul kurang dari 15 menit.',
      participants: 58,
      volunteers: 12,
      officer: 'Rina Wulandari',
      documents: 3,
      type: 'Simulasi',
    ),
    const PrabencanaActivity(
      id: 5,
      program: PrabencanaProgram.destana,
      refId: 1,
      name: 'Pemetaan jalur evakuasi',
      date: '2026-06-18',
      time: '09:00',
      status: PrabencanaStatus.completed,
      location: 'Dusun Krajan',
      description: 'Pemetaan jalur evakuasi bersama relawan desa.',
      result: 'Empat jalur evakuasi terpetakan.',
      participants: 24,
      volunteers: 8,
      officer: 'Rina Wulandari',
      documents: 2,
      type: 'Pemetaan',
    ),
    const PrabencanaActivity(
      id: 6,
      program: PrabencanaProgram.destana,
      refId: 1,
      name: 'Pelatihan pertolongan pertama',
      date: '2026-04-22',
      time: '08:30',
      status: PrabencanaStatus.completed,
      location: 'Balai Desa Wonoasri',
      description: 'Pelatihan P3K bagi relawan.',
      participants: 26,
      volunteers: 10,
      officer: 'Dimas Pratama',
      documents: 1,
      type: 'Pelatihan',
    ),
    const PrabencanaActivity(
      id: 7,
      program: PrabencanaProgram.spab,
      refId: 1,
      name: 'Simulasi gempa bumi sekolah',
      date: '2025-10-02',
      time: '08:00',
      status: PrabencanaStatus.completed,
      location: 'SMAN 1 Tempurejo',
      description: 'Simulasi gempa dan evakuasi ke lapangan upacara.',
      result: 'Evakuasi selesai dalam 6 menit.',
      officer: 'Dimas Pratama',
      documents: 2,
      type: 'Simulasi',
      spabParticipants: PrabencanaParticipants(
        siswa: 120,
        guru: 14,
        tendik: 6,
      ),
      participants: 140,
    ),
    const PrabencanaActivity(
      id: 8,
      program: PrabencanaProgram.pestana,
      refId: 1,
      name: 'Sosialisasi mitigasi pesantren',
      date: '2026-03-10',
      time: '13:00',
      status: PrabencanaStatus.cancelled,
      location: 'PP. Al-Hidayah Wonoasri',
      description: 'Dibatalkan karena cuaca ekstrem.',
      officer: 'Rina Wulandari',
      documents: 0,
      type: 'Sosialisasi',
    ),
    const PrabencanaActivity(
      id: 9,
      program: PrabencanaProgram.pestana,
      refId: 2,
      name: 'Latihan evakuasi santri',
      date: '2026-01-25',
      time: '15:00',
      status: PrabencanaStatus.completed,
      location: 'PP. Nurul Huda',
      description: 'Latihan evakuasi di lingkungan asrama.',
      participants: 80,
      officer: 'Dimas Pratama',
      documents: 1,
      type: 'Latihan',
    ),
  ];

  static final List<PrabencanaNotification> notifications =
      <PrabencanaNotification>[
    PrabencanaNotification(
      id: 1,
      category: 'Agenda',
      title: 'Pengingat agenda',
      body: 'Simulasi SPAB di SMPN 2 Pantai, 2 Des 2026 pukul 09:00.',
      time: '2 jam lalu',
      read: false,
      activityId: 1,
    ),
    PrabencanaNotification(
      id: 2,
      category: 'Jadwal',
      title: 'Perubahan jadwal',
      body: 'Sosialisasi mitigasi pesantren dibatalkan.',
      time: 'Kemarin',
      read: false,
      activityId: 8,
    ),
    PrabencanaNotification(
      id: 3,
      category: 'Dokumen',
      title: 'Dokumen tersedia',
      body: 'Sertifikat SPAB SMAN 1 Tempurejo dapat diunduh.',
      time: '2 hari lalu',
      read: true,
    ),
    PrabencanaNotification(
      id: 4,
      category: 'Tindak Lanjut',
      title: 'Dokumentasi belum lengkap',
      body: 'Pelatihan pertolongan pertama belum memiliki laporan kegiatan.',
      time: '3 hari lalu',
      read: true,
      activityId: 6,
    ),
  ];

  static int _nextActivityId = 10;

  static DateTime get today => DateTime.now();

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String formatDate(String? value) {
    if (value == null || value.isEmpty) return 'Belum tersedia';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    const months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }

  static String programName(String program, int id) {
    switch (program) {
      case PrabencanaProgram.destana:
        final destanaMatch = destanas.where((item) => item.id == id);
        return destanaMatch.isEmpty ? '-' : destanaMatch.first.village;
      case PrabencanaProgram.kencana:
        final kencanaMatch = kencanas.where((item) => item.id == id);
        return kencanaMatch.isEmpty ? '-' : 'Kec. ${kencanaMatch.first.subdistrict}';
      case PrabencanaProgram.pestana:
        final pestanaMatch = pestanas.where((item) => item.id == id);
        return pestanaMatch.isEmpty ? '-' : pestanaMatch.first.name;
      case PrabencanaProgram.spab:
        final spabMatch = spabs.where((item) => item.id == id);
        return spabMatch.isEmpty ? '-' : spabMatch.first.name;
      default:
        return '-';
    }
  }

  static void addActivity({
    required String program,
    required int refId,
    required String name,
    required String date,
    required String? time,
    required String status,
    required String location,
    required String description,
    String? result,
    int? participants,
    int? volunteers,
    required int documents,
    String? type,
    PrabencanaParticipants? spabParticipants,
  }) {
    activities.insert(
      0,
      PrabencanaActivity(
        id: _nextActivityId++,
        program: program,
        refId: refId,
        name: name,
        date: date,
        time: time,
        status: status,
        location: location,
        description: description,
        result: result,
        participants: participants,
        volunteers: volunteers,
        officer: userName,
        documents: documents,
        type: type,
        spabParticipants: spabParticipants,
      ),
    );
  }
}
