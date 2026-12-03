import 'package:flutter/material.dart';

abstract final class TrcPalette {
  static const Color navy = Color(0xFF002147);
  static const Color brand = Color(0xFFFF8C00);
  static const Color ink = Color(0xFF0B1F3A);
  static const Color muted = Color(0xFF6B7686);
  static const Color line = Color(0xFFE5E9F0);
  static const Color soft = Color(0xFFF4F6FA);
  static const Color background = Color(0xFFF3F6FB);
  static const Color green = Color(0xFF059669);
  static const Color red = Color(0xFFDC2626);
}

abstract final class TrcRoutes {
  static const String login = '/trc/login';
  static const String dashboard = '/trc/dashboard';
  static const String detail = '/trc/detail';
  static const String coordinates = '/trc/coordinates';
  static const String impact = '/trc/impact';
  static const String initialCondition = '/trc/initial-condition';
  static const String needs = '/trc/needs';
  static const String active = '/trc/active';
  static const String update = '/trc/update';
  static const String request = '/trc/request';
  static const String finalReport = '/trc/final-report';
  static const String history = '/trc/history';
  static const String historyDetail = '/trc/history-detail';
  static const String notifications = '/trc/notifications';
  static const String account = '/trc/account';
  static const String accountSub = '/trc/account-sub';
}

abstract final class TrcNeedStatus {
  static const String identified = 'BELUM DIAJUKAN';
  static const String submitted = 'DIAJUKAN';
  static const String rejected = 'DITOLAK';
  static const String waitingApproval = 'MENUNGGU PERSETUJUAN';
  static const String approved = 'DISETUJUI';
  static const String prepared = 'DISIAPKAN';
  static const String distributed = 'DIDISTRIBUSIKAN';
  static const String received = 'DITERIMA';
  static const List<String> flow = <String>[
    identified,
    submitted,
    waitingApproval,
    approved,
    prepared,
    distributed,
    received,
  ];
}

abstract final class TrcReportStatus {
  static const String draft = 'Draft';
  static const String sent = 'Laporan Dikirim';
  static const String waiting = 'Menunggu Verifikasi';
  static const String revision = 'Perlu Perbaikan';
  static const String accepted = 'Diterima';
  static const String completed = 'Selesai Terverifikasi';
  static const List<String> all = <String>[
    draft,
    sent,
    waiting,
    revision,
    accepted,
    completed,
  ];
}

abstract final class TrcTaskSteps {
  static const List<String> all = <String>[
    'Tugas Diterima',
    'Menuju Lokasi',
    'Tiba di Lokasi',
    'Asesmen dan Penanganan',
    'Laporan Akhir Diajukan',
    'Menunggu Verifikasi',
    'Selesai',
  ];
}

class TrcCatalogItem {
  const TrcCatalogItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.unit,
    required this.availableQty,
  });

  final int id;
  final String code;
  final String name;
  final String category;
  final String unit;
  final double availableQty;

  factory TrcCatalogItem.fromJson(Map<String, dynamic> json) {
    return TrcCatalogItem(
      id: _asInt(json['id']),
      code: json['item_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      availableQty: json['available_qty'] is num
          ? (json['available_qty'] as num).toDouble()
          : double.tryParse(
                json['available_qty']?.toString() ?? '',
              ) ??
              0,
    );
  }
}


class TrcNeed {
  TrcNeed({
    required this.id,
    required this.category,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.reason,
    required this.priority,
    required this.status,
    this.approved,
    this.prepared,
    this.received,
    this.note,
    this.followUp,
    this.location,
    this.neededAt,
    this.itemId,
    this.submittedAt,
    List<Map<String, dynamic>>? attachments,
    List<Map<String, dynamic>>? logs,
  })  : attachments = attachments ?? <Map<String, dynamic>>[],
        logs = logs ?? <Map<String, dynamic>>[];

