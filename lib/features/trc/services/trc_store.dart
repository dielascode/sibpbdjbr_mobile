import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/trc_models.dart';

import 'package:dio/dio.dart' hide FormData;

import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const String trcPusdalopsPhone = String.fromEnvironment('PUSDALOPS_PHONE');
const String trcOperatorName = 'Petugas TRC (Contoh)';

class TrcStore extends GetxController {
  final ApiService _apiService;
  final StorageService _storageService;

  TrcStore({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;
  final GetStorage _storage = GetStorage();

  final RxBool logged = false.obs;
  final RxBool online = true.obs;
  final RxBool failNextSend = false.obs;
  final RxBool loadingLocation = false.obs;
  final Rxn<Position> currentPosition = Rxn<Position>();
  final RxString profilePhotoPath = ''.obs;
  final RxList<TrcTask> tasks = <TrcTask>[].obs;
  final RxList<TrcHistory> history = <TrcHistory>[].obs;
  final RxList<TrcNotification> notifications = <TrcNotification>[].obs;
  final RxList<TrcOutboxItem> outbox = <TrcOutboxItem>[].obs;
  final RxBool isLoggingIn = false.obs;
  final RxMap<String, dynamic> userData = <String, dynamic>{}.obs;
  final RxBool isLoadingAssignments = false.obs;
  final RxBool assignmentsLoadFailed = false.obs;
  final availableTrcItems = <Map<String, dynamic>>[].obs;
  final isLoadingTrcItems = false.obs;


  Future<bool>? _assignmentsRequest;

  Future<bool> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      showMessage('Email dan password wajib diisi.');
      return false;
    }

    try {
      isLoggingIn.value = true;

      final response = await _apiService.post(
        '/trc/login',
        data: {
          'email': email.trim(),
          'password': password,
          'device_name': 'TRC Mobile',
        },
      );

      final data = Map<String, dynamic>.from(response.data);

      final token = data['token']?.toString();
      final user = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'])
          : <String, dynamic>{};

      if (token == null || token.isEmpty) {
        throw Exception('Token login tidak ditemukan.');
      }

      // TRC hanya boleh masuk menggunakan akun dengan role trc.
      if (user['role']?.toString() != 'trc') {
        showMessage('Akun ini bukan akun petugas TRC.');
        return false;
      }

      // Simpan token Sanctum.
      await _storageService.saveToken(token);

      // Simpan informasi pengguna.
      userData.assignAll(user);

      logged.value = true;

      // Kosongkan data contoh sebelum mengambil data asli dari Laravel.
      // Kosongkan data sebelumnya sebelum masuk dashboard.
    tasks.clear();
    _refreshAndSave();

    // Login selesai. Pemuatan penugasan dilakukan oleh dashboard.
    return true;
    } on DioException catch (e) {
      final responseData = e.response?.data;

      String message = 'Gagal menghubungkan ke server.';

      if (responseData is Map) {
        message = responseData['message']?.toString() ?? message;

        final errors = responseData['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            message = firstError.first.toString();
          }
        }
      } else if (e.message != null) {
        message = e.message!;
      }

      showMessage(message);
      return false;
    } catch (e) {
      showMessage(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      isLoggingIn.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/logout');
    } catch (_) {
      // Token tetap dihapus meskipun server tidak dapat dihubungi.
    }

    await _storageService.removeToken();

    userData.clear();
    logged.value = false;
  }

  Future<bool> loadAssignments() {
  // Jika permintaan sebelumnya masih berjalan, gunakan permintaan itu.
  if (_assignmentsRequest != null) {
    return _assignmentsRequest!;
  }

  final Future<bool> request = _loadAssignments();
  _assignmentsRequest = request;

  return request.whenComplete(() {
    if (identical(_assignmentsRequest, request)) {
      _assignmentsRequest = null;
    }
  });
}


  Future<bool> _loadAssignments() async {
    isLoadingAssignments.value = true;
    assignmentsLoadFailed.value = false;

    try {
      final response = await _apiService.get('/trc/assignments');

      final dynamic responseData = response.data;

      if (responseData is! Map) {
        throw Exception('Format respons penugasan tidak valid.');
      }

      final dynamic data = responseData['data'];

      if (data is! Map || data['data'] is! List) {
        throw Exception('Daftar penugasan tidak ditemukan.');
      }

      final List<dynamic> assignments = data['data'] as List<dynamic>;

      final List<TrcTask> apiTasks = assignments
          .whereType<Map>()
          .map(
            (Map item) => TrcTask.fromApiJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();

      tasks.assignAll(apiTasks);

      _refreshAndSave();

      return true;
    } on DioException catch (e) {
      assignmentsLoadFailed.value = true;

      final dynamic responseData = e.response?.data;

      String message = 'Gagal mengambil daftar penugasan.';

      if (responseData is Map) {
        message = responseData['message']?.toString() ?? message;
      } else if (e.message != null) {
        message = e.message!;
      }

      showMessage(message);
      return false;
    } catch (e) {
      assignmentsLoadFailed.value = true;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );

      return false;
    } finally {
      isLoadingAssignments.value = false;
    }
  }

  int get unreadCount =>
      notifications.where((TrcNotification n) => !n.read).length;
  int get pendingCount => outbox
      .where((TrcOutboxItem o) => o.status != 'Berhasil Tersinkronisasi')
      .length;

  @override
  void onInit() {
    super.onInit();
    _restore();

    // Jika token login masih tersimpan, ambil penugasan terbaru dari Laravel.
    if (logged.value) {
      loadAssignments();
    }
  }

