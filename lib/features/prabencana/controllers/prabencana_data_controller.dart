import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../models/models.dart';
import '../services/prabencana_program_service.dart';
import '../services/store.dart';
import '../widgets/widgets.dart';

class PrabencanaDataController extends GetxController {
  final PrabencanaProgramService _programService;

  PrabencanaDataController(this._programService);

  final Rx<PrabencanaMasterData> masterData = PrabencanaMasterData.empty().obs;
  final RxList<PrabencanaDestana> destanas = <PrabencanaDestana>[].obs;
  final RxList<PrabencanaKencana> kencanas = <PrabencanaKencana>[].obs;
  final RxList<PrabencanaPestana> pestanas = <PrabencanaPestana>[].obs;
  final RxList<PrabencanaSpab> spabs = <PrabencanaSpab>[].obs;
  final RxList<PrabencanaActivity> localActivities = <PrabencanaActivity>[].obs;
  final RxList<PrabencanaNotification> notifications =
      <PrabencanaNotification>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  int _localActivitySeq = 90000;

  bool get hasLoaded =>
      destanas.isNotEmpty ||
      kencanas.isNotEmpty ||
      pestanas.isNotEmpty ||
      spabs.isNotEmpty ||
      masterData.value.subdistricts.isNotEmpty;

  int get unreadNotificationCount =>
      notifications.where((item) => !item.read).length;

