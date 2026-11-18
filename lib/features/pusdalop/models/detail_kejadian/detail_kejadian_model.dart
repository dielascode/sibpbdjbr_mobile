class DetailKejadianModel {
  final String reportId;
  final String urgencyLabel;
  final String responseStatus;
  final String incidentDateTime;
  final String incidentCategory;
  final String disasterType;
  final String subdistrict;
  final String addressDetail;
  final String chronology;
  final String gpsLocationLabel;
  final String gpsAccuracyText;

  const DetailKejadianModel({
    required this.reportId,
    required this.urgencyLabel,
    required this.responseStatus,
    required this.incidentDateTime,
    required this.incidentCategory,
    required this.disasterType,
    required this.subdistrict,
    required this.addressDetail,
    required this.chronology,
    required this.gpsLocationLabel,
    required this.gpsAccuracyText,
  });
}