  void _restore() {
    final List<dynamic>? savedOutbox = _storage.read<List<dynamic>>(
      'trc_outbox',
    );

    tasks.clear();
    history.clear();
    notifications.clear();
    outbox.assignAll(
      savedOutbox == null
          ? <TrcOutboxItem>[]
          : savedOutbox.whereType<Map>().map(
              (Map e) => TrcOutboxItem.fromJson(Map<String, dynamic>.from(e)),
            ),
    );
    profilePhotoPath.value = _storage.read<String>('trc_profile_photo') ?? '';

    // Session login deliberately is not restored in this demonstration build.
    logged.value = _storageService.isLoggedIn;
    _persistAll();
  }

  String _ago(int minutes) =>
      DateTime.now().subtract(Duration(minutes: minutes)).toIso8601String();

  TrcNeed _need(
    String id,
    String category,
    String name,
    int quantity,
    String unit,
    String reason,
    String status, {
    int? approved,
    int? prepared,
    int? received,
    String? note,
    String? followUp,
    int logMinutesAgo = 40,
  }) {
    return TrcNeed(
      id: id,
      category: category,
      name: name,
      quantity: quantity,
      unit: unit,
      reason: reason,
      priority: 'Tinggi',
      status: status,
      approved: approved,
      prepared: prepared,
      received: received,
      note: note,
      followUp: followUp,
      logs: <Map<String, dynamic>>[
        <String, dynamic>{'status': status, 'at': _ago(logMinutesAgo)},
      ],
    );
  }

