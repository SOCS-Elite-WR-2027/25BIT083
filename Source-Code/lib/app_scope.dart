import "package:material_ui/material_ui.dart";
import "../data/storage_service.dart";
import "../data/repositories/relief_request_repository.dart";
import "../data/repositories/readiness_guide_repository.dart";
import "../data/repositories/triage_session_repository.dart";
import "../data/repositories/seed_repository.dart";

class AppScope extends InheritedWidget {
  final StorageService storage;
  final ReliefRequestRepository requests;
  final ReadinessGuideRepository guides;
  final TriageSessionRepository triage;
  final SeedRepository seed;

  const AppScope({
    super.key,
    required this.storage,
    required this.requests,
    required this.guides,
    required this.triage,
    required this.seed,
    required super.child,
  });

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, "AppScope not found");
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
