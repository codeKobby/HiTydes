# Initial requirements

This is a living baseline. Requirements should become testable acceptance criteria before implementation.

## Functional requirements
- Users can capture commitments, ideas, and responsibilities without organizing them immediately.
- Users can create and manage ordinary tasks without creating goals or systems.
- Users can create goals and choose their lifecycle state.
- Goal records can hold outcome, reasons, boundaries, plan, feasibility, and obstacles as those become known. Creation does not require every field.
- Users can create systems through a guided, structured workflow in any of three modes: user-built, AI-proposed, or collaborative.
- Users can create a system that is not linked to a goal.
- Systems contain a blueprint and track operational reality over time.
- Systems can support multiple goals; goals can be supported by multiple systems.
- Tasks can be linked to multiple relevant contexts without duplicate task records.
- Projects are distinct from goals and systems, and may exist independently or connect to multiple goals and systems.
- Cues are distinct from tasks and activity completion.
- The daily workspace can show the same commitments as a flexible list and as a timeline of scheduled items.
- Repeatedly deferred work is surfaced for diagnosis rather than only rescheduled.
- Hitydes can represent influence and dependency relationships between life factors, goals, systems, routines, and tasks. Relationships may be conditional.
- Users can review, modify, approve, or reject significant AI recommendations.
- Users can start a review themselves. Hitydes may suggest one only when a stated condition is met, with a reason, and the user can postpone, dismiss, or complete it.
- Monthly development checkpoints may be scheduled. Daily and weekly reviews are contextual by default.
- Progress and deterioration can be represented for outcomes, behaviour, and system effectiveness, including areas with no active goal.
- Journal entries, reviews, clarifications, and surveys can create personal-context evidence without being treated as verified fact by default.
- Personal context records preserve source, evidence type, confidence, permission, and temporal validity.
- Users can inspect what Hitydes knows, where it came from, whether it is inferred or confirmed, and whether intelligence is using it.
- Users can correct, dispute, exclude, or delete personal context subject to clear data controls.
- Meaningful system redesigns create versions rather than overwriting history.
- Insights and reports distinguish observed facts from hypotheses.
- When plan limits allow only one operating system, the user chooses which system stays active. Other systems pause. History remains. Independently useful tasks remain available. Restoring the plan restores paused systems.

## Non-functional requirements
- Secure tenant isolation and authorization.
- Typed validation at API boundaries and for model outputs.
- Auditability for significant recommendations and changes.
- Accessible, responsive, consistent UI.
- Testable domain logic independent of UI and AI provider.
- Observability for latency, failures, model usage, and cost.
- Graceful handling of network failure and background job retries.
- Retried recommendations, relationship writes, and system versions do not create duplicate records.
- Workflows that wait on a person must persist the trigger, the question, the evidence considered, and the pending decision across restarts.

## Initial exclusions
- No chat-first product experience.
- No microservices at launch.
- No unrestricted model access to SQL or user data.
- No assumption that location, activity, or correlation proves intent or causation.
- No automatic major changes to goals, priorities, or systems.
- No random or compulsory daily or weekly reflection prompts.
- No deletion or concealment of systems solely because a trial or subscription ended.