  List<TrcTask> _seedTasks() => <TrcTask>[
    TrcTask(
      no: 'LP-260930-018',
      assignmentNo: 'ST-260930-041',
      type: 'Banjir',
      village: 'Yosorati',
      district: 'Sumberbaru',
      address: 'Dusun Krajan RT 03 RW 02, Desa Yosorati, Kec. Sumberbaru',
      latitude: -8.1562,
      longitude: 113.3891,
      accuracy: '± 15 m (laporan warga)',
      receivedAt: _ago(30),
      assignedAt: _ago(8),
      assigner: 'Pusdalops BPBD (contoh)',
      priority: 'Tinggi',
      instruction: 'Prioritaskan evakuasi lansia dan balita di RT 03. Perahu karet tersedia di Posko Sumberbaru.',
      state: -1,
      needs: <TrcNeed>[
        _need(
          'n1',
          'Peralatan',
          'Perahu karet',
          2,
          'unit',
          'Genangan 40–70 cm, akses roda empat terputus.',
          TrcNeedStatus.prepared,
          approved: 1,
          prepared: 1,
          received: 0,
          note: 'Disetujui 1 dari 2 unit karena ketersediaan.',
          followUp: 'Menunggu distribusi dari Logistik.',
        ),
        _need(
          'n2',
          'Peralatan',
          'Pelampung',
          10,
          'buah',
          'Evakuasi lansia dan anak.',
          TrcNeedStatus.approved,
          approved: 10,
          prepared: 0,
          received: 0,
          followUp: 'Menunggu penyiapan oleh Logistik.',
        ),
        _need(
          'n3',
          'Logistik',
          'Peralatan P3K',
          3,
          'set',
          'Antisipasi korban luka ringan.',
          TrcNeedStatus.waitingApproval,
          followUp: 'Diteruskan ke Logistik, menunggu keputusan.',
        ),
        _need(
          'n4',
          'Komunikasi',
          'Radio HT',
          2,
          'unit',
          'Sinyal seluler lemah di RT 03.',
          TrcNeedStatus.identified,
          logMinutesAgo: 5,
          followUp: 'Diidentifikasi tim lapangan.',
        ),
      ],
      impactStatus: 'Sementara',
      impact: <String, dynamic>{
        'kk': 86,
        'jiwa': 312,
        'meninggal': 0,
        'luka': 2,
        'hilang': null,
        'selamat': null,
        'lansia': 18,
        'anak': 64,
        'balita': 21,
        'disabilitas': null,
        'hamil': null,
        'rr': null,
        'rs': 12,
        'rb': null,
        'fasum': 'Musala, jalan desa',
        'infra': 'Jembatan kecil terendam',
        'pengungsi': null,
        'lokPengungsi': null,
        'mendesak': 'Evakuasi lansia dan balita',
      },
      initialCondition: <String, dynamic>{
        'summary': 'Genangan 40–70 cm, arus sedang',
        'chronology': 'Hujan deras sejak sore menyebabkan luapan sungai. Air mulai masuk permukiman sekitar pukul 05.30 dan terus naik.',
        'time': _ago(95),
        'source': 'Laporan warga melalui Pusdalops',
        'weather': 'Hujan sedang, mendung',
        'environment': 'Permukiman padat dekat sungai',
        'access': 'Jalan desa tergenang, kendaraan roda empat belum dapat masuk RT 03',
        'terrain': 'Dataran rendah',
        'community': 'Warga panik sebagian, sebagian bertahan di lantai atas',
        'potential': 'Debit air dapat naik kembali jika hujan berlanjut',
        'special': <Map<String, String>>[
          <String, String>{
            'label': 'Tinggi genangan',
            'value': '40–70 cm (perkiraan)',
          },
          <String, String>{
            'label': 'Arah/kekuatan arus',
            'value': 'Sedang, dari timur',
          },
          <String, String>{
            'label': 'Sumber luapan',
            'value': 'Sungai di sisi timur dusun',
          },
        ],
      },
    ),
    TrcTask(
      no: 'LP-260930-017',
      assignmentNo: 'ST-260930-040',
      type: 'Tanah longsor',
      village: 'Kemiri',
      district: 'Panti',
      address: 'Jalan penghubung Dusun Kemiri, Desa Kemiri, Kec. Panti',
      latitude: -8.1013,
      longitude: 113.5497,
      accuracy: '± 40 m (perkiraan)',
      receivedAt: _ago(70),
      assignedAt: _ago(25),
      assigner: 'Pusdalops BPBD (contoh)',
      priority: 'Sedang',
      instruction:
          'Pastikan tidak ada korban tertimbun, amankan jalur dari kendaraan.',
      state: -1,
      impactStatus: 'Perlu diperbarui',
      impact: <String, dynamic>{
        'kk': 6,
        'jiwa': 22,
        'meninggal': null,
        'luka': null,
        'hilang': null,
        'selamat': null,
        'lansia': null,
        'anak': null,
        'balita': null,
        'disabilitas': null,
        'hamil': null,
        'rr': null,
        'rs': null,
        'rb': 1,
        'fasum': null,
        'infra': 'Jalan tertutup material',
        'pengungsi': null,
        'lokPengungsi': null,
        'mendesak': null,
      },
      initialCondition: <String, dynamic>{
        'summary': 'Material longsor menutup jalan, longsor susulan berpotensi',
        'chronology': 'Longsoran tebing setelah hujan lebat menutup sebagian badan jalan dan mengenai satu rumah.',
        'time': _ago(110),
        'source': 'Perangkat desa',
        'weather': 'Gerimis',
        'environment': 'Lereng perbukitan',
        'access': 'Jalan tertutup sebagian',
        'terrain': 'Lereng curam',
        'community': 'Warga sekitar mengungsi mandiri',
        'potential': 'Longsor susulan masih mungkin terjadi',
        'special': <Map<String, String>>[
          <String, String>{
            'label': 'Volume material',
            'value': 'Belum terukur',
          },
          <String, String>{
            'label': 'Retakan tanah',
            'value': 'Ada di atas tebing (laporan)',
          },
          <String, String>{
            'label': 'Rumah tertimbun',
            'value': '1 rumah, penghuni dilaporkan selamat',
          },
        ],
      },
    ),
    TrcTask(
      no: 'LP-260930-016',
      assignmentNo: 'ST-260930-039',
      type: 'Angin kencang',
      village: 'Sumberejo',
      district: 'Ambulu',
      address: 'Dusun Curah Nongko, Desa Sumberejo, Kec. Ambulu',
      latitude: -8.3586,
      longitude: 113.6075,
      accuracy: '± 25 m',
      receivedAt: _ago(150),
      assignedAt: _ago(120),
      assigner: 'Pusdalops BPBD (contoh)',
      priority: 'Sedang',
      instruction:
          'Data kerusakan rumah dan atap, koordinasikan dengan perangkat desa.',
      state: 1,
      logs: <Map<String, dynamic>>[
        <String, dynamic>{'step': 0, 'at': _ago(110), 'by': trcOperatorName},
        <String, dynamic>{'step': 1, 'at': _ago(100), 'by': trcOperatorName},
      ],
      impactStatus: 'Sementara',
      impact: <String, dynamic>{
        'kk': 14,
        'jiwa': 51,
        'meninggal': 0,
        'luka': 1,
        'hilang': 0,
        'selamat': null,
        'lansia': null,
        'anak': null,
        'balita': null,
        'disabilitas': null,
        'hamil': null,
        'rr': 6,
        'rs': 3,
        'rb': null,
        'fasum': null,
        'infra': null,
        'pengungsi': null,
        'lokPengungsi': null,
        'mendesak': null,
      },
      initialCondition: <String, dynamic>{
        'summary': 'Atap rumah terbang, rumah rusak ringan hingga sedang',
        'chronology':
            'Angin kencang disertai hujan merusak atap beberapa rumah.',
        'time': _ago(190),
        'source': 'Laporan warga',
        'weather': 'Angin kencang, hujan',
        'environment': 'Permukiman dan kebun',
        'access': 'Dapat dilalui',
        'terrain': 'Datar',
        'community': 'Kondusif',
        'potential': 'Angin susulan',
        'special': <Map<String, String>>[
          <String, String>{
            'label': 'Kerusakan atap',
            'value': '9 rumah (sementara)',
          },
          <String, String>{'label': 'Pohon tumbang', 'value': 'Beberapa titik'},
          <String, String>{
            'label': 'Jaringan listrik',
            'value': 'Belum terverifikasi',
          },
        ],
      },
    ),
    TrcTask(
      no: 'LP-260930-015',
      assignmentNo: 'ST-260930-038',
      type: 'Pohon tumbang',
      village: 'Kaliwates',
      district: 'Kaliwates',
      address: 'Jl. (nama jalan belum terverifikasi), Kel. Kaliwates',
      receivedAt: _ago(200),
      assignedAt: _ago(15),
      assigner: 'Pusdalops BPBD (contoh)',
      priority: 'Rendah',
      instruction: 'Verifikasi titik lokasi terlebih dahulu bersama pelapor.',
      state: -1,
      impactStatus: 'Sementara',
      impact: <String, dynamic>{
        'kk': null,
        'jiwa': null,
        'meninggal': null,
        'luka': null,
        'hilang': null,
        'selamat': null,
        'lansia': null,
        'anak': null,
        'balita': null,
        'disabilitas': null,
        'hamil': null,
        'rr': null,
        'rs': null,
        'rb': null,
        'fasum': null,
        'infra': null,
        'pengungsi': null,
        'lokPengungsi': null,
        'mendesak': null,
      },
      initialCondition: <String, dynamic>{
        'summary': 'Pohon menutup lajur jalan',
        'chronology': 'Pohon besar tumbang menutup satu lajur jalan.',
        'time': _ago(210),
        'source': 'Telepon warga',
        'weather': 'Cerah berangin',
        'environment': 'Jalan perkotaan',
        'access': 'Satu lajur tertutup',
        'terrain': 'Datar',
        'community': 'Lalu lintas melambat',
        'potential': 'Kabel listrik mungkin tertimpa',
        'special': <Map<String, String>>[
          <String, String>{'label': 'Jenis pohon', 'value': 'Belum diketahui'},
          <String, String>{
            'label': 'Kabel listrik',
            'value': 'Belum terverifikasi',
          },
          <String, String>{'label': 'Lajur tertutup', 'value': '1 lajur'},
        ],
      },
    ),
  ];

