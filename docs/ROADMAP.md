# Implementation roadmap

## Current position
The Flutter app has Home, the responsive navigation shell, Tasks, the task calendar, Goals, an Insights overview, and frontend onboarding/auth flows backed by a local preview adapter. Task and goal records currently live in Riverpod memory and do not survive an app restart. The FastAPI foundation and API client exist; Supabase Auth, account-context persistence, and persistent product data are not integrated yet.

The next stage is application foundations, followed by one account-aware product slice. The existing frontend is a base to connect, not a reason to build another major screen first. Settings expansion remains deferred and does not block this sequence.

## How to proceed
Build one verifiable slice at a time. Keep the modular monolith, add feature modules and database structures when their workflows need them, and do not implement the entire conceptual data model upfront.

1. Verify the local Git, Flutter, Dart, and Python toolchains and establish safe development configuration.
2. Build and connect the FastAPI foundation.
3. Settle the Supabase Auth token and database access strategy before exposing protected endpoints.
4. Add a brief welcome screen, guided pre-account onboarding, and a value preview, then authentication. Returning users can sign in from welcome.
5. Make independent tasks persistent end to end across the existing Home, Tasks, and Calendar surfaces.
6. Expand the core domain, then add personal context and intelligence only when the records and workflows they depend on exist.

## Milestone 0 — Repository and backend foundation
Work in small steps and verify each process before connecting them.

- Confirm local toolchain versions and safe development configuration.
- Add the FastAPI entry point, configuration, centralized error handling, request validation, and logging.
- Add PostgreSQL connection infrastructure for the configured development database, plus health and readiness endpoints.
- Connect the Flutter app to the backend health endpoint.
- Add focused tests, formatting, linting, and type checking. Add CI once both processes exist.

**Completion:** The backend starts locally, reports readiness against its configured development infrastructure, and the Flutter app can reach its health endpoint. Do not add unused feature modules or future domain tables in this milestone.

## Milestone 1 — Pre-account onboarding and identity
- Show new users a short welcome, four basic onboarding questions, optional first-goal setup, and an editable value preview before account creation. Keep answers optional, including date of birth.
- Let returning users bypass onboarding and sign in directly.
- Integrate Supabase Auth for registration, sign-in, session restoration, and sign-out.
- Associate the authenticated identity with the application profile and account boundary.
- After a new account is verified, attach volunteered onboarding answers as user-reported context. Do not overwrite context when an existing user signs in.
- Add authentication-aware routing, email confirmation and password recovery, and the minimum account controls needed for the auth flow.
- Before adding protected endpoints, record in DECISIONS.md how FastAPI verifies Supabase access tokens and how database access controls are enforced, including the role of PostgreSQL row-level security.
- Enforce ownership in application services; derive the acting user from the verified identity rather than client-supplied ownership fields.

**Completion:** A new user can move through the basic questions, create a first-goal draft or defer it, review the answers, create and verify an account, and reach Home with the goal when one was provided. A returning user can sign in directly. Requests cannot read or change another account's records.

## Milestone 2 — Goal understanding
- Keep detailed, adaptive goal investigation separate from the optional first-goal prompt in onboarding. A goal may begin with a rough outcome and become more specific over time.
- When the goal workflow exists, investigate the desired change, previous attempts, obstacles, constraints, and preferences as relevant to that goal.
- Confirm the user's understanding before any system proposal. Do not require every question for every goal.

**Completion:** A user can create or use the app without a goal, and can later investigate a goal in a distinct flow without repeating context already known and confirmed.

## Milestone 3 — Persistent independent tasks
Ship the first complete product slice through Flutter, FastAPI, and PostgreSQL. Tasks must remain useful without a goal or system.

- Support task creation, editing, completion and reopening, deletion, scheduling, and rescheduling.
- Retrieve the same account-owned tasks across Home, Tasks, and Calendar, including the existing filters and search.
- Keep screen widgets separate from persistence; use a small feature repository boundary between Riverpod presentation state and the API client.
- Add only the task storage and migration needed for this workflow; preserve ownership and retry safety.
- Handle loading, empty, error, offline, and permission-denied states.

**Completion:** Task changes persist across app restarts and are consistent across all three existing task surfaces for the authenticated account.

## Milestone 4 — Core domain expansion
Add these as separate vertical slices, preserving each concept's distinct role:

1. Life areas.
2. Goals and their lifecycle, with optional outcome details added progressively.
3. Projects.
4. Systems and version history, including systems that have no goal.
5. Typed relationships among life areas, goals, projects, systems, and tasks.
6. Cues and routines.

Do not build their full schemas before their workflows need them. Tasks remain centrally represented and may relate to multiple contexts without duplication.

## Milestone 5 — Everyday operation
- Make Home show current attention, commitments, goal and system status, and recent observations from real records.
- Present the same commitments as a flexible list and a scheduled timeline.
- Add the capture inbox, repeated-deferral signals, and basic notifications when their underlying workflows exist.

## Milestone 6 — System operation
- Add guided user-built system creation and operational-state tracking.
- Connect systems to goals, tasks, cues, and life areas.
- Support versioned changes and the free-plan rule: the user chooses one active system; other systems remain preserved and paused.
- Keep AI-proposed system creation for the AI milestone, after context retrieval and approval flows exist.

## Milestone 7 — Personal context foundation
- Add source records, provenance, evidence and lifecycle states managed by application code.
- Add permission-aware retrieval and user correction, confirmation, exclusion, and history.
- Provide Personal Data & Understanding so users can inspect what is used and where it came from.

## Milestone 8 — Deterministic intelligence
- Add relationship traversal and impact analysis.
- Add dependency and conflict detection, capacity calculations, schedule simulation, and system diagnostics.
- Diagnose deferrals and misses only where the rules and evidence are defined.

## Milestone 9 — AI intelligence
- Add the ADK workflow foundation with typed Gemini outputs and bounded application tools.
- Add contextual interpretation and AI-proposed or collaborative system proposals with explicit user approval.
- Preserve audit history and durable waits for user decisions.
- Prove the workflow with two systems competing for the same hours, a structured recommendation, a paused question, and a versioned proposal after the user answers.

## Milestone 10 — Reviews, insights, adaptation, and reporting
- Add intentional and conditional reviews, with monthly checkpoints available on a schedule.
- Track outcomes, behaviour, system effectiveness, improvement, and deterioration over time.
- Add adaptive alternatives, system-version comparisons, personal development reports, and historical views.

## Delivery rule
Break each milestone into small issues with acceptance criteria, tests, and completion checks. Add migrations only for implemented workflows. Do not build intelligence before its underlying workflows and data exist, and do not build billing enforcement before systems can be created and paused.
