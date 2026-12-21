import "package:flutter/material.dart";
import "app.dart";
import "app_scope.dart";
import "data/storage_service.dart";
import "data/repositories/relief_request_repository.dart";
import "data/repositories/readiness_guide_repository.dart";
import "data/repositories/triage_session_repository.dart";
import "data/repositories/seed_repository.dart";
import "theme/theme_controller.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final themeController = ThemeController(storage);
  await themeController.load();

  final requests = ReliefRequestRepository(storage);
  final guides = ReadinessGuideRepository(storage);
  final triage = TriageSessionRepository(storage);
  final seed = SeedRepository(storage, requests, guides, triage);
  await seed.ensureSeeded();

  runApp(NeedoraApp(
    themeController: themeController,
    storage: storage,
    requests: requests,
    guides: guides,
    triage: triage,
    seed: seed,
  ));
}
