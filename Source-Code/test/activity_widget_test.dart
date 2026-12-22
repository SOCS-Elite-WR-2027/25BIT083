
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

Future<TriageSessionRepository> _pumpApp(WidgetTester tester) async {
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
  return triage;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("activity flow saves attempt and shows feedback", (tester) async {
    final triage = await _pumpApp(tester);

    await tester.tap(find.text("Activity"));
    await tester.pumpAndSettle();
    expect(find.text("Relief Triage Activity"), findsOneWidget);

    final start = find.text("Start triage exercise");
    await tester.scrollUntilVisible(start, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(start, warnIfMissed: false);
    await tester.pumpAndSettle();

    final choice = find.textContaining("Confirm location, headcount, medical need").first;
    await tester.scrollUntilVisible(choice, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(choice, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.textContaining("Recommended action:"), findsOneWidget);
    final results = await triage.list();
    expect(results.isNotEmpty, isTrue);
    expect(results.first.correct, isTrue);
  });
}
