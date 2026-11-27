# Product specification

## Vision
Hitydes is a personal systems management platform. It helps people understand what shapes their lives, define meaningful outcomes, build systems that support those outcomes, and continuously adapt those systems to changing circumstances.

## What it is
A system for managing personal development through goals, systems, projects, tasks, cues, context, feedback, and intelligent coordination.

## What it is not
- Not merely a todo list, habit tracker, calendar, journal, or chatbot.
- Not a productivity-score application.
- Not a rigid life planner that requires every life area to have a goal.
- Not an autonomous agent that silently makes significant personal decisions.
- Not a mandatory questionnaire. Frameworks such as GPS inform goal intelligence; they are not forms every user must complete before a goal exists.

## Core concepts
- **Life area:** A domain of life. Areas may use standard internal classifications and user-defined organization. Areas are not goals. Responsibilities in an area can matter even when the user has no goal there.
- **Goal:** An outcome or change a person wants.
- **System:** A blueprint and operational state that supports one or more goals, or exists independently.
- **Project:** A bounded body of work with a deliverable or endpoint. A project is not a goal and not a system. Projects may stand alone or connect to multiple goals and systems.
- **Task:** A concrete action. It may be independent or linked to multiple goals, systems, and projects.
- **Cue:** A prompt or environmental trigger intended to make a future action easier. Completing a cue does not complete the activity it supports.
- **Personal context:** Time-aware information about circumstances, preferences, behaviour, patterns, and relationships, with provenance and permissions.

## Underlying capabilities
Capture, prioritize, autopilot, and review are capabilities used across the product. They are not separate modules or navigation destinations.

- **Capture:** Get commitments, ideas, and responsibilities out of the user's head into one inbox before organizing them.
- **Prioritize:** Judge attention using urgency, importance, active goals, standing responsibilities, capacity, and deferred work.
- **Autopilot:** Turn repeated decisions into routines, defaults, cues, and checklists.
- **Review:** Look at progress and whether the supporting structure still fits, when the user asks or when conditions justify it.

Life balance is part of prioritization. Active goals must not be allowed to hide neglected responsibilities in other areas.

## Product principles
1. Whole-life awareness without forcing whole-life management.
2. User-created and AI-suggested goals; users approve goals.
3. Goals may be active, paused, deferred, or aspirational.
4. Systems may support multiple goals or exist independently.
5. Tasks are centrally represented and can be linked in multiple contexts without duplication.
6. Missed activities and repeated deferrals are information about the system, the estimate, the priority, or capacity. They are not automatic personal failure, and they are not silently moved to tomorrow forever.
7. System redesigns are versioned; history is preserved.
8. Recommendations explain evidence, assumptions, uncertainty, and consequences.
9. Significant changes require explicit user approval.
10. Reports assess meaningful outcomes, behaviour, system effectiveness, adaptability, obstacles, and deterioration—not just task completion.
11. One area of life must not silently consume attention while other standing responsibilities deteriorate.

## Goals
Goal intelligence should progressively establish what is needed. It should not block creation on a fixed question set.

When the information is available or becomes useful, Hitydes should be able to represent:

- **What:** The specific outcome.
- **Why:** Why the person values it, preferring intrinsic reasons over obligation.
- **Boundaries:** What the person does not want to sacrifice while pursuing it.
- **Plan:** The major moves that could produce the outcome.
- **Feasibility:** Whether that plan can work in the person's actual circumstances.
- **Obstacles:** What could block progress, and what alternatives exist.

A vague intention can exist first. Specificity, motivation, boundaries, and a viable path are developed as the goal is used, not demanded up front.

## Systems
Users can build a system in any of three ways:

- **User-built:** The user chooses the components and arrangements.
- **AI-proposed:** Hitydes proposes a complete system from the goal and available context. The user reviews it before it becomes active.
- **Collaborative:** Hitydes proposes a starting structure and the user modifies it.

