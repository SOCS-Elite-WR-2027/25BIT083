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

Future<({StorageService storage, ReadinessGuideRepository guides})> _pumpApp(WidgetTester tester) async {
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
  return (storage: storage, guides: guides);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("guides checklist persists completion", (tester) async {
    final ctx = await _pumpApp(tester);

    await tester.tap(find.text("Guides"));
    await tester.pumpAndSettle();
    expect(find.text("Prevention, Readiness & Safe Action"), findsOneWidget);

    // expand first playbook/guide tile and toggle a checkbox
    final tile = find.text("Flood prevention before rains");
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    final checkbox = find.byType(CheckboxListTile).first;
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    final completions = await ctx.guides.loadCompletions();
    final anyChecked = completions.values.any((v) => v.isNotEmpty);
    expect(anyChecked, isTrue);
  });
}
