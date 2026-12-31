import 'gov_service.dart';

class PlanStep {
  const PlanStep({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final bool isCompleted;

  PlanStep copyWith({String? title, bool? isCompleted}) {
    return PlanStep(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  factory PlanStep.fromJson(Map<String, dynamic> json) {
    return PlanStep(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class ServicePlan {
  const ServicePlan({
    required this.id,
    this.serviceId,
    required this.title,
    required this.agency,
    required this.category,
    this.targetDate,
    this.appointmentNote = '',
    required this.steps,
    this.requiredDocIds = const [],
    required this.createdAt,
    this.isArchived = false,
  });

  final String id;
  final String? serviceId;
  final String title;
  final String agency;
  final ServiceCategory category;
  final DateTime? targetDate;
  final String appointmentNote;
  final List<PlanStep> steps;
  final List<String> requiredDocIds;
  final DateTime createdAt;
  final bool isArchived;

  int get completedCount => steps.where((s) => s.isCompleted).length;

  double get progress => steps.isEmpty ? 0.0 : completedCount / steps.length;

  bool get isComplete => steps.isNotEmpty && completedCount == steps.length;

  ServicePlan copyWith({
    String? title,
    String? agency,
    ServiceCategory? category,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? appointmentNote,
    List<PlanStep>? steps,
    List<String>? requiredDocIds,
    bool? isArchived,
  }) {
    return ServicePlan(
      id: id,
      serviceId: serviceId,
      title: title ?? this.title,
      agency: agency ?? this.agency,
      category: category ?? this.category,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      appointmentNote: appointmentNote ?? this.appointmentNote,
      steps: steps ?? this.steps,
      requiredDocIds: requiredDocIds ?? this.requiredDocIds,
      createdAt: createdAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'serviceId': serviceId,
        'title': title,
        'agency': agency,
        'category': category.name,
        'targetDate': targetDate?.toIso8601String(),
        'appointmentNote': appointmentNote,
        'steps': steps.map((s) => s.toJson()).toList(),
        'requiredDocIds': requiredDocIds,
        'createdAt': createdAt.toIso8601String(),
        'isArchived': isArchived,
      };

  factory ServicePlan.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'identity';
    final category = ServiceCategory.values.firstWhere(
      (e) => e.name == categoryName,
      orElse: () => ServiceCategory.identity,
    );
    final rawTarget = json['targetDate'] as String?;
    final rawCreated = json['createdAt'] as String?;
    final rawSteps = (json['steps'] as List<dynamic>? ?? [])
        .map((e) => PlanStep.fromJson(e as Map<String, dynamic>))
        .toList();
    final rawDocs = (json['requiredDocIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return ServicePlan(
      id: json['id'] as String,
      serviceId: json['serviceId'] as String?,
      title: json['title'] as String,
      agency: json['agency'] as String? ?? 'Public Agency',
      category: category,
      targetDate: rawTarget != null ? DateTime.tryParse(rawTarget) : null,
      appointmentNote: json['appointmentNote'] as String? ?? '',
      steps: rawSteps,
      requiredDocIds: rawDocs,
      createdAt: rawCreated != null
          ? (DateTime.tryParse(rawCreated) ?? DateTime.now())
          : DateTime.now(),
      isArchived: json['isArchived'] as bool? ?? false,
    );
  }
}
