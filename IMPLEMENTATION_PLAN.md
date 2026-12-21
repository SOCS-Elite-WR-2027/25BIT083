# Implementation Plan — Needora (Flutter)

## 1. Goal
- **Problem:** Information gaps (missing location, access status, headcount, medical need, or hazard context) slow safe decisions on a relief request prioritization board.
- **Solution & Outcome:** Needora provides an offline-first Material 3 mobile & web interface across four focused screens (**Board**, **Guides**, **Activity**, **Progress**) so users can explore prioritized relief requests, resolve missing information gaps safely, follow prevention/readiness/action checklists, practice triage decisions, and review saved results.

## 2. Screen Map & Bottom Navigation
Persistent Material 3 `NavigationBar` (`AppShell`):
1. **Board** (`BoardScreen`, `RequestDetailSheet`, `AddRequestScreen`) — Urgency-grouped relief requests, search, category & info-gap filters, gap verification, status/tier adjustment, and new request intake.
2. **Guides** (`GuidesScreen`) — Prevention, Readiness, and Appropriate Action playbooks with saved checklist completion.
3. **Activity** (`ActivityScreen`) — Interactive triage scenario challenge with scoring, safety/gap feedback, recommended triage order, and saved attempt history.
4. **Progress** (`ProgressScreen`) — Triage score metrics, board triage/gap counters, readiness completion bars, attempt detail modal, and confirmed local reset.

## 3. Data Model & Offline-First Persistence
- Storage: `shared_preferences` wrapped in `StorageService` (Android & Chrome/Web compatible, zero backend/login).
- Models (`lib/models/`): `ReliefRequest`, `PriorityTier`, `PrioritizationEngine`, `ReadinessGuide`, `ChecklistItem`, `TriageScenario`, `TriageChoice`, `ActivityResult`.
- Repositories (`lib/data/repositories/`): `ReliefRequestRepository`, `ReadinessGuideRepository`, `TriageSessionRepository`, `SeedRepository`.

## 4. Theme & Structure
- Material 3 light & dark themes (`AppTheme`, `ThemeController`) with high-contrast semantic `UrgencyToken` levels (`Critical`, `High`, `Moderate`, `Ready / Verified`, `Info gap`).
- Package ID: `com.example.needora` (`Source-Code/pubspec.yaml` -> `name: needora`).

## 5. Verification & CI Delivery
- GitHub Actions workflow (`.github/workflows/build.yml`) generates `android/` and `web/` platform runners if absent, runs `flutter analyze`, `flutter test`, `flutter build web --release`, `flutter build apk --release`, and `flutter build appbundle --release`, uploads APK & AAB artifacts, and publishes a GitHub Release with the APK.