A system is a working arrangement, not a reminder list. For a punctuality goal, that can include desired arrival times, preparation, departure, travel buffer, cues, backups, and feedback when something fails. Components are conditional: an afternoon commitment may not depend on waking early.

Systems may exist with no goal, such as a morning routine or household arrangement.

## Everyday operation
The home workspace should answer:

- What needs my attention?
- What commitments do I have?
- How are my active goals and systems doing?
- Has Hitydes noticed anything important?

Daily planning is hybrid. The same commitments appear as a flexible list and as a chronological timeline. Scheduled commitments have a time. Flexible priorities matter today but do not need a slot. Not every task is placed on a clock.

A closed daily list is a capacity aid, not a rule that every user must time-block the day.

Repeated deferral is a signal to investigate: the item may not matter, the effort may be wrong, something else keeps winning, capacity may be missing, or the surrounding system may be poorly designed.

## Reviews and reflection
Reviews are intentional or conditional. They are not random, and they are not compulsory rituals.

- **Intentional:** The user chooses when to review.
- **Conditional:** Hitydes suggests a review when a defined situation justifies it, explains why, and lets the user postpone, dismiss, or complete it. Depth matches the situation. Do not prompt again for an issue the user has already addressed.

Frequency:

- Daily reflection is contextual, only when it would help.
- Weekly review is contextual, not a fixed automatic ritual.
- A monthly development checkpoint may run on a chosen interval.
- Conditional reviews fire on meaningful changes, patterns, or problems.

Useful conditional triggers include repeated misses, goals competing for the same time or resources, a major change in circumstances, a stalled goal despite effort, and a system producing unexpected results.

## Progress
Progress is judged on three dimensions:

- **Outcomes:** Is the person closer to what they wanted?
- **Behaviour:** Are actions and patterns changing?
- **System effectiveness:** Is the structure actually supporting those changes?

Hitydes also watches for deterioration, including in areas with no explicit goal. A monthly checkpoint may look at that on a fixed interval. Other deterioration signals stay contextual.

Evidence can arrive through the journal, reviews, clarifications, and surveys. Each channel feeds personal context. A journal entry or survey answer is what was reported, not automatic objective fact.

## Insights and reporting
- **Immediate insights:** Observations surfaced when they matter.
- **Periodic reports:** A monthly view of outcomes, behaviour, systems, life balance, and emerging concerns.
- **Historical view:** How circumstances, goals, behaviour, and systems have changed.

Insights distinguish observed facts from hypotheses.

## Personal data and understanding
Users need a Personal Data & Understanding area. It shows what Hitydes knows, where each item came from, what was inferred versus confirmed, which items intelligence is using, and how to correct, exclude, or delete them. Understanding of a person is inspectable.

## Plans and system access
All systems, their history, tasks, and relationships are retained when a trial or subscription ends. Data is not deleted or hidden to force payment.

The free plan operates one system at a time. When access drops from multiple systems to one, the user chooses which system stays active. The others become paused. The user may switch the active system, and cannot operate several systems at once on the free plan. Subscribing again restores the preserved systems.

Tasks and commitments that also exist independently remain available when a linked system is paused.

Trial length is a product parameter. The working assumption is seven days, and it is not yet validated as a final commercial decision. See `DECISIONS.md`.

## Intelligence principle
Hitydes combines:

- Deterministic algorithms for measurable calculations, rules, dependency analysis, capacity, scheduling, and simulations.
- AI for ambiguous interpretation, contextual reasoning, system proposals, and complex adaptation.
- Orchestration to retrieve relevant context, choose tools and models, validate outputs, and enforce permissions.

The application controls data. Algorithms control measurable calculations. Orchestration controls execution. AI handles reasoning that genuinely requires it.

## Initial interface direction
No chat-first interface in the initial product. Intelligence is surfaced through dashboards, structured insights, visualizations, notifications, input requests, reviews, and reports. Free text or voice may be used within journals and structured feedback.

## Open decisions
Decisions not yet validated should be recorded in `DECISIONS.md`, not silently treated as settled requirements.
