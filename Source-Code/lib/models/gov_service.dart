import 'package:material_ui/material_ui.dart';

enum ServiceCategory {
  identity('Identity & Civic', Icons.badge_outlined),
  transport('Transport', Icons.directions_car_outlined),
  business('Business', Icons.storefront_outlined),
  taxBenefits('Tax & Benefits', Icons.account_balance_outlined),
  housing('Housing & Permits', Icons.home_work_outlined);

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
  final bool isOnlineAvailable;
  final String tips;
}
