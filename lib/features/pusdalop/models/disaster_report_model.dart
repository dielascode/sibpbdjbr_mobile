class DisasterReportModel {
  final String id;
  final String title;
  final String location;
  final String time;
  final String status;
  final String category;
  final DateTime reportedAt;

  const DisasterReportModel({
    required this.id,
    required this.title,
    required this.location,
    required this.time,
    required this.status,
    required this.category,
    required this.reportedAt,
  });
}
