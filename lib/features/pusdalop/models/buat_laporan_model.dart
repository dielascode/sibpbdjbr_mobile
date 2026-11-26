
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
