import 'package:material_ui/material_ui.dart';

import '../models/document_item.dart';
import '../models/gov_service.dart';
import '../models/service_plan.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class DashboardTask {
  const DashboardTask({
    required this.plan,
    required this.step,
  });

  final ServicePlan plan;
  final PlanStep step;
}

class CivoraController extends ChangeNotifier {
  CivoraController({
    StorageService? storage,
    NotificationService? notifications,
  })  : _storage = storage ?? StorageService(),
        _notifications = notifications ?? NotificationService();

  final StorageService _storage;
  final NotificationService _notifications;

  List<ServicePlan> _plans = [];
  List<DocumentItem> _documents = [];
  ThemeMode _themeMode = ThemeMode.system;
  bool _hasCompletedOnboarding = false;
  String? _userEmail;
  String? _userName;
  String? _userPhone;
  bool _remindersEnabled = true;
  int _reminderLeadDays = 1;
  bool _isLoaded = false;

  List<ServicePlan> get plans => List.unmodifiable(_plans);
  List<ServicePlan> get activePlans =>
      _plans.where((p) => !p.isArchived).toList();
  List<ServicePlan> get archivedPlans =>
      _plans.where((p) => p.isArchived).toList();
  List<DocumentItem> get documents => List.unmodifiable(_documents);
  ThemeMode get themeMode => _themeMode;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String? get userEmail => _userEmail;
  String? get userName => _userName;
  String? get userPhone => _userPhone;
  bool get isLoggedIn => _userEmail != null && _userEmail!.isNotEmpty;
  bool get remindersEnabled => _remindersEnabled;
  int get reminderLeadDays => _reminderLeadDays;
  bool get isLoaded => _isLoaded;

  int get readyDocCount =>
      _documents.where((d) => d.status == DocumentStatus.ready).length;
  int get expiringDocCount =>
      _documents.where((d) => d.status == DocumentStatus.expiringSoon).length;
  int get missingDocCount =>
      _documents.where((d) => d.status == DocumentStatus.missing).length;

  double get readinessRatio =>
      _documents.isEmpty ? 0.0 : readyDocCount / _documents.length;

  int get totalActiveTaskCount =>
      activePlans.fold<int>(0, (sum, p) => sum + p.steps.length);

  int get completedActiveTaskCount =>
      activePlans.fold<int>(0, (sum, p) => sum + p.completedCount);

  double get overallTaskProgress => totalActiveTaskCount == 0
      ? 0.0
      : completedActiveTaskCount / totalActiveTaskCount;

  List<ServicePlan> get upcomingPlans {
    final list = activePlans.where((p) => p.targetDate != null).toList();
    list.sort((a, b) => a.targetDate!.compareTo(b.targetDate!));
    return list;
  }

  List<DashboardTask> get upcomingTasks {
    final tasks = <DashboardTask>[];
    for (final plan in activePlans) {
      for (final step in plan.steps) {
        if (!step.isCompleted) {
          tasks.add(DashboardTask(plan: plan, step: step));
        }
      }
    }
    return tasks;
  }

