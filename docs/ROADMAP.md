# Implementation roadmap

## Current position
The Flutter Home and responsive navigation shell are implemented and verified in `Frontend/`, with top-level product and engineering documentation in `docs/`. The FastAPI service has not started; it is the next foundation slice.

The design conversation in `chat.txt` is closed enough to build. Remaining commercial and vendor choices are listed in `DECISIONS.md`. Do not reopen the product model before the foundation runs.

## How to proceed
One verifiable slice at a time. Do not generate the whole application, the intelligence stack, or every module directory up front.

1. Confirm the local toolchain: Git, Flutter, Dart, Python.
2. Build and verify the Flutter Home and responsive navigation shell in `Frontend/`.
3. Add the FastAPI process and health check in `Backend/`.
4. Connect the Flutter app to the backend health endpoint.
5. Add authentication and account boundaries.
6. Ship independent tasks end to end.
7. Add goals, projects, systems, and relationships only after that path is real.
8. Add context, deterministic intelligence, and Gemini only after the records they depend on exist.

## Milestone 0 — Repository and engineering foundation
Work in this order. Stop and verify at each step.

1. Tooling, environment example, and Git.
2. Flutter project in `Frontend/`: Riverpod, routing, design tokens, Home, and responsive navigation.
3. FastAPI process in `Backend/`: configuration, error handling, health, and readiness.
4. The running app calls the running health endpoint.

Formatting, linting, type checking, and a first test belong to this milestone. CI belongs here once the two processes exist. Do not add feature modules that this slice does not use.

## Milestone 1 — Core application and identity
- Authentication integration.
- User profile and account boundaries.
- Authentication-aware routing and account controls.
- Initial error, loading, and empty states.

## Milestone 2 — First product slice, then the rest of the core domain
Ship tasks first. A person can capture and complete tasks with no goal and no system.

Then, as separate slices:

- Life areas.
- Goals and goal lifecycle, including optional what, why, boundaries, plan, feasibility, and obstacles.
- Projects.
- Systems and versioning, including user-built, AI-proposed, and collaborative creation, and systems with no goal.
- Typed relationships among core entities, including conditional influences.

## Milestone 3 — Everyday operation
- Home workspace with attention, commitments, goal and system status, and recent observations.
- The same commitments as a flexible list and a scheduled timeline.
- Capture inbox.
- Repeated-deferral signals.
- Basic notifications and reminders.

## Milestone 4 — System operation
- Guided creation flow for all three modes.
- Structured system proposal and review.
- Connect systems to goals, tasks, cues, and life areas.
- Blueprint and operational-state tracking.
- Plan limits: one active system on the free plan, user-chosen, with the others paused and restorable. Independent tasks stay available.

## Milestone 5 — Personal context foundation
- Source records and provenance.
- Evidence and lifecycle states, managed by application code.
- Permission-aware retrieval.
- User correction, confirmation, exclusion, and history.
- Personal Data & Understanding.

## Milestone 6 — Deterministic intelligence
- Relationship traversal and impact analysis.
- Dependency and conflict detection.
- Capacity calculations.
- Schedule simulation and system diagnostics.
- Deferral and miss diagnosis where the rules are already defined.

## Milestone 7 — AI intelligence
- ADK workflow foundation.
- Structured Gemini outputs and bounded tools.
- System generation and contextual interpretation.
- Approval, audit, and resume after a delayed user decision.
- The first workflow to prove ADK: two systems competing for the same hours, a structured recommendation, a paused question, and a versioned proposal after the user answers.

## Milestone 8 — Reviews, insights, adaptation, and reporting
- Intentional and conditional reviews, with monthly checkpoints allowed on a schedule.
- Progress and deterioration across outcomes, behaviour, and system effectiveness.
- Adaptive alternatives.
- System effectiveness and version comparisons.
- Personal development reports and a historical view.

## Delivery rule
Each milestone is decomposed into small issues with acceptance criteria, tests, and explicit completion checks. Do not build intelligence before the underlying workflows and data exist. Do not build billing enforcement before systems can actually be created and paused.
