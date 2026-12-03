
class LogisticItemApi {
  final int id;
  final String itemCode;
  final String name;
  final int categoryId;
  final String categoryName;
  final int unitId;
  final String unitName;
  final bool isActive;

  const LogisticItemApi({
    required this.id,
    required this.itemCode,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.unitId,
    required this.unitName,
    required this.isActive,
  });

  factory LogisticItemApi.fromJson(Map<String, dynamic> json) {
    return LogisticItemApi(
      id: int.tryParse('${json['id']}') ?? 0,
      itemCode: json['item_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      categoryId: int.tryParse('${json['category_id']}') ?? 0,
      categoryName: json['category_name']?.toString() ?? '-',
      unitId: int.tryParse('${json['unit_id']}') ?? 0,
      unitName: json['unit_name']?.toString() ?? '-',
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'] == '1',
    );
  }
}
