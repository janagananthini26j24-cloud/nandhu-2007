import 'package:civora/app.dart';
import 'package:civora/data/civic_catalog.dart';
import 'package:civora/models/document_item.dart';
import 'package:civora/models/gov_service.dart';
import 'package:civora/models/service_plan.dart';
import 'package:civora/providers/civora_controller.dart';
import 'package:civora/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Civora splash screen displays emblem, title, and transitions',
      (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    expect(find.text('Civora'), findsOneWidget);
    expect(find.text('Government Services Planner'), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_rounded), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();

    expect(find.text('Services'), findsOneWidget);
    expect(find.text('My Plans'), findsOneWidget);
  });

  testWidgets('Civora app shell renders 4 tabs and dashboard', (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Civora'), findsOneWidget);
    expect(find.text('Task Completion'), findsOneWidget);
    expect(find.text('20% (1/5)'), findsOneWidget);
    expect(find.text('Government Services'), findsOneWidget);
    expect(find.text('Upcoming Tasks'), findsOneWidget);
    expect(find.text('Completed Tasks'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('My Plans'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Task Calendar'), findsOneWidget);
    expect(find.text('All Important Dates (1)'), findsOneWidget);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Government Services'), findsOneWidget);
    expect(find.text('Identity'), findsOneWidget);
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Employment'), findsOneWidget);
    expect(find.text('Healthcare'), findsOneWidget);
    expect(find.text('Certificates'), findsOneWidget);
    expect(find.text('Aadhaar'), findsOneWidget);
    expect(find.text('PAN Card'), findsOneWidget);
    expect(find.text('Passport'), findsOneWidget);
    expect(find.text('Gov Certificates'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Search government services by name...',
      ),
      'Passport',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 service found'), findsOneWidget);
    expect(find.text('Passport Application & Renewal'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar'), findsOneWidget);

    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();
    expect(find.text('Official Website'), findsOneWidget);
    expect(find.text('https://uidai.gov.in'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Required Documents'), findsOneWidget);
    expect(find.text('Application Procedures'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Document Checklist'), findsOneWidget);
    expect(find.text('By Service'), findsOneWidget);
    expect(find.text('All Documents'), findsOneWidget);

    await tester.tap(find.text('All Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar Card'), findsWidgets);
  });

  test('Controller adds plan, toggles steps, and updates documents', () async {
    final controller = CivoraController();
    await controller.init();

    final initialActive = controller.activePlans.length;
    final licenseService = CivicCatalog.services
        .firstWhere((s) => s.id == 'drivers_license');

    final plan = await controller.addPlanFromService(licenseService);
    expect(controller.activePlans.length, initialActive + 1);
    expect(plan.completedCount, 0);

    await controller.togglePlanStep(plan.id, plan.steps.first.id);
    final updated = controller.plans.firstWhere((p) => p.id == plan.id);
    expect(updated.completedCount, 1);
    expect(updated.progress, greaterThan(0));

    final beforeReady = controller.readyDocCount;
    await controller.updateDocumentStatus('birth_cert', DocumentStatus.ready);
    expect(controller.readyDocCount, beforeReady + 1);

    await controller.addStepToPlan(plan.id, 'Download final receipt');
    final withAddedStep = controller.plans.firstWhere((p) => p.id == plan.id);
    expect(
      withAddedStep.steps.any((s) => s.title == 'Download final receipt'),
      isTrue,
    );

    final due = DateTime(2027, 2, 10);
    final taskPlan = await controller.addTask(
      name: 'Collect Ration Card',
      description: 'Bring family Aadhaar copies',
      dueDate: due,
    );
    expect(taskPlan.title, 'Collect Ration Card');
    expect(taskPlan.appointmentNote, 'Bring family Aadhaar copies');
    expect(taskPlan.targetDate, due);

    final stepToEdit = taskPlan.steps.first;
    await controller.updatePlanStep(
      taskPlan.id,
      stepToEdit.id,
      'Collect Digital Ration Card',
    );
    final editedPlan =
        controller.plans.firstWhere((p) => p.id == taskPlan.id);
    expect(editedPlan.steps.first.title, 'Collect Digital Ration Card');

    await controller.deletePlanStep(taskPlan.id, stepToEdit.id);
    final afterDelete =
        controller.plans.firstWhere((p) => p.id == taskPlan.id);
    expect(afterDelete.steps, isEmpty);

    expect(controller.remindersEnabled, isTrue);
    expect(controller.reminderLeadDays, 1);
    await controller.setReminderLeadDays(3);
    expect(controller.reminderLeadDays, 3);
    await controller.setRemindersEnabled(false);
    expect(controller.remindersEnabled, isFalse);

    final sorted = controller.upcomingTasksSorted;
    expect(sorted, isNotEmpty);
    for (var i = 0; i < sorted.length - 1; i++) {
      final a = sorted[i].plan.targetDate;
      final b = sorted[i + 1].plan.targetDate;
      if (a != null && b != null) {
        expect(a.isAfter(b), isFalse);
      }
    }
  });

  testWidgets('Add Task page validates and saves task with name, description, due date',
      (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Add Task'));
    await tester.pumpAndSettle();

    expect(find.text('Add Task'), findsOneWidget);
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a task name'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Task name'),
      'Renew Driving License',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Carry Form 1A medical certificate',
    );
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();

    expect(
      controller.plans.any((p) => p.title == 'Renew Driving License'),
      isTrue,
    );
  });

  testWidgets('Completed Activities page shows finished tasks', (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    final viewAllButtons = find.text('View All');
    await tester.ensureVisible(viewAllButtons.last);
    await tester.tap(viewAllButtons.last);
    await tester.pumpAndSettle();

    expect(find.text('Completed Activities'), findsOneWidget);
    expect(find.text('Tasks Finished'), findsOneWidget);
    expect(find.text('Done'), findsWidgets);
  });

  testWidgets('Help & Guidance page shows English and Tamil procedures',
      (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.help_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Help & Guidance'), findsOneWidget);
    expect(find.text('Aadhaar Enrollment & Address Update'), findsOneWidget);
    expect(find.text('ஆதார் பதிவு மற்றும் முகவரி மாற்றம்'), findsOneWidget);

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar Enrollment & Address Update'), findsNothing);
    expect(find.text('ஆதார் பதிவு மற்றும் முகவரி மாற்றம்'), findsOneWidget);
  });

  testWidgets('User Profile page edits personal details and theme settings',
      (tester) async {
    final controller = CivoraController();
    await controller.init();
    await controller.registerUser(
      name: 'Priya Kumar',
      mobileNumber: '9876543210',
      email: 'priya@civora.in',
    );

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Priya Kumar'), findsOneWidget);
    expect(find.text('priya@civora.in'), findsOneWidget);

    await tester.tap(find.text('Edit Personal Details'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Priya S',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(controller.userName, 'Priya S');
    expect(find.text('Priya S'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
  });

  test('SQLite DatabaseService stores plans, tasks, and completion status',
      () async {
    sqfliteFfiInit();
    final dbService = DatabaseService(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: inMemoryDatabasePath,
    );

    final plan = ServicePlan(
      id: 'sql_plan_1',
      serviceId: 'aadhaar_services',
      title: 'Aadhaar Address Update',
      agency: 'UIDAI',
      category: ServiceCategory.identity,
      targetDate: DateTime(2027, 3, 15),
      appointmentNote: 'Seva Kendra Counter 1',
      requiredDocIds: const ['national_id', 'proof_address'],
      createdAt: DateTime(2027, 1, 1),
      steps: const [
        PlanStep(id: 's1', title: 'Book slot', isCompleted: true),
        PlanStep(id: 's2', title: 'Submit documents', isCompleted: false),
      ],
    );

    await dbService.saveAllPlans([plan]);
    final loaded = await dbService.loadPlans();
    expect(loaded.length, 1);
    expect(loaded.first.title, 'Aadhaar Address Update');
    expect(loaded.first.steps.length, 2);
    expect(loaded.first.steps[0].isCompleted, isTrue);
    expect(loaded.first.steps[1].isCompleted, isFalse);

    await dbService.close();
  });

  testWidgets('Onboarding screens explain services, planning, and tracking',
      (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(
      CivoraApp(
        controller: controller,
        showSplash: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Government Services, Simplified'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Smart Task & Document Planning'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Track Progress Offline, Anytime'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(controller.hasCompletedOnboarding, isTrue);
    expect(find.text('Civic Services Planner'), findsOneWidget);
  });

  testWidgets('Login screen validates email and password then signs in',
      (tester) async {
    final controller = CivoraController();
    await controller.init();
    await controller.completeOnboarding();

    await tester.pumpWidget(
      CivoraApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in to Civora'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'bad-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'alex@civora.gov',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secure123',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(controller.isLoggedIn, isTrue);
    expect(controller.userEmail, 'alex@civora.gov');
    expect(find.text('Civic Services Planner'), findsOneWidget);
  });

  testWidgets('Registration page validates fields and registers user',
      (tester) async {
    final controller = CivoraController();
    await controller.init();
    await controller.completeOnboarding();

    await tester.pumpWidget(
      CivoraApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create Civora Account'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your mobile number'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please create a password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Maya Lin',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile number'),
      '9876543210',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'maya@civora.gov',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'pass1234',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(controller.isLoggedIn, isTrue);
    expect(controller.userName, 'Maya Lin');
    expect(controller.userPhone, '9876543210');
    expect(controller.userEmail, 'maya@civora.gov');
    expect(find.text('Civic Services Planner'), findsOneWidget);
  });
}