  List<DashboardTask> get upcomingTasksSorted {
    final tasks = upcomingTasks.toList();
    tasks.sort((a, b) {
      final da = a.plan.targetDate;
      final db = b.plan.targetDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return tasks;
  }

  List<DashboardTask> get completedTasks {
    final tasks = <DashboardTask>[];
    for (final plan in _plans) {
      for (final step in plan.steps) {
        if (step.isCompleted) {
          tasks.add(DashboardTask(plan: plan, step: step));
        }
      }
    }
    return tasks;
  }

  DocumentItem? docById(String id) {
    for (final doc in _documents) {
      if (doc.id == id) return doc;
    }
    return null;
  }

  bool isServicePlanned(String serviceId) {
    return _plans.any((p) => !p.isArchived && p.serviceId == serviceId);
  }

  Future<void> init() async {
    final results = await Future.wait([
      _storage.loadPlans(),
      _storage.loadDocuments(),
      _storage.loadThemeMode(),
      _storage.loadOnboardingComplete(),
      _storage.loadUserEmail(),
      _storage.loadUserName(),
      _storage.loadUserPhone(),
      _storage.loadRemindersEnabled(),
      _storage.loadReminderLeadDays(),
    ]);
    _plans = results[0] as List<ServicePlan>;
    _documents = results[1] as List<DocumentItem>;
    _themeMode = results[2] as ThemeMode;
    _hasCompletedOnboarding = results[3] as bool;
    _userEmail = results[4] as String?;
    _userName = results[5] as String?;
    _userPhone = results[6] as String?;
    _remindersEnabled = results[7] as bool;
    _reminderLeadDays = results[8] as int;
    _isLoaded = true;
    notifyListeners();
    await _notifications.syncAllReminders(
      _plans,
      enabled: _remindersEnabled,
      leadDays: _reminderLeadDays,
    );
  }

  Future<ServicePlan> addPlanFromService(
    GovService service, {
    DateTime? targetDate,
    String appointmentNote = '',
  }) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final plan = ServicePlan(
      id: 'plan_$stamp',
      serviceId: service.id,
      title: service.title,
      agency: service.agency,
      category: service.category,
      targetDate: targetDate,
      appointmentNote: appointmentNote,
      requiredDocIds: service.requiredDocIds,
      createdAt: DateTime.now(),
      steps: [
        for (var i = 0; i < service.steps.length; i++)
          PlanStep(
            id: 'step_${stamp}_$i',
            title: service.steps[i],
          ),
      ],
    );
    _plans = [plan, ..._plans];
    notifyListeners();
    await _storage.savePlans(_plans);
    if (_remindersEnabled) {
      await _notifications.schedulePlanReminder(
        plan,
        leadDays: _reminderLeadDays,
      );
    }
    return plan;
  }

  Future<ServicePlan> addCustomPlan({
    required String title,
    required String agency,
    required ServiceCategory category,
    required List<String> steps,
    DateTime? targetDate,
    String appointmentNote = '',
  }) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final cleanSteps = steps.where((s) => s.trim().isNotEmpty).toList();
    final plan = ServicePlan(
      id: 'custom_$stamp',
      title: title.trim(),
      agency: agency.trim().isEmpty ? 'Municipal / Public Office' : agency.trim(),
      category: category,
      targetDate: targetDate,
      appointmentNote: appointmentNote.trim(),
      createdAt: DateTime.now(),
      steps: [
        for (var i = 0; i < cleanSteps.length; i++)
          PlanStep(id: 'cstep_${stamp}_$i', title: cleanSteps[i].trim()),
      ],
    );
    _plans = [plan, ..._plans];
    notifyListeners();
    await _storage.savePlans(_plans);
    if (_remindersEnabled) {
      await _notifications.schedulePlanReminder(
        plan,
        leadDays: _reminderLeadDays,
      );
    }
    return plan;
  }

  Future<void> togglePlanStep(String planId, String stepId) async {
    _plans = [
      for (final plan in _plans)
        if (plan.id == planId)
          plan.copyWith(
            steps: [
              for (final step in plan.steps)
                if (step.id == stepId)
                  step.copyWith(isCompleted: !step.isCompleted)
                else
                  step,
            ],
          )
        else
          plan,
    ];
    notifyListeners();
    await _storage.savePlans(_plans);
  }

  Future<void> addStepToPlan(String planId, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final step = PlanStep(
      id: 'step_${DateTime.now().microsecondsSinceEpoch}',
      title: trimmed,
    );
    _plans = [
      for (final plan in _plans)
        if (plan.id == planId)
          plan.copyWith(steps: [...plan.steps, step])
        else
          plan,
    ];
    notifyListeners();
    await _storage.savePlans(_plans);
  }

  Future<void> updatePlanStep(
    String planId,
    String stepId,
    String newTitle,
  ) async {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;
    _plans = [
      for (final plan in _plans)
        if (plan.id == planId)
          plan.copyWith(
            steps: [
              for (final step in plan.steps)
                if (step.id == stepId) step.copyWith(title: trimmed) else step,
            ],
          )
        else
          plan,
    ];
    notifyListeners();
    await _storage.savePlans(_plans);
  }

  Future<void> deletePlanStep(String planId, String stepId) async {
    _plans = [
      for (final plan in _plans)
        if (plan.id == planId)
          plan.copyWith(
            steps: plan.steps.where((s) => s.id != stepId).toList(),
          )
        else
          plan,
    ];
    notifyListeners();
    await _storage.savePlans(_plans);
  }

  Future<ServicePlan> addTask({
    required String name,
    String description = '',
    DateTime? dueDate,
    String? planId,
    ServiceCategory category = ServiceCategory.identity,
  }) async {
    final cleanName = name.trim();
    final cleanDesc = description.trim();

    if (planId != null) {
      final stepTitle =
          cleanDesc.isEmpty ? cleanName : '$cleanName — $cleanDesc';
      await addStepToPlan(planId, stepTitle);
      if (dueDate != null) {
        await updatePlanDetails(planId, targetDate: dueDate);
      }
      return _plans.firstWhere((p) => p.id == planId);
    }

    return addCustomPlan(
      title: cleanName,
      agency: 'Personal Civic Task',
      category: category,
      steps: [cleanName],
      targetDate: dueDate,
      appointmentNote: cleanDesc,
    );
  }

