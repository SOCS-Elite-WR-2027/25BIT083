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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("Needora boots, switches all 4 tabs, and cycles theme mode", (tester) async {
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

    expect(find.text("Relief Prioritization Board"), findsOneWidget);

    await tester.tap(find.text("Guides"));
    await tester.pumpAndSettle();
    expect(find.text("Prevention, Readiness & Safe Action"), findsOneWidget);

    await tester.tap(find.text("Activity"));
    await tester.pumpAndSettle();
    expect(find.text("Relief Triage Activity"), findsOneWidget);

    await tester.tap(find.text("Progress"));
    await tester.pumpAndSettle();
    expect(find.text("Progress & Results"), findsOneWidget);

    // Cycle theme mode: system -> light -> dark
    final themeBtn = find.byIcon(Icons.brightness_auto_rounded);
    expect(themeBtn, findsOneWidget);
    await tester.tap(themeBtn);
    await tester.pumpAndSettle();
    expect(theme.mode, ThemeMode.light);

    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pumpAndSettle();
    expect(theme.mode, ThemeMode.dark);
  });
}
