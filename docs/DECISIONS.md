# Architecture decision record

Record decisions that materially affect product behavior, data, security, or system architecture. Include date, context, decision, alternatives, and consequences.

Dates below are the design-conversation lock, recorded in the repository on 2026-11-27. The source conversation is `chat.txt`.

## Accepted baseline decisions

### D-001 — Modular monolith initially
**Decision:** Start with a modular monolith rather than microservices.  
**Reason:** Reduce operational complexity while preserving clear domain boundaries.

### D-002 — PostgreSQL is the source of truth
**Decision:** Use Supabase PostgreSQL as canonical storage; Redis is disposable cache.  
**Reason:** Strong relational integrity and transactional consistency suit the initial domain.

### D-003 — Hybrid deterministic and AI intelligence
**Decision:** Deterministic application logic handles measurable work; AI handles reasoning that needs interpretation; orchestration coordinates them. Intelligence responsibilities are capabilities over one personal-context model, not a set of autonomous agents.  
**Reason:** Reliability, cost control, explainability, and testability.

### D-004 — No chat-first interface initially
**Decision:** Present intelligence through structured UI, insights, notifications, input requests, and reports.  
**Reason:** Hitydes is an intelligence-driven personal systems product, not a chatbot.

### D-005 — Personal context is provenance- and time-aware
**Decision:** Preserve source, evidence type, confidence, permissions, and lifecycle independently. Evidence status and lifecycle status are separate. Inferences stay hypotheses until the user confirms them. Confidence, freshness, relevance, and permission are separate gates. A lifecycle manager in application code records and retires context; the model may propose interpretations and contradictions.  
**Reason:** Prevent outdated or inferred information from silently becoming truth.

### D-006 — Google ADK is the working orchestrator
**Date:** 2026-11-27  
**Decision:** Implement AI workflows with Google ADK and Gemini. Do not block the application foundation on an ADK-versus-Pydantic-AI prototype.  
**Alternatives:** LangGraph, Pydantic AI, OpenAI Agents SDK. An earlier pass recommended a head-to-head prototype before choosing.  
**Consequences:** The first real workflow, conflict detection with a paused human decision and a versioned system proposal, is the test of ADK. Revisit the framework only if that workflow fails on reliability, resume behaviour, or model constraints. Pydantic remains the validation library either way.

### D-007 — System creation supports three modes
**Date:** 2026-11-27  
**Decision:** Support user-built, AI-proposed, and collaborative system creation. A system may exist with no linked goal.  
**Reason:** Some people want a routine or household arrangement without a personal-development goal, and some want to start from a proposal rather than a blank structure.

### D-008 — Reviews are intentional or conditional
**Date:** 2026-11-27  
**Decision:** The user may review at any time. Hitydes suggests a review only for a defined condition, explains why, and accepts postpone, dismiss, or complete. Daily and weekly reviews are contextual. A monthly checkpoint may be scheduled. Track improvement and deterioration across outcomes, behaviour, and system effectiveness, including areas with no goal.  
**Reason:** Reflection should change a decision or a system. Fixed nagging does not.

### D-009 — Hybrid day workspace
**Date:** 2026-11-27  
**Decision:** Home shows one set of commitments as both a flexible list and a chronological timeline. Scheduled items have times. Flexible priorities do not require a slot.  
**Alternatives:** Task-list first, or timeline first.  
**Reason:** A calendar and a list solve different problems. Neither should be the only way to organize a day.

### D-010 — Plan limits pause systems; they do not delete them
**Date:** 2026-11-27  
**Decision:** Ending a trial or subscription preserves every system, its history, and its relationships. The free plan runs one system at a time. The user chooses the active system; the others pause. Switching the active system is allowed. Resubscribing restores paused systems. Tasks that are still independently useful stay available.  
**Reason:** Access control should not hold the user's data hostage.  
**Open parameter:** Trial duration. The working assumption is seven days.

### D-011 — Personal understanding is inspectable
**Date:** 2026-11-27  
**Decision:** Provide a Personal Data & Understanding surface for source, inference versus confirmation, use by intelligence, and correction, exclusion, or deletion.  
**Reason:** An evolving model of a person cannot be a black box.

### D-012 — Repository shape and first product slice
**Date:** 2026-11-27  
**Decision:** One Git repository has top-level `Frontend`, `Backend`, and `docs` boundaries, plus root-level repository configuration. `Frontend` is the Flutter project root, so its platform folders, `lib`, `test`, and `pubspec.yaml` live directly under it. Add `Backend` when backend work begins; keep the OpenAPI schema there and generated client code in `Frontend`. Create other directories only when a slice needs them. After the app shell and authentication exist, the first product slice is independent task management, from the Flutter screen through the API to PostgreSQL.  
**Reason:** Tasks are useful without goals or systems, and they prove the client, API, auth, and persistence path before system intelligence.

### D-013 — Durable waits live in PostgreSQL first
**Date:** 2026-11-27  
**Decision:** Persist paused workflow state in PostgreSQL. Introduce Temporal only when long-running human waits outgrow that approach.  
**Reason:** The product needs resume behaviour early. It does not need another operational system on day one.

### D-014 — Structured, gated implementation
**Date:** 2026-11-27  
**Decision:** Build with repository documentation, small verifiable slices, and review gates. Agent instructions live in `AGENTS.md`.  
**Alternatives:** Ad-hoc generation in an editor, or a one-shot scaffold of every planned file. The one-shot archive was requested and never produced. The next instruction was to build and verify one step at a time.  
**Reason:** Keep implementation traceable to the product and architecture, and avoid a tree of empty modules.

### D-015 — Basic onboarding precedes account creation
**Date:** 2026-12-16
**Decision:** New users see a brief welcome screen, then a guided sequence of optional personal-context prompts before an editable value preview and account creation. The sequence has no global Skip action, and users may continue without answering. Date of birth is optional and its purpose is explained. Returning users can sign in from welcome. Attach answers to a new account only after verification and retain them as user-reported context. Goal investigation and system design remain separate and optional.
**Reason:** Show product value before asking for an account while respecting choice and avoiding a mandatory goal questionnaire.

### D-016 — Frontend authentication uses a replaceable repository boundary
**Date:** 2026-12-16
**Decision:** Build onboarding and authentication UI against an `AuthRepository` contract with a local preview adapter. Connect Supabase Auth and account-context persistence when the backend integration contract is ready. The local adapter must clearly identify preview-only behavior and must not claim to send email or contact Apple or Google.
**Reason:** Finish and review the frontend flow without coupling its screens to an unfinished backend or misleading users about authentication.

## Proposed decisions requiring validation
- How Flutter and FastAPI share Supabase authentication. Supabase is the working platform for PostgreSQL, auth, and file storage. The token flow is not settled.
- Flutter state-management conventions beyond Riverpod, and feature-folder depth. The target feature split is data, domain, and presentation, combined when a feature is still small.
- API versioning and error-response standard.
- Background worker and job-queue choice.
- CI provider and deployment targets.
- Exact Gemini model selection and ADK versions.
- Trial length and any other commercial limits beyond one active system on the free plan.
- Observability product. Langfuse is a candidate for model traces, latency, token usage, and evaluations.