  List<TrcHistory> _seedHistory() => <TrcHistory>[
    const TrcHistory(
      no: 'LP-260929-012',
      type: 'Banjir',
      place: 'Sumberbaru',
      district: 'Sumberbaru',
      date: '2026-09-30',
      duration: '3j 10m',
      status: 'Selesai Terverifikasi',
    ),
    const TrcHistory(
      no: 'LP-260929-009',
      type: 'Angin kencang',
      place: 'Ambulu',
      district: 'Ambulu',
      date: '2026-09-29',
      duration: '2j 25m',
      status: 'Selesai Terverifikasi',
    ),
    const TrcHistory(
      no: 'LP-260928-007',
      type: 'Pohon tumbang',
      place: 'Kaliwates',
      district: 'Kaliwates',
      date: '2026-09-28',
      duration: '1j 40m',
      status: 'Selesai Terverifikasi',
    ),
    const TrcHistory(
      no: 'LP-260926-004',
      type: 'Tanah longsor',
      place: 'Arjasa',
      district: 'Arjasa',
      date: '2026-09-26',
      duration: '5j 12m',
      status: 'Diserahterimakan',
    ),
    const TrcHistory(
      no: 'LP-260925-002',
      type: 'Kebakaran',
      place: 'Patrang',
      district: 'Patrang',
      date: '2026-09-25',
      duration: '1j 55m',
      status: 'Perlu Perbaikan',
    ),
  ];

  List<TrcNotification> _seedNotifications() => <TrcNotification>[
    TrcNotification(
      id: 'a',
      category: 'Penugasan',
      title: 'Penugasan baru: Banjir – Sumberbaru',
      body: 'LP-260930-018 ditugaskan kepada Regu Alpha. Prioritas tinggi.',
      at: _ago(8),
      read: false,
      routeName: TrcRoutes.detail,
      taskNo: 'LP-260930-018',
    ),
    TrcNotification(
      id: 'b',
      category: 'Pusdalops',
      title: 'Catatan Pusdalops',
      body: 'Prioritaskan evakuasi lansia dan balita di RT 03.',
      at: _ago(7),
      read: false,
      routeName: TrcRoutes.detail,
      taskNo: 'LP-260930-018',
    ),
    TrcNotification(
      id: 'c',
      category: 'Kebutuhan',
      title: 'Kebutuhan disetujui sebagian',
      body: 'Perahu karet: diajukan 2, disetujui 1 unit.',
      at: _ago(20),
      read: false,
      routeName: TrcRoutes.needs,
      taskNo: 'LP-260930-018',
    ),
    TrcNotification(
      id: 'd',
      category: 'Penugasan',
      title: 'Penugasan baru: Tanah longsor – Panti',
      body: 'LP-260930-017 menunggu konfirmasi Anda.',
      at: _ago(25),
      read: true,
      routeName: TrcRoutes.detail,
      taskNo: 'LP-260930-017',
    ),
    TrcNotification(
      id: 'e',
      category: 'Laporan',
      title: 'Permintaan revisi laporan',
      body: 'LP-260925-002: lengkapi data jumlah warga ditangani.',
      at: _ago(600),
      read: false,
      routeName: TrcRoutes.historyDetail,
      taskNo: 'LP-260925-002',
    ),
    TrcNotification(
      id: 'f',
      category: 'Laporan',
      title: 'Laporan akhir terverifikasi',
      body: 'LP-260929-012 telah diverifikasi.',
      at: _ago(900),
      read: true,
      routeName: TrcRoutes.historyDetail,
      taskNo: 'LP-260929-012',
    ),
    TrcNotification(
      id: 'g',
      category: 'Lainnya',
      title: 'Informasi cuaca',
      body: 'Potensi hujan lebat di wilayah selatan Jember (contoh).',
      at: _ago(1200),
      read: true,
      routeName: TrcRoutes.dashboard,
    ),
  ];

  void _persistAll() {
    _storage.write('trc_tasks', tasks.map((TrcTask e) => e.toJson()).toList());
    _storage.write(
      'trc_history',
      history.map((TrcHistory e) => e.toJson()).toList(),
    );
    _storage.write(
      'trc_notifications',
      notifications.map((TrcNotification e) => e.toJson()).toList(),
    );
    _storage.write(
      'trc_outbox',
      outbox.map((TrcOutboxItem e) => e.toJson()).toList(),
    );
  }

  TrcTask task(String? taskNo) {
    for (final TrcTask item in tasks) {
      if (item.no == taskNo) return item;
    }
    throw StateError('Tugas TRC tidak ditemukan: $taskNo');
  }

  String stateLabel(TrcTask task) {
    if (task.state < 0) return 'Tugas Baru';
    if (task.state >= 0 && task.state < TrcTaskSteps.all.length)
      return TrcTaskSteps.all[task.state];
    return 'Selesai';
  }

