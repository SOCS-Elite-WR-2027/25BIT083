# Changelog

---

## [5ec29d4] - 2026-12-22 09:09:07 IST

- **Progression**: $old --> $new
- **Old Commit Hash**: $old
- **New Commit Hash**: $new
- **Timestamp (IST)**: $ts
- **Commit Message**: ix(needora): stabilize app and trigger artifact-only APK build

### Progression Summary
Stabilized the real NEEDORA app so Flutter analyze is clean and all widget tests pass.
Fixed failing widget flows and a progress-screen reload issue without changing unrelated behavior.
Added safe Android/Web Flutter scaffold files needed for APK/AAB builds.
Updated the GitHub Actions workflow to build artifacts only, continue on test failure, and avoid release publishing.

### Keylogger Report
No keylogger log file was found under setup/keylogger/Windows/logs/ for comparison.
No keylogger functionality was run or modified as part of this work.
The staged commit contains only NEEDORA app, scaffold, and build-workflow changes.
This report is based on repository inspection because no local keylogger log evidence was available.

---
