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

Future<void> _pumpApp(WidgetTester tester) async {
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
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("board shows seeded requests and filters by info gaps", (tester) async {
    await _pumpApp(tester);

    expect(find.text("Relief Prioritization Board"), findsOneWidget);
    expect(find.textContaining("Insulin needed"), findsOneWidget);

    await tester.tap(find.text("Information gaps only"));
    await tester.pumpAndSettle();
    // requests with no gaps should be filtered out
    expect(find.textContaining("Minor cuts reported"), findsNothing);
  });

  testWidgets("board search filters requests", (tester) async {
    await _pumpApp(tester);
    await tester.enterText(find.byType(TextField).first, "wheelchair");
    await tester.pumpAndSettle();
    expect(find.textContaining("Wheelchair user"), findsOneWidget);
    expect(find.textContaining("Insulin needed"), findsNothing);
  });
}