  final String id;
  String category;
  String name;
  int quantity;
  String unit;
  String reason;
  String priority;
  String status;
  int? approved;
  int? prepared;
  int? received;
  String? note;
  String? followUp;
  final String? location;
  final String? neededAt;
  final List<Map<String, dynamic>> attachments;
  final List<Map<String, dynamic>> logs;
  final int? itemId;
  final String? submittedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'category': category,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'reason': reason,
        'priority': priority,
        'status': status,
        'approved': approved,
        'prepared': prepared,
        'received': received,
        'note': note,
        'followUp': followUp,
        'location': location,
        'neededAt': neededAt,
        'attachments': attachments,
        'logs': logs,
        'itemId': itemId,
        'submittedAt': submittedAt,
      };

  factory TrcNeed.fromJson(Map<String, dynamic> json) => TrcNeed(
        id: json['id']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Lainnya',
        name: json['name']?.toString() ?? '',
        quantity: _asInt(json['quantity']),
        unit: json['unit']?.toString() ?? 'unit',
        reason: json['reason']?.toString() ?? '',
        priority: json['priority']?.toString() ?? 'Sedang',
        status: json['status']?.toString() ?? TrcNeedStatus.identified,
        approved: _asNullableInt(json['approved']),
        prepared: _asNullableInt(json['prepared']),
        received: _asNullableInt(json['received']),
        note: json['note']?.toString(),
        followUp: json['followUp']?.toString(),
        location: json['location']?.toString(),
        neededAt: json['neededAt']?.toString(),
        attachments: _mapList(json['attachments']),
        logs: _mapList(json['logs']),
        itemId: _asNullableInt(json['itemId']),
        submittedAt: json['submittedAt']?.toString(),
      );
}

class TrcTask {
  TrcTask({
    required this.no,
    this.assignmentId,
    required this.assignmentNo,
    required this.type,
    required this.village,
    required this.district,
    required this.address,
    this.latitude,
    this.longitude,
    this.accuracy,
    required this.receivedAt,
    required this.assignedAt,
    required this.assigner,
    required this.priority,
    required this.instruction,
    required this.state,
    List<Map<String, dynamic>>? logs,
    List<Map<String, dynamic>>? members,
    List<TrcNeed>? needs,
    List<Map<String, dynamic>>? updates,
    this.report,
    Map<String, dynamic>? impact,
    required this.impactStatus,
    Map<String, dynamic>? initialCondition,
  })  : logs = logs ?? <Map<String, dynamic>>[],
        members = members ?? <Map<String, dynamic>>[],
        needs = needs ?? <TrcNeed>[],
        updates = updates ?? <Map<String, dynamic>>[],
        impact = impact ?? <String, dynamic>{},
        initialCondition = initialCondition ?? <String, dynamic>{};

  final String no;
  final String? assignmentId;
  final String assignmentNo;
  final String type;
  final String village;
  final String district;
  final String address;
  final double? latitude;
  final double? longitude;
  final String? accuracy;
  final String receivedAt;
  final String assignedAt;
  final String assigner;
  final String priority;
  final String instruction;
  int state;
  final List<Map<String, dynamic>> logs;
  final List<Map<String, dynamic>> members;
  final List<TrcNeed> needs;
  final List<Map<String, dynamic>> updates;
  Map<String, dynamic>? report;
  final Map<String, dynamic> impact;
  String impactStatus;
  final Map<String, dynamic> initialCondition;