  List<TrcHistory> get allHistory {
    final List<TrcHistory> completed = tasks
        .where((TrcTask t) => t.state == 6)
        .map((TrcTask t) {
          final String date = t.logs.isNotEmpty
              ? (t.logs.last['at']?.toString() ??
                        DateTime.now().toIso8601String())
                    .substring(0, 10)
              : DateTime.now().toIso8601String().substring(0, 10);
          return TrcHistory(
            no: t.no,
            type: t.type,
            place: t.village,
            district: t.district,
            date: date,
            duration: 'Baru selesai',
            status: 'Selesai Terverifikasi',
          );
        })
        .toList();
    return <TrcHistory>[...completed, ...history];
  }

  void setLogged(bool value) => logged.value = value;
  void setProfilePhoto(String path) {
  profilePhotoPath.value = path;
  _storage.write('trc_profile_photo', path);
}

  void showMessage(String message) {
    Get.snackbar(
      '',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(14),
      backgroundColor: TrcPalette.navy,
      colorText: const Color(0xFFFFFFFF),
      duration: const Duration(seconds: 3),
      titleText: const SizedBox.shrink(),
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _refreshAndSave() {
    tasks.refresh();
    _persistAll();
  }

  void updateNeed(
    String taskNo,
    TrcNeed need,
    String status, {
    int? approved,
    int? prepared,
    int? received,
    String? note,
    String? followUp,
    String? logNote,
  }) {
    need.status = status;
    if (approved != null) need.approved = approved;
    if (prepared != null) need.prepared = prepared;
    if (received != null) need.received = received;
    if (note != null) need.note = note;
    if (followUp != null) need.followUp = followUp;
    need.logs.add(<String, dynamic>{
      'status': status,
      'at': DateTime.now().toIso8601String(),
      if (logNote != null) 'note': logNote,
    });
    _refreshAndSave();
  }

  void addNeed(String taskNo, TrcNeed need) {
    task(taskNo).needs.add(need);
    _refreshAndSave();
  }

  
void addUpdate(String taskNo, Map<String, dynamic> update) {
  task(taskNo).updates.insert(0, update);
  _refreshAndSave();
}

Future<bool> submitSituationReport({
  required String taskNo,
  required String situation,
  String? impactUpdate,
  String? handlingUpdate,
  String? obstacles,
  required Map<String, dynamic> reportData,
  required List<Map<String, dynamic>> photos,
}) async {
  try {
    final TrcTask target = task(taskNo);
    final String? assignmentId = target.assignmentId;

    if (assignmentId == null || assignmentId.isEmpty) {
      showMessage('ID penugasan tidak ditemukan. Muat ulang tugas.');
      return false;
    }

    if (situation.trim().isEmpty) {
      showMessage('Situasi lapangan wajib diisi.');
      return false;
    }

    final Position? position = await getCurrentLocation();

    

final response = await _apiService.postMultipartFiles(
  '/trc/assignments/$assignmentId/situation-reports',
  fields: {
    'situation': situation.trim(),
    'reported_at': DateTime.now().toIso8601String(),
    'report_data': jsonEncode(reportData),
    'photo_metadata': jsonEncode(
      photos.map((photo) => {
        'caption': photo['caption']?.toString() ?? '',
        'at': photo['at']?.toString(),
        'location': photo['location']?.toString(),
      }).toList(),
    ),
    if (impactUpdate != null && impactUpdate.trim().isNotEmpty)
      'impact_update': impactUpdate.trim(),
    if (handlingUpdate != null && handlingUpdate.trim().isNotEmpty)
      'handling_update': handlingUpdate.trim(),
    if (obstacles != null && obstacles.trim().isNotEmpty)
      'obstacles': obstacles.trim(),
    if (position != null) ...{
      'latitude': position.latitude.toString(),
      'longitude': position.longitude.toString(),
    },
  },
  photos: photos,
);


    if (response.statusCode == 201) {
      showMessage('Update situasi berhasil dikirim ke server.');

      await loadAssignments();

      return true;
    }
    showMessage('Server belum mengonfirmasi penyimpanan laporan.');
    return false;
  } on DioException catch (e) {
    final dynamic responseData = e.response?.data;
    String message = 'Gagal mengirim update situasi.';

    if (responseData is Map) {
      message = responseData['message']?.toString() ?? message;

      final dynamic errors = responseData['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final dynamic firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          message = firstError.first.toString();
        }
      }
    } else if (e.message != null) {
      message = e.message!;
    }

    showMessage(message);
    return false;
  } catch (e) {
    showMessage(
      e.toString().replaceFirst('Exception: ', ''),
    );
    return false;
  }
}

void setReport(String taskNo, Map<String, dynamic> report) {
  task(taskNo).report = report;
  _refreshAndSave();
}
Future<List<Map<String, dynamic>>> loadAvailableTrcItems({
  required String category,
  String query = '',
}) async {
  if (!['Logistik', 'Peralatan'].contains(category)) {
    return <Map<String, dynamic>>[];
  }

  try {
    final response = await _apiService.get(
      '/logistik/barang-tersedia',
      queryParameters: {
        'category': category,
        if (query.trim().isNotEmpty) 'q': query.trim(),
      },
    );

    final dynamic responseData = response.data;

    if (responseData is Map &&
        responseData['success'] == true &&
        responseData['data'] is List) {
      return (responseData['data'] as List)
          .whereType<Map>()
          .map(
            (item) => Map<String, dynamic>.from(item),
          )
          .toList();
    }

    return <Map<String, dynamic>>[];
  } catch (e) {
    showMessage('Gagal mengambil daftar barang tersedia.');

    return <Map<String, dynamic>>[];
  }
}

Future<bool> submitResourceRequest({
  required String taskNo,
  required String category,
  required String itemName,
  required int itemId,
  required String quantity,
  required String unit,
  required String priority,
  required String purpose,
  String? location,
  String? neededAt,
  String? note,
  required List<Map<String, dynamic>> photos,
}) async {
  try {
    final TrcTask target = task(taskNo);
    final String? assignmentId = target.assignmentId;

    if (assignmentId == null || assignmentId.isEmpty) {
      showMessage('ID penugasan tidak ditemukan. Muat ulang tugas.');
      return false;
    }

    // Ubah format tanggal dari dd/MM/yyyy HH:mm WIB menjadi ISO.
    String? formattedNeededAt;

    if (neededAt != null && neededAt.trim().isNotEmpty) {
      final List<String> parts = neededAt.trim().split(' ');

      if (parts.length < 2) {
        showMessage('Format waktu kebutuhan tidak valid.');
        return false;
      }

      final List<String> dateParts = parts[0].split('/');
      final List<String> timeParts = parts[1].split(':');

      if (dateParts.length != 3 || timeParts.length != 2) {
        showMessage('Format waktu kebutuhan tidak valid.');
        return false;
      }

      final DateTime selected = DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      formattedNeededAt = selected.toIso8601String();
    }

      final List<Map<String, dynamic>> photoMetadata =
        <Map<String, dynamic>>[];

    for (final Map<String, dynamic> photo in photos) {
      photoMetadata.add(<String, dynamic>{
        'caption': photo['caption']?.toString() ?? '',
        'at': photo['at']?.toString(),
        'location': photo['location']?.toString(),
      });
    }

    final Map<String, dynamic> fields = <String, dynamic>{
      'category': category,
      'item_name': itemName.trim(),
      'item_id': itemId.toString(),
      'quantity': quantity.trim(),
      'unit': unit,
      'priority': priority,
      'purpose': purpose.trim(),
      if (location != null && location.trim().isNotEmpty)
        'location': location.trim(),
      if (formattedNeededAt != null)
        'needed_at': formattedNeededAt,
      if (note != null && note.trim().isNotEmpty)
        'note': note.trim(),
      if (photoMetadata.isNotEmpty)
        'photo_metadata': jsonEncode(photoMetadata),
    };

    final response = await _apiService.postMultipartFiles(
      '/trc/assignments/$assignmentId/resource-requests',
      fields: fields,
      photos: photos,
    );

    if (response.statusCode == 201) {
  final bool assignmentsLoaded = await loadAssignments();

  if (!assignmentsLoaded) {
    showMessage(
      'Pengajuan berhasil dikirim, tetapi daftar kebutuhan gagal diperbarui.',
    );
    return false;
  }

  showMessage('Pengajuan kebutuhan berhasil dikirim ke server.');
  return true;
}

showMessage('Server belum mengonfirmasi penyimpanan pengajuan.');
return false;
  } on DioException catch (e) {
    final dynamic responseData = e.response?.data;
    String message = 'Gagal mengirim pengajuan kebutuhan.';

    if (responseData is Map) {
      message = responseData['message']?.toString() ?? message;

      final dynamic errors = responseData['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final dynamic firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          message = firstError.first.toString();
        }
      }
    } else if (e.message != null) {
      message = e.message!;
    }

    showMessage(message);
    return false;
  } catch (e) {
    showMessage(e.toString().replaceFirst('Exception: ', ''));
    return false;
  }
}
Future<bool> confirmResourceReceipt({
  required String taskNo,
  required TrcNeed need,
  required int receivedQuantity,
  required String receiptNote,
}) async {
  try {
    final TrcTask target = task(taskNo);
    final String? assignmentId = target.assignmentId;

    if (assignmentId == null || assignmentId.isEmpty) {
      showMessage('ID penugasan tidak ditemukan. Muat ulang tugas.');
      return false;
    }

    if (need.id.isEmpty) {
      showMessage('ID permintaan barang tidak ditemukan.');
      return false;
    }

    final int? preparedQuantity = need.prepared;

    if (preparedQuantity == null || preparedQuantity <= 0) {
      showMessage('Jumlah barang yang disiapkan belum tersedia.');
      return false;
    }

    if (receivedQuantity <= 0 || receivedQuantity > preparedQuantity) {
      showMessage(
        'Jumlah diterima harus lebih dari 0 dan tidak boleh melebihi $preparedQuantity ${need.unit}.',
      );
      return false;
    }
    
    final response = await _apiService.patch(
      '/trc/assignments/$assignmentId/resource-requests/${need.id}/receipt',
      data: <String, dynamic>{
        'received_quantity': receivedQuantity,
        'receipt_note': receiptNote,
      },
    );

    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      final bool assignmentsLoaded = await loadAssignments();

      if (!assignmentsLoaded) {
        showMessage(
          'Penerimaan berhasil dicatat, tetapi data kebutuhan gagal diperbarui.',
        );
        return false;
      }

      showMessage('Penerimaan barang berhasil dikonfirmasi.');
      return true;
    }

    showMessage('Server belum mengonfirmasi penerimaan barang.');
    return false;
  } on DioException catch (e) {
    final dynamic responseData = e.response?.data;
    String message = 'Gagal mengonfirmasi penerimaan barang.';

    if (responseData is Map) {
      message = responseData['message']?.toString() ?? message;

      final dynamic errors = responseData['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final dynamic firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          message = firstError.first.toString();
        }
      }
    } else if (e.message != null) {
      message = e.message!;
    }

