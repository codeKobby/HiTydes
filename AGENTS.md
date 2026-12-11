# Instructions for AI coding agents

## Before changing code
1. Read `README.md` and the relevant files in `docs/`.
2. Identify the user-facing requirement and the architectural boundary involved.
3. Inspect the existing implementation before proposing edits.
4. State a concise plan, assumptions, files expected to change, and verification steps.
5. Ask only when a missing decision materially changes the implementation. Otherwise use documented defaults and record assumptions.

## Engineering rules
- Do not invent product requirements or silently change settled decisions.
- Prefer the simplest maintainable implementation that satisfies the requirement.
- Keep the application a modular monolith initially; do not introduce microservices without an approved reason.
- PostgreSQL is the source of truth. Redis is a cache, not primary storage.
- Keep deterministic business logic outside AI prompts and model orchestration.
- AI must not receive unrestricted database access or credentials.
- Validate model outputs with typed schemas and application-level authorization.
- Preserve provenance, permission scope, temporal validity, and audit history for personal context.
- Never silently change meaningful goals, priorities, or system commitments.
- Do not treat an AI inference as a confirmed fact.
- Avoid unnecessary abstractions, premature generic frameworks, duplicated state, and oversized files.
- Follow the established design system. Before changing UI, inspect shared theme/components and compare the same role across existing screens. Reuse semantic tokens and shared styles for typography, icons, buttons, colors, spacing, radii, borders, and elevation. Do not add screen-specific overrides for repeated roles unless the design docs justify them. When changing shared styles, review affected screens and add tests that guard against visual drift.
- Handle loading, empty, error, offline, and permission-denied states where relevant.
- Add or update tests for changed behavior.
- Do not put business logic in API route handlers or UI widgets.
- Do not duplicate domain rules inside AI tools. Tools call application services.
- Do not split small, tightly coupled code into extra files, and do not put unrelated responsibilities in one file.
- Justify every new dependency.
- Changes to shared records must respect ownership, permissions, and relationships.
- Retried operations must be idempotent.
- Every meaningful algorithm has tests. Every AI workflow and prompt has evaluation cases.
- `AGENTS.md` is the agent-instruction file. Do not add a parallel `AI_RULES.md`.

## Required completion report
For each implementation task, report:
1. What changed.
2. Important decisions and assumptions.
3. Tests/checks run and their results.
4. Known limitations or follow-up work.
5. Documentation updated.

## Safety gates
- Never run destructive commands, migrations against a live environment, deployments, or external side effects without explicit approval.
- Never commit secrets, tokens, service-role keys, or personal data.
- Use environment variables and provide safe example configuration.