  Future<void> updatePlanDetails(
    String planId, {
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? appointmentNote,
  }) async {
    _plans = [
      for (final plan in _plans)
        if (plan.id == planId)
          plan.copyWith(
            targetDate: targetDate,
            clearTargetDate: clearTargetDate,
            appointmentNote: appointmentNote,
          )
        else
          plan,
    ];
    notifyListeners();
    await _storage.savePlans(_plans);
    final updated = _plans.where((p) => p.id == planId).firstOrNull;
    if (updated != null && _remindersEnabled) {
      await _notifications.schedulePlanReminder(
        updated,
        leadDays: _reminderLeadDays,
      );
    }
  }

  Future<void> toggleArchivePlan(String planId) async {
    _plans = [
      for (final plan in _plans)
        if (plan.id == planId)
          plan.copyWith(isArchived: !plan.isArchived)
        else
          plan,
    ];
    notifyListeners();
    await _storage.savePlans(_plans);
    await _notifications.syncAllReminders(
      _plans,
      enabled: _remindersEnabled,
      leadDays: _reminderLeadDays,
    );
  }

  Future<void> deletePlan(String planId) async {
    _plans = _plans.where((p) => p.id != planId).toList();
    notifyListeners();
    await _storage.savePlans(_plans);
    await _notifications.cancelPlanReminder(planId);
  }

  Future<void> updateDocumentStatus(
    String docId,
    DocumentStatus status, {
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? note,
  }) async {
    _documents = [
      for (final doc in _documents)
        if (doc.id == docId)
          doc.copyWith(
            status: status,
            expiryDate: expiryDate,
            clearExpiryDate: clearExpiryDate,
            note: note,
          )
        else
          doc,
    ];
    notifyListeners();
    await _storage.saveDocuments(_documents);
  }

  Future<void> addCustomDocument({
    required String name,
    required String category,
    required String description,
    DocumentStatus status = DocumentStatus.ready,
  }) async {
    final id = 'doc_${DateTime.now().microsecondsSinceEpoch}';
    final item = DocumentItem(
      id: id,
      name: name.trim(),
      category: category.trim().isEmpty ? 'General' : category.trim(),
      description: description.trim(),
      status: status,
    );
    _documents = [..._documents, item];
    notifyListeners();
    await _storage.saveDocuments(_documents);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _storage.saveOnboardingComplete(true);
  }

  Future<void> signIn(String email) async {
    _userEmail = email.trim();
    notifyListeners();
    await _storage.saveUserEmail(_userEmail);
  }

  Future<void> registerUser({
    required String name,
    required String mobileNumber,
    required String email,
  }) async {
    _userName = name.trim();
    _userPhone = mobileNumber.trim();
    _userEmail = email.trim();
    notifyListeners();
    await Future.wait([
      _storage.saveUserName(_userName),
      _storage.saveUserPhone(_userPhone),
      _storage.saveUserEmail(_userEmail),
    ]);
  }

  Future<void> updateProfile({
    required String name,
    required String mobileNumber,
    required String email,
  }) async {
    await registerUser(
      name: name,
      mobileNumber: mobileNumber,
      email: email,
    );
  }

  Future<void> resetOnboarding() async {
    _hasCompletedOnboarding = false;
    notifyListeners();
    await _storage.saveOnboardingComplete(false);
  }

  Future<void> signOut() async {
    _userEmail = null;
    _userName = null;
    _userPhone = null;
    notifyListeners();
    await Future.wait([
      _storage.saveUserEmail(null),
      _storage.saveUserName(null),
      _storage.saveUserPhone(null),
    ]);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    if (_remindersEnabled == enabled) return;
    _remindersEnabled = enabled;
    notifyListeners();
    await _storage.saveRemindersEnabled(enabled);
    await _notifications.syncAllReminders(
      _plans,
      enabled: _remindersEnabled,
      leadDays: _reminderLeadDays,
    );
  }

  Future<void> setReminderLeadDays(int days) async {
    if (_reminderLeadDays == days) return;
    _reminderLeadDays = days;
    notifyListeners();
    await _storage.saveReminderLeadDays(days);
    await _notifications.syncAllReminders(
      _plans,
      enabled: _remindersEnabled,
      leadDays: _reminderLeadDays,
    );
  }

  Future<void> sendTestReminder() async {
    final upcoming = upcomingPlans;
    final title = upcoming.isNotEmpty
        ? 'Reminder: ${upcoming.first.title}'
        : 'Civora Task Reminder';
    final body = upcoming.isNotEmpty && upcoming.first.targetDate != null
        ? '${upcoming.first.steps.where((s) => !s.isCompleted).length} pending task(s) scheduled.'
        : 'Local notifications are active for your government service plans.';
    await _notifications.showInstantReminder(title: title, body: body);
  }
}
