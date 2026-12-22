import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/app.dart";
import "package:needora/data/storage_service.dart";
import "package:needora/data/repositories/relief_request_repository.dart";
import "package:needora/data/repositories/readiness_guide_repository.dart";
import "package:needora/data/repositories/triage_session_repository.dart";
import "package:needora/data/repositories/seed_repository.dart";
import "package:needora/theme/theme_controller.dart";

Future<ReliefRequestRepository> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final storage = StorageService();
  final theme = ThemeController(storage);
  await theme.load();
  final requests = ReliefRequestRepository(storage);
  final guides = ReadinessGuideRepository(storage);
  final triage = TriageSessionRepository(storage);
  final seed = SeedRepository(storage, requests, guides, triage);
  await seed.ensureSeeded();
  await tester.pumpWidget(NeedoraApp(
    themeController: theme,
    storage: storage,
    requests: requests,
    guides: guides,
    triage: triage,
    seed: seed,
  ));
  await tester.pumpAndSettle();
  return requests;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("request detail resolves info gap and persists", (tester) async {
    final repo = await _pumpApp(tester);

    final card = find.textContaining("Insulin needed").first;
    await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    final checklist = find.text("Missing information checklist");
    await tester.scrollUntilVisible(checklist, 200, scrollable: find.byType(Scrollable).last);
    expect(checklist, findsOneWidget);
    // mark first missing field as verified
    final checkbox = find.byType(CheckboxListTile).first;
    await tester.scrollUntilVisible(checkbox, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    final save = find.text("Save changes");
    await tester.scrollUntilVisible(save, 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final list = await repo.list();
    final item = list.firstWhere((r) => r.id == "rr-med-001");
    expect(item.missingInfoFields.length, lessThan(2));
    expect(item.verifiedInfoFields.isNotEmpty, isTrue);
  });
}
