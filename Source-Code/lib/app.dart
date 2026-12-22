import "package:material_ui/material_ui.dart";
import "theme/app_theme.dart";
import "theme/theme_controller.dart";
import "features/shell/app_shell.dart";
import "app_scope.dart";
import "data/storage_service.dart";
import "data/repositories/relief_request_repository.dart";
import "data/repositories/readiness_guide_repository.dart";
import "data/repositories/triage_session_repository.dart";
import "data/repositories/seed_repository.dart";

class NeedoraApp extends StatelessWidget {
  final ThemeController themeController;
  final StorageService storage;
  final ReliefRequestRepository requests;
  final ReadinessGuideRepository guides;
  final TriageSessionRepository triage;
  final SeedRepository seed;
  const NeedoraApp({
    super.key,
    required this.themeController,
    required this.storage,
    required this.requests,
    required this.guides,
    required this.triage,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    return AppScope(
      storage: storage,
      requests: requests,
      guides: guides,
      triage: triage,
      seed: seed,
      child: AnimatedBuilder(
        animation: themeController,
        builder: (context, _) {
          return MaterialApp(
            title: "Needora",
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeController.mode,
            home: AppShell(themeController: themeController),
          );
        },
      ),
    );
  }
}
