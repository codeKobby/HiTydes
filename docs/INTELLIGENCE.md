# Intelligence architecture

## Core principle
Predetermine useful domain relationships where possible; do not ask AI to rediscover known relationships on every event.

## Three cooperating layers
1. **Deterministic intelligence:** rules, calculations, dependency graphs, conflict detection, capacity models, scheduling, trend calculations, simulations, and measurable pattern detection.
2. **AI intelligence:** interpretation of ambiguous context, explanations, complex relationship reasoning, system proposals, and nuanced adaptation.
3. **Orchestration:** selects workflows, retrieves permission-appropriate context, chooses tools/models, validates results, and applies approval policies.

## Relationship model
Represent typed relationships such as supports, conflicts_with, depends_on, influences, and associated_with. Relationships may be conditional, directional, weighted, time-bound, and evidence-backed.

Example: a punctuality goal for a morning commitment may be influenced by sleep, preparation, departure time, and traffic. An afternoon appointment may not depend materially on waking early. Relationships must be contextual rather than rigid universal rules.

During goal and system creation, Hitydes records the influences that are already known, including which tasks and steps those influences apply to. A task can state the outcome it serves and the factors that affect it. Relationships carry conditions and strength. Some come from domain knowledge established at creation. Others are discovered later from evidence. Discovery proposes a relationship. It does not confirm one on its own.

## Change-impact workflow
1. A source event or updated context is recorded.
2. Deterministic logic identifies directly connected records and evaluates conditions.
3. Algorithms resolve measurable or rule-governed consequences where possible.
4. If ambiguity or complex interpretation remains, the orchestrator sends a compact evidence package to an AI workflow.
5. AI may call bounded algorithmic tools, such as dependency analysis, capacity calculation, or schedule simulation.
6. Backend validates the proposed result and its evidence.
7. User approval is requested when the change is significant.
8. Decisions and outcomes are recorded for later evaluation.

## Model boundaries
- AI may propose relationships; it cannot silently make an uncertain relationship a confirmed fact.
- Deterministic outputs must be distinguishable from statistical estimates and AI interpretations.
- A missed task does not automatically require an AI call.
- Do not route every deterministic operation through ADK.
- Tool outputs should be compact, structured, and evidence-linked.

## Initial deterministic capabilities
- Relationship traversal and impact analysis
- Goal/system dependency and conflict detection
- Capacity and workload calculations
- Scheduling and resource allocation
- Recurrence and occurrence generation
- Frequency and trend calculations
- System blueprint-versus-operation comparisons

## Context lifecycle
A lifecycle manager in application code records context, keeps provenance, judges freshness, detects contradictions and dependencies, and decides what may be retrieved. The model may propose an interpretation or a contradiction. It does not write lifecycle state on its own.

Confidence, freshness, relevance, and permission are four checks. A record can be reliable and outdated, relevant and unconfirmed, or accurate and blocked because permission was revoked.

Rejecting an interpretation keeps the underlying evidence, stops treating the interpretation as truth, and marks dependent recommendations for reassessment.

A source statement, an observation, an interpretation, and a user confirmation are separate records. The original statement stays intact when the interpretation changes.

Context changes through five mechanisms. A significant event can force reassessment. Temporary information can expire or go stale. A contradiction opens review instead of a silent overwrite. The user can correct, confirm, dispute, exclude, or delete. Background checks can retire stale context without asking a question that does not change a decision. Stable preferences do not need an expiry date.

## Repeated deferral and missed work
A miss or a repeated deferral is a deterministic signal first. Algorithms look at linked influences, capacity, and priority before any model is called. AI is involved only when the remaining question is ambiguous. See the product rules in `PRODUCT.md`.

## Goal and system proposals
Goal proposals may progressively fill outcome, reasons, boundaries, plan, feasibility, and obstacles. System proposals may be a full draft, a revision of a user-built system, or absent when the user is building the system themselves. None of these writes become active without the approval rules.

## Applying a result
Saving a recommendation, a relationship, or a system version is idempotent. A retry records the same decision once. The previous system version remains.

## Evaluation cases
The first intelligence evaluations are:

- Three goals compete for the same evening hours.
- Workouts are missed repeatedly and the user has not said why.
- Sleep gets worse while learning activity increases.
- A job change makes existing systems impractical.
- A journal entry conflicts with activity history.

A passing case names the problem, separates evidence from assumption, asks a useful question when one is needed, and proposes a change a person could accept. These cases arrive with the workflows, not before the data exists.

## Initial AI capabilities
Add only after the relevant data and workflows exist:
- Context interpretation
- System generation and revision proposals
- Ambiguous behavioural pattern interpretation
- Complex goal coordination
- Context-aware adaptation recommendations
