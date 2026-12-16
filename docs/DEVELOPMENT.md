# Local development setup

## Current state
The Flutter project is in `Frontend/`, with its platform folders and `pubspec.yaml` directly inside that directory. The product and engineering specifications remain in the top-level `docs/` directory; `.gitignore` and repository instructions remain at the repository root. `chat.txt` is the design conversation these docs were checked against.

`AGENTS.md` is the agent-instruction file that the design conversation called `AI_RULES.md`.

A full starter archive was requested late in that conversation and was never produced. The following instruction replaced it: build one verified step at a time, and do not generate the whole application in one pass.

## Current implementation
The Flutter Home and five-destination responsive navigation shell are implemented in `Frontend/` with Riverpod and GoRouter. Bottom navigation and the expanded sidebar appear only on Home, Tasks, Insights, Goals, and Settings. Inner pages, including the task calendar, profile details, notifications, and Needs Your Input, are routed outside the shell and show no primary navigation. Settings contains the profile entry and portrait removed from Home. The Tasks page supports session-only task capture, editing, completion, deletion, filters, and search. Its calendar icon opens a dedicated task calendar with a Syncfusion Month view and an app-built Timeline view. The month view marks scheduled, incomplete tasks; the selected-day agenda and timeline continue to read the Riverpod task state. The Goals page uses the shared Hitydes design system, with a status summary, active-status filter, importance/name sort, milestone indicator, and Systems navigation. It supports session-only goal capture, editing, deletion, and active, completed, paused, deferred, or aspirational status. Goal records currently contain an outcome, optional reason, importance, and optional target date; they do not survive an app restart. Milestones, completion counts, and system-derived attention signals are not persisted or calculated, so the page does not seed sample numbers or progress. Systems are not yet manageable in the client. Tasks start empty and remain in Riverpod memory only; they do not survive an app restart. The backend, API client, authentication, onboarding, and end-to-end task management have not started. The app opens directly to Home in this initial shell. The generated `com.example.hitydes` app identifier is provisional and must be replaced before release.

Adding or removing a primary shell branch requires a full app restart during development so GoRouter rebuilds the stateful shell with the new branch count. The shell also limits visible destinations to the branch count and ignores any stale out-of-range selection.

## Next step
Start Milestone 0 in ROADMAP.md: establish the FastAPI process, development database connection, health and readiness checks, and Flutter health check. Then complete Milestone 1: new users see a welcome screen, brief guided onboarding, and a value preview before authentication; returning users can sign in from welcome. Keep each onboarding answer optional and omit a global skip action. Before protected endpoints, record the Supabase token verification and database access strategy in DECISIONS.md. Then make the existing independent task flow persistent across Home, Tasks, and Calendar. Settings expansion can remain deferred. See D-012.

## Prerequisites
Install and verify:
- Git
- Flutter SDK 3.50.0 or newer; Dart 3.14.0 — the dependency lockfile requires Dart `>=3.14.0 <4.0.0`, and `Frontend/pubspec.yaml` constrains the SDK to `^3.14.0`
- Android Studio or Android SDK command-line tools (for Android development)
- For Android builds, JDK 17 or newer; this project pins Android Gradle Plugin 9.3.1 and Gradle 9.9.3 and uses AGP's built-in Kotlin under `Frontend/android/`
- VS Code with Flutter and Dart extensions
- Python 3.15.2 is installed locally; the backend's supported Python version is not yet selected — do not treat the installed Python as the backend target
- A Supabase project for hosted development, or a local Supabase setup
- Redis for local backend workflows that require caching/jobs

## Initial verification
Run these in a terminal and record the output:
```bash
git --version
flutter --version
dart --version
flutter doctor -v
python --version
```

Do not assume a tool is installed because an editor extension exists.

### Verified local toolchain (12/13/2026)
- Git: 2.51.2 (`git version 2.51.2.windows.1`)
- Flutter SDK: 3.50.1 (channel stable) at `C:\Users\kgeor\develop\flutter-sdk-3.50.1` — documented minimum remains 3.50.0
- Dart: 3.14.0 (stable)
- Python: 3.15.2 (installed locally; not selected as the backend's supported version)
- `flutter doctor -v`: Flutter, Windows, the Android toolchain (SDK 36.1.0, all licenses accepted), Chrome, network resources, and the connected devices (itel A632W, Windows, Chrome, Edge) all pass. Visual Studio is not installed, so Windows desktop builds are unavailable until the "Desktop development with C++" workload is added; multiple adb binaries are reported as a potential conflict. These are pre-existing findings, not changes required by this check.
- Version checks used a process-scoped Git safe-directory for the Flutter SDK (`GIT_CONFIG_COUNT=1`, `GIT_CONFIG_KEY_0=safe.directory`, `GIT_CONFIG_VALUE_0=C:/Users/kgeor/develop/flutter-sdk-3.50.1`) rather than changing global Git configuration.

## Environment files
- `.env` and `.env.local` (and any `.env.*`) are ignored by `.gitignore` and must never be committed.
- `.env.example` is re-included by the `!.env.example` rule, so it remains eligible for tracking; creating it with placeholder variable names is deferred until backend settings are defined.
- Keep real credentials in untracked local environment files or a secret manager.
- Never put Supabase service-role keys or Gemini API keys in the Flutter client.
- Client-side configuration must contain only values designed to be public.

## Development workflow
1. Create a focused branch for each feature or fix.
2. Read relevant docs and inspect current code.
3. Write acceptance criteria.
4. Implement the smallest complete vertical slice.
5. Run formatter, linter, type checks, and tests.
6. Review security, permissions, error states, and UI consistency.
7. Update docs and report the result.
