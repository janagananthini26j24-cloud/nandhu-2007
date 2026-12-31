import 'package:civora/app.dart';
import 'package:civora/data/civic_catalog.dart';
import 'package:civora/models/document_item.dart';
import 'package:civora/providers/civora_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Civora splash screen displays emblem, title, and transitions',
      (tester) async {
    final controller = CivoraController();
    await controller.init();

    await tester.pumpWidget(CivoraApp(controller: controller));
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
      CivoraApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Civora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('My Plans'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Government Services'), findsOneWidget);
    expect(find.text('Passport Application & Renewal'), findsOneWidget);

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Document Vault'), findsOneWidget);
    expect(find.text('Government Photo ID'), findsOneWidget);
  });

  test('Controller adds plan, toggles steps, and updates documents', () async {
    final controller = CivoraController();
    await controller.init();

    final initialActive = controller.activePlans.length;
    final licenseService = CivicCatalog.services[1];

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
  });
}
