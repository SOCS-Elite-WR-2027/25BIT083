import "package:flutter/material.dart";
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

  testWidgets("progress dashboard renders metrics and history sections", (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text("Progress"));
    await tester.pumpAndSettle();

    expect(find.text("Progress & Results"), findsOneWidget);
    expect(find.text("Triage activity"), findsOneWidget);
    expect(find.text("Board metrics"), findsOneWidget);
    expect(find.text("Readiness checklist completion"), findsOneWidget);
    expect(find.text("Attempt history"), findsOneWidget);
    expect(find.text("Requests triaged"), findsOneWidget);
  });
}
