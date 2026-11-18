import 'package:flutter/material.dart';

class IncidentInfoMenuModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  const IncidentInfoMenuModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class ResponseTeamModel {
  final String badgeLabel;
  final String deploymentStatus;
  final String teamName;
  final String commanderName;
  final String commanderPhone;
  final String personnelSummary;
  final String fleetSummary;

  const ResponseTeamModel({
    required this.badgeLabel,
    required this.deploymentStatus,
    required this.teamName,
    required this.commanderName,
    required this.commanderPhone,
    required this.personnelSummary,
    required this.fleetSummary,
  });
}

class PusdalopDetailModel {
  final String reportCode;
  final String statusLabel;
  final String reportedTime;
  final String disasterType;
  final String locationText;
  final List<IncidentInfoMenuModel> infoMenus;
  final ResponseTeamModel responseTeam;

  const PusdalopDetailModel({
    required this.reportCode,
    required this.statusLabel,
    required this.reportedTime,
    required this.disasterType,
    required this.locationText,
    required this.infoMenus,
    required this.responseTeam,
  });
}