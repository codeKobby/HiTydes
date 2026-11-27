# Local development setup

## Current state
The Flutter project is in `Frontend/`, with its platform folders and `pubspec.yaml` directly inside that directory. The product and engineering specifications remain in the top-level `docs/` directory; `.gitignore` and repository instructions remain at the repository root. `chat.txt` is the design conversation these docs were checked against.

`AGENTS.md` is the agent-instruction file that the design conversation called `AI_RULES.md`.

A full starter archive was requested late in that conversation and was never produced. The following instruction replaced it: build one verified step at a time, and do not generate the whole application in one pass.

## Current implementation
The Flutter Home and four-destination responsive navigation shell are implemented in `Frontend/` with Riverpod and GoRouter. The backend, API client, authentication, onboarding, and task management have not started. The app opens directly to Home in this initial shell. The generated `com.example.hitydes` app identifier is provisional and must be replaced before release.

## Next step
Continue Milestone 0 in `ROADMAP.md`: establish the FastAPI process and health endpoint, then connect the Flutter client to it. Authentication and independent tasks come after both processes run. See D-012.

## Prerequisites
Install and verify:
- Git
- Flutter SDK and Dart SDK
- Android Studio or Android SDK command-line tools (for Android development)
- VS Code with Flutter and Dart extensions
- Python version selected for backend compatibility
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

## Environment files
- Commit `.env.example` with placeholder variable names only.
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