    showMessage(message);
    return false;
  } catch (e) {
    showMessage(
      e.toString().replaceFirst('Exception: ', ''),
    );
    return false;
  }
}


Future<bool> submitFinalReport({
  required String taskNo,
  required String summary,
  required String finalCondition,
  required String handlingResult,
  required String remainingImpact,
  required String recommendation,
  required String handoverNote,
  required bool handover,
  required List<String> checklist,
  required Map<String, dynamic> reportData,
  required List<Map<String, dynamic>> photos,
}) async {
  try {
    final TrcTask target = task(taskNo);
    final String? assignmentId = target.assignmentId;

    if (assignmentId == null || assignmentId.isEmpty) {
      showMessage('ID penugasan tidak ditemukan. Muat ulang tugas.');
      return false;
    }

    if (summary.trim().isEmpty) {
      showMessage('Ringkasan kegiatan wajib diisi.');
      return false;
    }

    if (checklist.length != 5) {
      showMessage('Checklist laporan akhir tidak lengkap.');
      return false;
    }

    final List<Map<String, dynamic>> photoMetadata =
        <Map<String, dynamic>>[];

    for (final Map<String, dynamic> photo in photos) {
      photoMetadata.add(<String, dynamic>{
        'caption': photo['caption']?.toString() ?? '',
        'at': photo['at']?.toString(),
        'location': photo['location']?.toString(),
      });
    }

    final Map<String, dynamic> fields = <String, dynamic>{
      'summary': summary.trim(),
      'final_condition': finalCondition,
      'handling_result': handlingResult,
      'remaining_impact': remainingImpact,
      'recommendation': recommendation,
      'handover_note': handoverNote,
      'handover': handover ? '1' : '0',
      'checklist': jsonEncode(checklist),
      'report_data': jsonEncode(reportData),
      if (photoMetadata.isNotEmpty)
        'photo_metadata': jsonEncode(photoMetadata),
    };

    final response = await _apiService.postMultipartFiles(
      '/trc/assignments/$assignmentId/final-report',
      fields: fields,
      photos: photos,
    );

    if (response.statusCode == 201) {
      final bool refreshed = await loadAssignments();

      if (refreshed) {
        showMessage('Laporan akhir berhasil dikirim ke server.');
      } else {
        showMessage(
          'Laporan berhasil dikirim, tetapi data terbaru gagal dimuat. '
          'Silakan buka kembali tugas untuk melihat status terbaru.',
        );
      }

      return true;
    }

    showMessage(
      'Server belum mengonfirmasi penyimpanan laporan akhir.',
    );

    return false;
  } on DioException catch (e) {
    final dynamic responseData = e.response?.data;
    String message = 'Gagal mengirim laporan akhir.';

    if (responseData is Map) {
      message = responseData['message']?.toString() ?? message;

      final dynamic errors = responseData['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final dynamic firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          message = firstError.first.toString();
        }
      }
    } else if (e.message != null) {
      message = e.message!;
    }

    const String revisionLimitMessage =
        'Anda hanya bisa melakukan satu kali perbaikan untuk final laporan ini';

    if (message.contains(revisionLimitMessage)) {
      await Get.dialog<void>(
        AlertDialog(
          title: const Text(
            'Batas Perbaikan Laporan',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            revisionLimitMessage,
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            TextButton(
              onPressed: () => Get.back<void>(),
              child: const Text('Tutup'),
            ),
          ],
        ),
        barrierDismissible: false,
      );

      return false;
    }

    showMessage(message);
    return false;
  } catch (e) {
    showMessage(
      e.toString().replaceFirst('Exception: ', ''),
    );
    return false;
  }
}




  Future<bool> advance(String taskNo, int step) async {
    final TrcTask target = task(taskNo);

    // API Laravel saat ini hanya mendukung 4 tahap operasional.
    const Map<int, String> apiStatuses = {
      0: 'accepted',
      1: 'departed',
      2: 'arrived',
      3: 'handling',
    };

    if (!apiStatuses.containsKey(step)) {
      showMessage('Tahapan ini belum tersedia di server.');
      return false;
    }

    // Pastikan ID penugasan berasal dari API.
    final String? assignmentId = target.assignmentId;

    if (assignmentId == null || assignmentId.isEmpty) {
      showMessage('ID penugasan tidak ditemukan. Muat ulang tugas.');
      return false;
    }

    // Tahapan harus berurutan.
    if (step != target.state + 1) {
      showMessage(
        'Tahapan harus dilakukan secara berurutan.',
      );
      return false;
    }

    try {
      Position? position;

      // Ambil GPS ketika anggota TRC tiba di lokasi.
      if (step == 2) {
        position = await getCurrentLocation();
      }

      final Map<String, dynamic> payload = {
        'status': apiStatuses[step],
        if (position != null) ...{
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracy': position.accuracy,
        },
      };

      // Kirim perubahan status ke Laravel.
      await _apiService.patch(
        '/trc/assignments/$assignmentId/status',
        data: payload,
      );

      // Server sudah berhasil memperbarui status.
      target.state = step;
      _refreshAndSave();

      // Ambil ulang data agar riwayat dan status terbaru tampil.
      await loadAssignments();

      showMessage('Status penugasan berhasil diperbarui.');
      return true;
    } on DioException catch (e) {
      final dynamic responseData = e.response?.data;

      String message = 'Gagal memperbarui status penugasan.';

      if (responseData is Map) {
        message = responseData['message']?.toString() ?? message;

        final dynamic errors = responseData['errors'];

        if (errors is Map && errors.isNotEmpty) {
          final dynamic firstError = errors.values.first;

          if (firstError is List && firstError.isNotEmpty) {
            message = firstError.first.toString();
          }
        }
      } else if (e.message != null) {
        message = e.message!;
      }

      showMessage(message);
      return false;
    } catch (e) {
      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }


  Future<Position?> getCurrentLocation() async {
    loadingLocation.value = true;
    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied)
        permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever)
        return null;
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      currentPosition.value = position;
      return position;
    } catch (_) {
      return null;
    } finally {
      loadingLocation.value = false;
    }
  }

  String? distanceTo(TrcTask target) {
    final Position? position = currentPosition.value;
    if (position == null || !target.hasCoordinates) return null;
    final double meters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      target.latitude!,
      target.longitude!,
    );
    return meters >= 1000
        ? '${(meters / 1000).toStringAsFixed(1)} km'
        : '${meters.round()} m';
  }

  String send(String label, String taskNo) {
    final String id =
        'ob-${DateTime.now().microsecondsSinceEpoch}-${math.Random().nextInt(9999)}';
    final TrcOutboxItem item = TrcOutboxItem(
      id: id,
      label: label,
      taskNo: taskNo,
      status: 'Menunggu Sinkronisasi',
      at: DateTime.now().toIso8601String(),
    );
    outbox.insert(0, item);
    _persistAll();
    if (online.value) _simulateSend(id);
    return id;
  }

  Future<void> _simulateSend(String id) async {
    final int index = outbox.indexWhere((TrcOutboxItem o) => o.id == id);
    if (index < 0) return;
    outbox[index].status = 'Sedang Mengirim';
    outbox.refresh();
    _persistAll();
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final int latest = outbox.indexWhere((TrcOutboxItem o) => o.id == id);
    if (latest < 0) return;
    if (!online.value) {
      outbox[latest].status = 'Menunggu Sinkronisasi';
    } else if (failNextSend.value) {
      outbox[latest].status = 'Gagal Mengirim';
      failNextSend.value = false;
    } else {
      // This is a local demonstration state, not confirmation from a live BPBD API.
      outbox[latest].status = 'Berhasil Tersinkronisasi';
    }
    outbox.refresh();
    _persistAll();
  }

  void setOnline(bool value) {
    online.value = value;
    if (value) {
      for (final TrcOutboxItem item in outbox.where(
        (TrcOutboxItem e) => e.status == 'Menunggu Sinkronisasi',
      )) {
        _simulateSend(item.id);
      }
    }
  }

  void retry(String id) => _simulateSend(id);

  

