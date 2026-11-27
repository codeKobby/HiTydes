# Architecture baseline

## High-level shape
Start with a modular monolith and explicit module boundaries. Split services only when scale, deployment independence, or team ownership justifies it.

Intelligence responsibilities are capabilities that share one personal-context model. They are not independent agents coordinating with each other.

## Repository shape
One Git repository with clear top-level boundaries. Create directories only when a slice needs them.

- `Frontend` — the Flutter project root. Flutter-managed platform folders (`android`, `ios`, `web`, and desktop targets), `lib`, `test`, and `pubspec.yaml` live directly here. Shared foundations live under `Frontend/lib/core`; features live under `Frontend/lib/features` and split into data, domain, and presentation when their size justifies it.
- `Backend` — the FastAPI application, added when backend work begins. A module owns its routes, schemas, domain rules, use cases, and persistence. Combine those layers while the module is small. Routes do not contain business rules. There is no single project-wide `models.py`.
- `Backend/app/intelligence` — separate trees for algorithms (capacity, dependencies, conflicts, scheduling, patterns, system effectiveness), AI prompts, tools, workflows, and schemas, plus orchestration, policies (permission, approval, autonomy), and evaluations. Prompts live in their own files, with system instructions separate from task instructions. A tool is a thin, registered wrapper. A workflow coordinates work and does not reimplement domain rules. A coordinator chooses the workflow, model, tools, and context.
- `Backend/app/workers` — background jobs. Add this when a job exists.
- `docs` — product, design, and engineering specifications for the whole repository. Keep repository-wide configuration such as `.gitignore` at the root as well.
- `infra`, `scripts` — add when a slice needs them.

The Flutter app talks to the backend through documented HTTP contracts. FastAPI publishes the OpenAPI spec used to check or generate the Dart client; the API schema belongs with `Backend`, and generated client code belongs with `Frontend`. Supabase provides PostgreSQL, authentication, and file storage. Python owns intelligence workflows. Supabase Edge Functions do not own orchestration. Alembic owns schema migrations. How the Flutter client and the API share Supabase auth is still an open integration choice. See `DECISIONS.md`.

## Proposed stack
- Flutter + Riverpod client
- Python + FastAPI backend
- Supabase PostgreSQL as source of truth
- Redis for scoped cache and coordination where appropriate
- Python background workers for asynchronous and periodic work
- Google ADK for AI workflow orchestration
- Gemini via Google Gen AI SDK
- Pydantic for request, domain-boundary, and model-output validation
- Alembic for database migrations
- pgvector selectively for semantic retrieval of unstructured content

## Logical backend modules
- Identity and access
- Goals and life areas
- Systems and system versions
- Tasks, projects, routines, and cues
- Personal context
- Relationships and coordination
- Deterministic intelligence
- AI workflows and model routing
- Notifications and user decisions
- Reporting and insights

These are logical boundaries, not necessarily separate deployable services.

## Responsibility boundaries
- Client: presentation, interaction, local UI state.
- API/application layer: authorization, validation, use-case orchestration.
- Domain services: business rules and deterministic calculations.
- PostgreSQL: canonical persisted state and history.
- Redis: disposable cache; never the source of truth.
- Workers: retries, scheduled evaluations, long-running background jobs.
- ADK/Gemini: selected reasoning workflows, not general control of the application.

## AI tool security
Models may call narrowly scoped application tools. Every tool must enforce authentication, ownership, permissions, validated inputs, bounded result sizes, and audit logging. No unrestricted SQL, credentials, or direct model mutation of important records.

## Context retrieval
Use task-specific, permission-aware retrieval. Retrieve summaries first, then supporting evidence when needed. Do not put a user's entire history into every prompt. Preserve evidence identifiers and provenance in AI workflow inputs and outputs.

## Caching
Cache only derived/reusable data. Scope personalized cache entries by user, permission scope, and relevant context/version identifiers. Invalidate when source data or permissions change.

## Workflow durability
When a workflow asks the user something and waits, PostgreSQL stores the trigger, the related records, the evidence considered, the question, and the pending decision. Workers resume from that state. Temporal is a later option if those waits outgrow database-backed state. See D-013.

## Deployment and secrets
Use separate development, staging, and production configuration. Secrets belong in environment variables or a managed secret store, never in source control. Do not run production migrations or deployments without explicit approval.
