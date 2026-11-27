# Data model direction

This is a conceptual model, not a final migration specification. Confirm constraints and cardinalities before implementing migrations.

## Core entities
- users / profiles
- life_area_classifications
- user_life_areas
- life_area_mappings
- goals
- projects
- systems
- system_versions
- tasks
- task_occurrences (where recurring definitions need generated instances)
- cues
- routines / schedule definitions
- personal_context_sources
- personal_context_records
- context_relationships
- recommendations
- recommendation_decisions
- activity_events
- notifications
- reviews / reflections

## Relationship principles
- A goal can connect to multiple systems.
- A system can support multiple goals.
- A task can be independent or related to multiple goals, systems, and projects.
- A goal/system/activity can relate to multiple life areas.
- Relationships should be typed and may carry conditions, strength, evidence, confidence, and validity periods.
- Preserve historical assignments when relationships change where needed for audit and reporting.

## Personal context record requirements
At minimum consider:
- source reference and source type
- evidence type: user-reported, observed, calculated, inferred, confirmed, disputed
- lifecycle status: current, under review, stale, superseded, rejected, expired, retired
- confidence and evidence references
- recorded_at, valid_from, valid_until
- permission/sensitivity scope
- supersedes / depends_on references
- created_by and processing provenance
- the condition that should trigger reassessment, when there is one

A source statement, an observation, an interpretation, and a confirmation are separate records. Replacing an interpretation does not overwrite the source.

Evidence status and lifecycle status are independent dimensions. A confirmed record can become stale; a user-reported record is evidence of what the user reported, not automatic objective verification.

## Plan-limited operation
Pausing a system because of a plan limit is not deletion and not a redesign. The system, its versions, and its relationships stay stored. An operating flag records which system is active for the account. Tasks that are independently useful remain addressable when a linked system is paused. See D-010.

## Storage strategy
PostgreSQL first, with relational tables and typed relationship tables. Use recursive queries or graph-oriented algorithms for traversal, cycles, and dependency analysis. Add a graph database only if demonstrated needs justify its operational cost. Use pgvector only for appropriate semantic retrieval, not as a replacement for relational queries.
