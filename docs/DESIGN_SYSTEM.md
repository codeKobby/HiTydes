# Design system

## Direction
Professional, calm, clear, minimal, and information-rich without visual noise. The interface should feel like a dependable personal operating environment, not a generic AI dashboard.

## Rules
- Establish design tokens before building feature screens.
- Use consistent typography, spacing, color, elevation, borders, and radii.
- Avoid gratuitous gradients, decorative eyebrows, excessive cards, and arbitrary visual effects.
- Use color semantically and accessibly.
- Prefer clear hierarchy and whitespace over decoration.
- Design loading, empty, error, offline, and permission states.
- Make structured information scannable; use visualizations only when they improve understanding.
- Avoid using a single productivity score or completion percentage as the dominant representation of personal development.

## Navigation direction
Hybrid navigation: bottom navigation below 840 logical pixels and a sidebar on larger windows. The four primary destinations are Home, Tasks, Insights, and Goals. Goals contains Overview, Goals, and Systems; Systems is not a separate primary destination. Journal should be accessible through a dedicated action or relevant workflow. Profile, settings, and Personal Data & Understanding live under account controls.

Home is an operating surface: what needs attention, today's scheduled and flexible commitments, active goals and systems, and recent observations. It is not a chat transcript and not a single score.

The first Home implementation includes the brand header, a selectable weekly calendar, a daily overview of Scheduled, Anytime, and Completed task counts, and today's activities. The three overview cards use the same neutral styling and show task counts rather than progress percentages. The initial empty shell shows zero for all three counts and does not create sample tasks, goals, observations, notifications, or progress.

The selected day uses the forest-green primary token. Week navigation uses horizontal swipes, and the displayed week heading opens the date picker without separate calendar or arrow controls.

## Initial theme tokens
The Flutter theme centralizes the proposed forest-green and neutral palette, semantic status colors, spacing scale, and restrained radii in `Frontend/lib/core/theme/`. The palette values are provisional and can be revised in the shared theme without changing individual screens.

## Implementation rule
Do not invent a new style for an individual screen. Update tokens or reusable components when a genuine system-level change is needed.