Future<Map<String, dynamic>> readDraft(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final String storageKey = 'trc_draft_$key';

  final String? saved = prefs.getString(storageKey);

  if (saved != null && saved.isNotEmpty) {
    try {
      final dynamic decoded = jsonDecode(saved);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // Jika data SharedPreferences tidak valid,
      // periksa draft lama di GetStorage.
    }
  }

  final dynamic oldValue = _storage.read<dynamic>(storageKey);

  if (oldValue is Map) {
    final Map<String, dynamic> migrated =
        Map<String, dynamic>.from(oldValue);

    await prefs.setString(
      storageKey,
      jsonEncode(migrated),
    );

    return migrated;
  }

  return <String, dynamic>{};
}

Future<void> saveDraft(
  String key,
  Map<String, dynamic> value,
) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(
    'trc_draft_$key',
    jsonEncode(value),
  );
}

Future<void> removeDraft(String key) async {
  final String storageKey = 'trc_draft_$key';

  final prefs = await SharedPreferences.getInstance();

  await prefs.remove(storageKey);
  await _storage.remove(storageKey);
}



  void markNotificationRead(String id) {
    final int index = notifications.indexWhere(
      (TrcNotification n) => n.id == id,
    );
    if (index >= 0) notifications[index].read = true;
    notifications.refresh();
    _persistAll();
  }

  void markAllNotificationsRead() {
    for (final TrcNotification n in notifications) {
      n.read = true;
    }
    notifications.refresh();
    _persistAll();
  }

  void openHistoryCompleted(String taskNo) {
    final TrcTask target = task(taskNo);
    if (history.any((TrcHistory h) => h.no == taskNo)) return;
    history.insert(
      0,
      TrcHistory(
        no: target.no,
        type: target.type,
        place: target.village,
        district: target.district,
        date: DateTime.now().toIso8601String().substring(0, 10),
        duration: 'Baru selesai',
        status: 'Selesai Terverifikasi',
      ),
    );
    _persistAll();
  }

  void simulateReportStatus(String taskNo, String status) {
    final TrcTask target = task(taskNo);
    final Map<String, dynamic> current = target.report ?? <String, dynamic>{};
    target.report = <String, dynamic>{
      ...current,
      'status': status,
      'at': DateTime.now().toIso8601String(),
    };
    if (status == TrcReportStatus.revision) {
      target.report!['note'] =
          'Lengkapi jumlah warga yang ditangani dan keterangan foto.';
    }
    if (status == TrcReportStatus.completed &&
        target.report?['handover'] != true) {
      target.state = 6;
      target.logs.add(<String, dynamic>{
        'step': 6,
        'at': DateTime.now().toIso8601String(),
        'by': 'Verifikator (simulasi)',
      });
      openHistoryCompleted(taskNo);
    }
    _refreshAndSave();
  }

  String googleMapsView(TrcTask target) =>
      'https://www.google.com/maps/search/?api=1&query=${target.latitude},${target.longitude}';
  String googleMapsNavigation(TrcTask target) =>
      'https://www.google.com/maps/dir/?api=1&destination=${target.latitude},${target.longitude}&travelmode=driving';

  String formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return 'Belum diketahui';
    final DateTime? date = DateTime.tryParse(iso)?.toLocal();
    if (date == null) return 'Belum diketahui';
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} WIB';
  }

  String formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return 'Belum diketahui';
    final DateTime? date = DateTime.tryParse(iso)?.toLocal();
    if (date == null) return iso;
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  String formatDateTime(String? iso) =>
      '${formatDate(iso)} · ${formatTime(iso)}';
}