  bool get hasCoordinates => latitude != null && longitude != null;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'no': no,
        'assignmentId': assignmentId,
        'assignmentNo': assignmentNo,
        'type': type,
        'village': village,
        'district': district,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'receivedAt': receivedAt,
        'assignedAt': assignedAt,
        'assigner': assigner,
        'priority': priority,
        'instruction': instruction,
        'state': state,
        'logs': logs,
        'members': members,
        'needs': needs.map((TrcNeed e) => e.toJson()).toList(),
        'updates': updates,
        'report': report,
        'impact': impact,
        'impactStatus': impactStatus,
        'initialCondition': initialCondition,
      };

  factory TrcTask.fromJson(Map<String, dynamic> json) => TrcTask(
        no: json['no']?.toString() ?? '',
        assignmentId: json['assignmentId']?.toString(),
        assignmentNo: json['assignmentNo']?.toString() ?? '',
        type: json['type']?.toString() ?? 'Kejadian',
        village: json['village']?.toString() ?? '',
        district: json['district']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        latitude: _asNullableDouble(json['latitude']),
        longitude: _asNullableDouble(json['longitude']),
        accuracy: json['accuracy']?.toString(),
        receivedAt: json['receivedAt']?.toString() ?? DateTime.now().toIso8601String(),
        assignedAt: json['assignedAt']?.toString() ?? DateTime.now().toIso8601String(),
        assigner: json['assigner']?.toString() ?? 'Belum diketahui',
        priority: json['priority']?.toString() ?? 'Sedang',
        instruction: json['instruction']?.toString() ?? '',
        state: _asInt(json['state'], fallback: -1),
        logs: _mapList(json['logs']),
        members: _mapList(json['members']),
        needs: _mapList(json['needs']).map(TrcNeed.fromJson).toList(),
        updates: _mapList(json['updates']),
        report: json['report'] is Map ? Map<String, dynamic>.from(json['report'] as Map) : null,
        impact: _map(json['impact']),
        impactStatus: json['impactStatus']?.toString() ?? 'Sementara',
        initialCondition: _map(json['initialCondition']),
      );

  factory TrcTask.fromApiJson(Map<String, dynamic> json) {
    final Map<String, dynamic> incident =
        _map(json['incident_report']);

    final Map<String, dynamic> incidentType =
        _map(incident['incident']);

    final Map<String, dynamic> event =
        _map(incident['event']);

    final Map<String, dynamic> village =
        _map(incident['village']);

    final Map<String, dynamic> district =
        _map(incident['subdistrict']);

    final List<Map<String, dynamic>> histories =
        _mapList(json['status_histories']);
    final List<Map<String, dynamic>> members =
        _mapList(json['members']).map((Map<String, dynamic> member) {
      final Map<String, dynamic> user = _map(member['user']);

      return <String, dynamic>{
        'id': user['id'],
        'name': user['name']?.toString() ?? 'Nama tidak tersedia',
        'role': user['role']?.toString() ?? '',
        'position': user['position']?.toString() ?? '',
        'phone_number': user['phone_number']?.toString() ?? '',
      };
    }).toList();
    final List<Map<String, dynamic>> situationReports =
        _mapList(json['situation_reports']);

    final List<Map<String, dynamic>> updates =
        situationReports.map((Map<String, dynamic> report) {
      final Map<String, dynamic> creator = _map(report['created_by']);
      final List<Map<String, dynamic>> attachments =
          _mapList(report['attachments']);

      return <String, dynamic>{
        'id': report['id']?.toString() ?? '',
        'source': 'server',
        'at': report['reported_at']?.toString() ??
            report['created_at']?.toString() ??
            '',
        'by': creator['name']?.toString() ?? 'Petugas TRC',
        'summary': report['situation']?.toString() ?? 'Update lapangan',
        'photos': attachments.length,
        'attachments': attachments,
        'situation': report['situation']?.toString() ?? '',
        'impact_update': report['impact_update']?.toString() ?? '',
        'handling_update': report['handling_update']?.toString() ?? '',
        'obstacles': report['obstacles']?.toString() ?? '',
        'latitude': report['latitude'],
        'longitude': report['longitude'],
        'report_data': _map(report['report_data']),
      };
    }).toList();
    final List<Map<String, dynamic>> resourceRequests =
        _mapList(json['resource_requests']);

    int? parseResourceQuantity(dynamic value) {
      if (value == null) return null;

      if (value is num) {
        return value.toInt();
      }

      return double.tryParse(value.toString())?.toInt();
    }

    String mapResourceStatus(dynamic value) {
      final String serverStatus = value?.toString() ?? '';

      switch (serverStatus) {
        case 'submitted':
          return TrcNeedStatus.submitted;
        case 'approved':
          return TrcNeedStatus.approved;
        case 'rejected':
          return TrcNeedStatus.rejected;
        case 'prepared':
          return TrcNeedStatus.prepared;
        case 'distributed':
          return TrcNeedStatus.distributed;
        case 'received':
          return TrcNeedStatus.received;
        default:
          return serverStatus;
      }
    }
    final List<TrcNeed> needs =
        resourceRequests.map((Map<String, dynamic> request) {
      final List<Map<String, dynamic>> statusLogs =
          _mapList(request['status_logs']);

      final List<Map<String, dynamic>> mappedLogs =
          statusLogs.map((Map<String, dynamic> log) {
        return <String, dynamic>{
          ...log,
          'status': mapResourceStatus(log['status']),
          'at': log['at'] ?? log['changed_at'],
          'by': log['by'] ?? log['changed_by'],
        };
      }).toList();
        
      return TrcNeed(
        id: request['id']?.toString() ?? '',
        category: request['category']?.toString() ?? 'Lainnya',
        name: request['item_name']?.toString() ?? '',
        quantity: parseResourceQuantity(request['quantity']) ?? 0,
        unit: request['unit']?.toString() ?? 'unit',
        reason: request['purpose']?.toString() ?? '',
        priority: request['priority']?.toString() ?? 'Sedang',
        status: mapResourceStatus(request['status']),
        approved: parseResourceQuantity(request['approved_quantity']),
        prepared: parseResourceQuantity(request['prepared_quantity']),
        received: parseResourceQuantity(request['received_quantity']),
        note: request['review_note']?.toString() ??
          request['note']?.toString(),
        followUp: request['follow_up']?.toString(),
        location: request['location']?.toString(),
        neededAt: request['needed_at']?.toString(),
        attachments: _mapList(request['attachments']),
        logs: mappedLogs,
        itemId: _asNullableInt(request['item_id']),
        submittedAt: request['created_at']?.toString(),
      );
    }).toList();
        final Map<String, dynamic> finalReport =
        _map(json['final_report']);

    final Map<String, dynamic> finalReportData =
        _map(finalReport['report_data']);

    final List<Map<String, dynamic>> finalReportAttachments =
        _mapList(finalReport['attachments']);

    String? mapFinalReportStatus(dynamic value) {
      switch (value?.toString()) {
        case 'draft':
          return TrcReportStatus.draft;
        case 'submitted':
          return TrcReportStatus.waiting;
        case 'revision':
          return TrcReportStatus.revision;
        case 'approved':
        case 'accepted':
          return TrcReportStatus.accepted;
        case 'completed':
          return TrcReportStatus.completed;
        default:
          return null;
      }
    }

    final Map<String, dynamic>? mappedFinalReport =
        finalReport.isEmpty
            ? null
            : <String, dynamic>{
                'status': mapFinalReportStatus(finalReport['status']) ??
                    TrcReportStatus.waiting,
                'summary': finalReport['summary']?.toString() ?? '',
                'handover': finalReport['handover'] == true ||
                    finalReport['handover'] == 1 ||
                    finalReport['handover']?.toString() == '1',
                'fields': _map(finalReportData['fields']),
                'checklist': finalReport['checklist'] is List
                    ? (finalReport['checklist'] as List)
                        .map((dynamic item) => item.toString())
                        .toList()
                    : <String>[],
                'photos': finalReportAttachments,
                'note': finalReport['review_note']?.toString() ?? '',
                'revision': finalReport['revision'] is num
                    ? (finalReport['revision'] as num).toInt()
                    : int.tryParse(
                          finalReport['revision']?.toString() ?? '0',
                        ) ??
                        0,
                'at': finalReport['submitted_at']?.toString() ??
                    finalReport['created_at']?.toString() ??
                    '',
                'final_condition':
                    finalReport['final_condition']?.toString() ?? '',
                'handling_result':
                    finalReport['handling_result']?.toString() ?? '',
                'remaining_impact':
                    finalReport['remaining_impact']?.toString() ?? '',
                'recommendation':
                    finalReport['recommendation']?.toString() ?? '',
                'handover_note':
                    finalReport['handover_note']?.toString() ?? '',
              };
    final String status = json['status']?.toString() ?? 'new';

    final Map<String, int> statusSteps = {
      'accepted': 0,
      'departed': 1,
      'arrived': 2,
      'handling': 3,
      'completed': 6,
    };

    final int state = statusSteps[status] ?? -1;

    final String priority = switch (json['priority']?.toString()) {
      'low' => 'Rendah',
      'medium' => 'Sedang',
      'high' => 'Tinggi',
      'urgent' => 'Darurat',
      _ => 'Sedang',
    };

    final List<String> addressParts = [
      incident['hamlet']?.toString() ?? '',
      incident['street']?.toString() ?? '',
      if (incident['rt'] != null) 'RT ${incident['rt']}',
      if (incident['rw'] != null) 'RW ${incident['rw']}',
      village['name']?.toString() ?? '',
      district['name']?.toString() ?? '',
    ].where((String value) => value.trim().isNotEmpty).toList();

    return TrcTask(
      no: 'LP-${incident['id'] ?? json['incident_report_id']}',
      assignmentId: json['id']?.toString(),
      assignmentNo: json['assignment_number']?.toString() ?? '',
      type: incidentType['name']?.toString() ??
          event['name']?.toString() ??
          'Kejadian',
      village: village['name']?.toString() ?? '',
      district: district['name']?.toString() ?? '',
      address: addressParts.join(', '),
      latitude: _asNullableDouble(incident['latitude']),
      longitude: _asNullableDouble(incident['longitude']),
      receivedAt: incident['created_at']?.toString() ??
          json['assigned_at']?.toString() ??
          DateTime.now().toIso8601String(),
      assignedAt: json['assigned_at']?.toString() ??
          DateTime.now().toIso8601String(),
      assigner: _map(json['assigned_by'])['name']?.toString() ??
          'Admin Pusdalops',
      priority: priority,
      instruction: json['instructions']?.toString() ?? '',
      state: state,
      members: members,
      needs: needs,
      updates: updates,
      report: mappedFinalReport,
      logs: histories.map((Map<String, dynamic> history) {
        final String historyStatus =
            history['new_status']?.toString() ?? '';

        return <String, dynamic>{
          'status': historyStatus,
          'step': statusSteps[historyStatus] ?? -1,
          'at': history['created_at']?.toString() ?? '',
          'by': _map(history['changed_by'])['name']?.toString() ??
              'Petugas TRC',
          'note': history['note']?.toString() ?? '',
        };
      }).toList(),
      impactStatus: 'Belum diperbarui',
    );
  }

}

