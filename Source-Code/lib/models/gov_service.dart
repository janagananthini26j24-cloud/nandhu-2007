import 'package:material_ui/material_ui.dart';

enum ServiceCategory {
  identity('Identity', Icons.badge_outlined),
  education('Education', Icons.school_outlined),
  employment('Employment', Icons.work_outline),
  healthcare('Healthcare', Icons.local_hospital_outlined),
  certificates('Certificates', Icons.workspace_premium_outlined);

  const ServiceCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

class GovService {
  const GovService({
    required this.id,
    required this.title,
    required this.agency,
    required this.category,
    required this.summary,
    required this.processingTime,
    required this.feeEstimate,
    required this.eligibility,
    required this.steps,
    required this.requiredDocIds,
    required this.officialPortalName,
    required this.officialUrl,
    this.isOnlineAvailable = true,
    this.tips = '',
  });

  final String id;
  final String title;
  final String agency;
  final ServiceCategory category;
  final String summary;
  final String processingTime;
  final String feeEstimate;
  final List<String> eligibility;
  final List<String> steps;
  final List<String> requiredDocIds;
  final String officialPortalName;
  final String officialUrl;
  final bool isOnlineAvailable;
  final String tips;
}