  List<PrabencanaActivity> get activities {
    final map = <String, PrabencanaActivity>{};

    for (final item in kencanas) {
      final act = PrabencanaActivity.fromKencana(item);
      map['${act.program}_${act.refId}_${act.name}'] = act;
    }
    for (final item in spabs) {
      if (item.implementationDate != null &&
          item.implementationDate!.isNotEmpty) {
        final act = PrabencanaActivity.fromSpab(item);
        map['${act.program}_${act.refId}_${act.date}'] = act;
      }
    }
    for (final item in localActivities) {
      map['local_${item.id}'] = item;
    }

    final list = map.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  PrabencanaActivity? findActivityById(int id) {
    final matches = activities.where((a) => a.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  String programName(String program, int id) {
    switch (program) {
      case PrabencanaProgram.destana:
        final match = destanas.where((item) => item.id == id);
        return match.isEmpty ? '-' : match.first.village;
      case PrabencanaProgram.kencana:
        final match = kencanas.where((item) => item.id == id);
        return match.isEmpty ? '-' : 'Kec. ${match.first.subdistrict}';
      case PrabencanaProgram.pestana:
        final match = pestanas.where((item) => item.id == id);
        return match.isEmpty ? '-' : match.first.name;
      case PrabencanaProgram.spab:
        final match = spabs.where((item) => item.id == id);
        return match.isEmpty ? '-' : match.first.name;
      default:
        return '-';
    }
  }

  Future<void> loadAll({bool silent = false}) async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final results = await Future.wait<dynamic>([
        _programService.fetchMasterData(),
        _programService.fetchDestanas(),
        _programService.fetchKencanas(),
        _programService.fetchPestanas(),
        _programService.fetchSpabs(),
      ]);

      masterData.value = results[0] as PrabencanaMasterData;
      destanas.assignAll(results[1] as List<PrabencanaDestana>);
      kencanas.assignAll(results[2] as List<PrabencanaKencana>);
      pestanas.assignAll(results[3] as List<PrabencanaPestana>);
      spabs.assignAll(results[4] as List<PrabencanaSpab>);

      _syncLegacyStoreAndNotifications();
    } catch (e) {
      if (!silent) {
        prabencanaMessage(_parseError(e), error: true);
      }
    } finally {
      isLoading.value = false;
    }
  }

  void _syncLegacyStoreAndNotifications() {
    PrabencanaStore.destanas
      ..clear()
      ..addAll(destanas);
    PrabencanaStore.kencanas
      ..clear()
      ..addAll(kencanas);
    PrabencanaStore.pestanas
      ..clear()
      ..addAll(pestanas);
    PrabencanaStore.spabs
      ..clear()
      ..addAll(spabs);

    final currentActivities = activities;
    PrabencanaStore.activities
      ..clear()
      ..addAll(currentActivities);

    final readIds = notifications.where((n) => n.read).map((n) => n.id).toSet();
    final generated = <PrabencanaNotification>[];
    var seq = 1;

    for (final act in currentActivities.take(5)) {
      final isUpcoming =
          act.status == PrabencanaStatus.scheduled ||
          act.status == PrabencanaStatus.ongoing;
      generated.add(
        PrabencanaNotification(
          id: seq,
          category: isUpcoming ? 'Agenda' : 'Aktivitas',
          title: isUpcoming
              ? 'Jadwal ${act.program}'
              : 'Aktivitas ${act.program} (${act.status})',
          body:
              '${act.name} di ${act.location} (${PrabencanaStore.formatDate(act.date)}).',
          time: PrabencanaStore.formatDate(act.date),
          read: readIds.contains(seq),
          activityId: act.id,
        ),
      );
      seq++;
    }

    for (final d in destanas.where((e) => !e.sk.available).take(3)) {
      generated.add(
        PrabencanaNotification(
          id: seq,
          category: 'Tindak Lanjut',
          title: 'Dokumen SK Destana belum tersedia',
          body:
              'Destana ${d.village} (Kec. ${d.subdistrict}) belum memiliki file SK Ketua.',
          time: 'Terbaru',
          read: readIds.contains(seq),
        ),
      );
      seq++;
    }

    notifications.assignAll(generated);
    PrabencanaStore.notifications
      ..clear()
      ..addAll(generated);
  }

  void markAllNotificationsRead() {
    for (final item in notifications) {
      item.read = true;
    }
    notifications.refresh();
  }

  void markNotificationRead(int id) {
    for (final item in notifications) {
      if (item.id == id) {
        item.read = true;
      }
    }
    notifications.refresh();
  }

  Future<bool> submitOperationalForm({
    required String program,
    int? refId,
    required String name,
    required String date,
    required String status,
    required String location,
    required String description,
    int? subdistrictId,
    int? villageId,
    String? leaderName,
    String? phoneNumber,
    String? address,
    String? institution,
    String? levelEducation,
    String? result,
    int? participants,
    int? volunteers,
    String? type,
    int siswa = 0,
    int guru = 0,
    int tendik = 0,
    String? youtubeUrl,
    String? filePathOrName,
    Uint8List? fileBytes,
    String? fileName,
    String? officerName,
  }) async {
    if (isSubmitting.value) return false;
    isSubmitting.value = true;

    final rawPath = filePathOrName?.trim() ?? '';
    final hasFile =
        (fileBytes != null && fileBytes.isNotEmpty) || rawPath.isNotEmpty;
    final cleanFilePath = (fileBytes == null && rawPath.isNotEmpty)
        ? rawPath
        : null;

    var savedRefId = refId ?? 0;

    try {
      switch (program) {
        case PrabencanaProgram.spab:
          if (refId == null) {
            final created = await _programService.saveSpab(
              subdistrictId: subdistrictId ?? 1,
              villageId: villageId ?? 1,
              name: name,
              address: (address != null && address.isNotEmpty) ? address : location,
              desc: description,
              youtubeUrl: youtubeUrl,
              institution: institution ?? 'dispendikkab',
              levelEducation: levelEducation ?? 'SD',
              status: status,
              tanggalPelaksanaan: date,
              jumlahSiswa: siswa,
              jumlahGuru: guru,
              jumlahTenagaKependidikan: tendik,
              dokumenSpabPath: cleanFilePath,
              dokumenSpabBytes: fileBytes,
              dokumenSpabName: fileName,
            );
            savedRefId = created.id;
          } else {
            final matches = spabs.where((s) => s.id == refId);
            if (matches.isEmpty) {
              prabencanaMessage('Data SPAB tidak ditemukan.', error: true);
              return false;
            }
            final existing = matches.first;
            await _programService.saveSpab(
              id: existing.id,
              subdistrictId: subdistrictId ?? existing.subdistrictId ?? 1,
              villageId: villageId ?? existing.villageId ?? 1,
              name: name.isNotEmpty ? name : existing.name,
              address: (address != null && address.isNotEmpty)
                  ? address
                  : existing.address,
              desc: description,
              youtubeUrl: (youtubeUrl != null && youtubeUrl.isNotEmpty)
                  ? youtubeUrl
                  : existing.youtubeUrl,
              institution: institution ?? existing.institution,
              levelEducation: levelEducation ?? existing.educationLevel,
              status: status,
              tanggalPelaksanaan: date,
              jumlahSiswa: siswa,
              jumlahGuru: guru,
              jumlahTenagaKependidikan: tendik,
              dokumenSpabPath: cleanFilePath,
              dokumenSpabBytes: fileBytes,
              dokumenSpabName: fileName,
            );
          }
          break;

        case PrabencanaProgram.kencana:
          if (refId == null) {
            final created = await _programService.saveKencana(
              subdistrictId: subdistrictId ?? 1,
              activityName: name,
              desc: description,
              status: status,
            );
            savedRefId = created.id;
          } else {
            final matches = kencanas.where((k) => k.id == refId);
            if (matches.isNotEmpty) {
              final existing = matches.first;
              await _programService.saveKencana(
                id: existing.id,
                subdistrictId: subdistrictId ?? existing.subdistrictId ?? 1,
                activityName: name,
                desc: description,
                status: status,
              );
            } else {
              final created = await _programService.saveKencana(
                subdistrictId: subdistrictId ?? refId,
                activityName: name,
                desc: description,
                status: status,
              );
              savedRefId = created.id;
            }
          }
          break;

        case PrabencanaProgram.destana:
          if (refId == null) {
            if (villageId == null) {
              prabencanaMessage('Desa wajib dipilih.', error: true);
              return false;
            }
            final created = await _programService.saveDestana(
              villageId: villageId,
              leaderName: (leaderName != null && leaderName.isNotEmpty)
                  ? leaderName
                  : (officerName ?? 'Ketua Destana'),
              phoneNumber: (phoneNumber != null && phoneNumber.isNotEmpty)
                  ? phoneNumber
                  : '-',
              fileSkPath: cleanFilePath,
              fileSkBytes: fileBytes,
              fileSkName: fileName,
            );
            savedRefId = created.id;
          } else {
            final matches = destanas.where((d) => d.id == refId);
            if (matches.isEmpty || (villageId == null && matches.first.villageId == null)) {
              prabencanaMessage(
                'Data desa pada Destana tidak lengkap.',
                error: true,
              );
              return false;
            }
            final existing = matches.first;
            await _programService.saveDestana(
              id: existing.id,
              villageId: villageId ?? existing.villageId!,
              leaderName: (leaderName != null && leaderName.isNotEmpty)
                  ? leaderName
                  : existing.leader,
              phoneNumber: (phoneNumber != null && phoneNumber.isNotEmpty)
                  ? phoneNumber
                  : existing.phone,
              fileSkPath: cleanFilePath,
              fileSkBytes: fileBytes,
              fileSkName: fileName,
            );
          }
          break;

        case PrabencanaProgram.pestana:
          if (refId == null) {
            if (subdistrictId == null || villageId == null) {
              prabencanaMessage('Kecamatan dan Desa wajib dipilih.', error: true);
              return false;
            }
            final created = await _programService.savePestana(
              subdistrictId: subdistrictId,
              villageId: villageId,
              name: name,
              address: (address != null && address.isNotEmpty) ? address : location,
              contact: (phoneNumber != null && phoneNumber.isNotEmpty)
                  ? phoneNumber
                  : '-',
              description: description,
              status: status,
            );
            savedRefId = created.id;
          } else {
            final matches = pestanas.where((p) => p.id == refId);
            if (matches.isEmpty ||
                matches.first.subdistrictId == null ||
                matches.first.villageId == null) {
              prabencanaMessage(
                'Data wilayah pada Pestana tidak lengkap.',
                error: true,
              );
              return false;
            }
            final existing = matches.first;
            await _programService.savePestana(
              id: existing.id,
              subdistrictId: subdistrictId ?? existing.subdistrictId!,
              villageId: villageId ?? existing.villageId!,
              name: name.isNotEmpty ? name : existing.name,
              address: (address != null && address.isNotEmpty)
                  ? address
                  : existing.address,
              contact: (phoneNumber != null && phoneNumber.isNotEmpty)
                  ? phoneNumber
                  : existing.contact,
              description: description,
              status: status,
            );
          }
          break;
      }

      localActivities.insert(
        0,
        PrabencanaActivity(
          id: _localActivitySeq++,
          program: program,
          refId: savedRefId,
          name: name,
          date: date,
          time: null,
          status: status,
          location: location,
          description: description,
          result: result,
          participants: program == PrabencanaProgram.spab
              ? (siswa + guru + tendik)
              : participants,
          volunteers: volunteers,
          officer: officerName,
          documents: hasFile ? 1 : 0,
          type: type,
          spabParticipants: program == PrabencanaProgram.spab
              ? PrabencanaParticipants(siswa: siswa, guru: guru, tendik: tendik)
              : null,
        ),
      );

      await loadAll(silent: true);
      return true;
    } catch (e) {
      prabencanaMessage(_parseError(e), error: true);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  String _parseError(Object error) {
    if (error is DioException) {
      if (error.response?.statusCode == 413) {
        return 'Ukuran file terlalu besar untuk diunggah ke server.';
      }
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
        }
        if (data['message'] != null && data['message'].toString().isNotEmpty) {
          return data['message'].toString();
        }
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        return 'Gagal terhubung ke server API.';
      }
    }
    return 'Terjadi kesalahan saat memproses data.';
  }
}