class TrcHistory {
  const TrcHistory({
    required this.no,
    required this.type,
    required this.place,
    required this.district,
    required this.date,
    required this.duration,
    required this.status,
  });

  final String no;
  final String type;
  final String place;
  final String district;
  final String date;
  final String duration;
  final String status;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'no': no,
        'type': type,
        'place': place,
        'district': district,
        'date': date,
        'duration': duration,
        'status': status,
      };

  factory TrcHistory.fromJson(Map<String, dynamic> json) => TrcHistory(
        no: json['no']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        place: json['place']?.toString() ?? '',
        district: json['district']?.toString() ?? '',
        date: json['date']?.toString() ?? '',
        duration: json['duration']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
      );
      
}

class TrcNotification {
  TrcNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.at,
    required this.read,
    required this.routeName,
    this.taskNo,
  });

  final String id;
  final String category;
  final String title;
  final String body;
  final String at;
  bool read;
  final String routeName;
  final String? taskNo;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'category': category,
        'title': title,
        'body': body,
        'at': at,
        'read': read,
        'routeName': routeName,
        'taskNo': taskNo,
      };

  factory TrcNotification.fromJson(Map<String, dynamic> json) => TrcNotification(
        id: json['id']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Lainnya',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        at: json['at']?.toString() ?? DateTime.now().toIso8601String(),
        read: json['read'] == true,
        routeName: json['routeName']?.toString() ?? TrcRoutes.dashboard,
        taskNo: json['taskNo']?.toString(),
      );
}

class TrcOutboxItem {
  TrcOutboxItem({
    required this.id,
    required this.label,
    required this.taskNo,
    required this.status,
    required this.at,
  });

  final String id;
  final String label;
  final String taskNo;
  String status;
  final String at;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'taskNo': taskNo,
        'status': status,
        'at': at,
      };

  factory TrcOutboxItem.fromJson(Map<String, dynamic> json) => TrcOutboxItem(
        id: json['id']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        taskNo: json['taskNo']?.toString() ?? '',
        status: json['status']?.toString() ?? 'Menunggu Sinkronisasi',
        at: json['at']?.toString() ?? DateTime.now().toIso8601String(),
      );
}

int _asInt(dynamic value, {int fallback = 0}) => value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
int? _asNullableInt(dynamic value) => value == null ? null : _asInt(value);
double? _asNullableDouble(dynamic value) => value == null ? null : (value is num ? value.toDouble() : double.tryParse('$value'));
Map<String, dynamic> _map(dynamic value) => value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
List<Map<String, dynamic>> _mapList(dynamic value) => value is List ? value.whereType<Map>().map((Map e) => Map<String, dynamic>.from(e)).toList() : <Map<String, dynamic>>[];
