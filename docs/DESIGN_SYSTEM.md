# Design system

## Direction
Professional, calm, clear, minimal, and information-rich without visual noise. The interface should feel like a dependable personal operating environment, not a generic AI dashboard.

## Rules
- Establish design tokens before building feature screens.
- Use consistent typography, spacing, color, elevation, borders, and radii.
- Repeated roles use the same semantic style across screens. Page titles, brand wordmarks, section headings, controls, and header actions must not drift between destinations.
- Before adding a UI style, inspect the shared theme and existing examples of that role. Prefer shared tokens and components; document any intentional exception.
- Avoid gratuitous gradients, decorative eyebrows, excessive cards, and arbitrary visual effects.
- Use color semantically and accessibly.
- Prefer clear hierarchy and whitespace over decoration.
- Design loading, empty, error, offline, and permission states.
- Empty states give users a clear next step; search results distinguish no matches from an empty data set and provide a reset path.
- Confirm meaningful actions with concise feedback. Provide Undo when an immediate action removes content and can be reversed safely.
- Show progress only for real asynchronous work, describe the operation accurately, and avoid artificial novelty or sample activity.
- Reveal complexity progressively: show the information and controls needed for the current decision, group related options, and keep less-used detail discoverable without hiding important or frequently needed actions.
- Give each focused step one clear primary action and use labels that say what will happen. Overview surfaces may offer multiple destinations when their hierarchy makes each clear.
- Explain the relevance of optional personal-context requests, permissions, and paid access before asking. Request permissions when the related capability is useful, and do not block unrelated core actions when permission is declined.
- Place guidance beside the decision or activity it supports. Explain why it is appearing and let the user act, postpone, or dismiss it; avoid generic tours and repetitive prompts.
- Make structured information scannable; use visualizations only when they improve understanding.
- Avoid using a single productivity score or completion percentage as the dominant representation of personal development.

## Navigation direction
Hybrid navigation: bottom navigation below 840 logical pixels and a sidebar on larger windows. The five primary destinations are Home, Tasks, Insights, Goals, and Settings, in that order. Goals contains Overview, Goals, and Systems; Systems is not a separate primary destination. Profile and account preferences live inside Settings. Journal should be accessible through a dedicated action or relevant workflow. Personal Data & Understanding lives under account controls in Settings.

Home is an operating surface: what needs attention, today's scheduled and flexible commitments, active goals and systems, and recent observations. It is not a chat transcript and not a single score.

Home follows the Refined Balanced Cobalt composition: brand and utility actions, a greeting with today's date, three daily count surfaces, today's activities, and a compact upcoming summary when future commitments exist. Home always reflects the user's local current day and has no date navigation or calendar control. The upcoming summary shows up to three scheduled tasks and calendar events over the next seven calendar days after today; selecting an item opens the task calendar at its date.

Tasks owns date navigation and scheduling. Its list has a localized seven-day selector that changes the selected date through taps and horizontal week swipes. The full calendar remains an inner Tasks page and opens to a weekly time grid, with Month, Week, Day, and Schedule as its primary views and Work Week and timeline views grouped under More. The calendar places a tappable localized date period, a compact type filter, and the view picker in one header row; the filter and view picker use the shared outlined control-pill style. Swiping changes periods, and tapping the date period opens date selection. A compact type filter switches between all items, tasks, and events. The Home overview counts scheduled tasks today, the flexible tasks shown for today, and tasks completed today. Flexible Home tasks are the active unscheduled task pool; completion counts use each task's completion date. Home has no profile control; profile access belongs to Settings.

The three overview cards use the same white surface treatment, show task counts rather than progress percentages, and open their matching task views. Activities has an empty state when no tasks are scheduled; complementary attention, observation, and goal content appears only when records exist. The initial shell shows zero counts and does not create sample tasks, goals, observations, notifications, or progress. Needs Your Input and Notifications have transparent backgrounds and separated tap targets. The Settings profile entry uses the portrait exported from Stitch at `Frontend/assets/profile-avatar.png` until live profile data is available. Old Stitch prototypes and screenshots are archived in `docs/design/archive/legacy-reference/` as historical, non-authoritative references; the running app and code define current behavior.

## Theme tokens
The Flutter theme centralizes the Refined Balanced Cobalt palette, semantic status colors, spacing scale, and radii in `Frontend/lib/core/theme/`.

| Token | Value |
|---|---|
| Primary | `#315FEA` |
| Secondary | `#6284F2` |
| Selected surface | `#E9EEFF` |
| Page background | `#F5F7FC` |
| Card surface | `#FFFFFF` |
| Border | `#E5E9F1` |
| Primary text | `#202538` |
| Supporting text | `#687386` |
| Disabled | `#A8B0BF` |

| Status | Value |
|---|---|
| Success | `#23845B` |
| Warning | `#D99027` |
| Error | `#D94B4B` |

Neutral surfaces dominate; cobalt is reserved for actions, current selection, and information. Standard cards use a 16px radius, a subtle neutral border, and low-elevation shadow. Inter remains a typeface candidate and is not yet approved.

Mobile navigation uses a white surface with cobalt active labels and a slim cobalt bar at the top of the selected destination. The selected icon has no background. Expanded layouts use the same five destinations in a sidebar.

The bottom navigation and sidebar belong to the five primary destinations. Inner pages opened from those destinations, such as the task calendar, are pushed above the shell and do not show primary navigation.

## Buttons
Filled buttons use a cobalt surface and white label for primary actions. Outlined buttons use cobalt text for secondary actions, and text buttons are reserved for low-emphasis actions. These button types share the 8px control radius and 44px minimum height. Page-header icon actions are flat with transparent backgrounds, a 48px tap target, and the same radius. Disabled controls use the disabled token.

## Typography
Use shared semantic styles from `AppTypography` in `Frontend/lib/core/theme/app_tokens.dart` for brand wordmarks, page titles, the Home greeting, and section headings. Page titles share one style across primary destinations and inner pages. Keep differences for distinct roles, not individual screens.

| Role | Style |
|---|---|
| Brand wordmark | 24px, bold, -0.4 letter spacing |
| Page title | 22px, bold, -0.3 letter spacing |
| Home greeting | 24px, bold, -0.4 letter spacing |
| Section heading | 18px, semibold |

## Experience quality
Use familiar interaction patterns and make an action's result clear. On sensitive moments such as missed commitments, stalled goals, or conflicting priorities, use neutral language that helps the user understand options without blame. Keep the interface calm: feedback, animation, and haptics should clarify state or acknowledge meaningful progress without adding pressure, gamification, or decorative novelty. Keep common actions responsive; when an operation takes time, show accurate progress, preserve entered work, and offer a practical recovery path for errors or offline states. Content changes when the user's information or meaningful context changes; do not add rotating material just to make the app feel new.

## Empty states
Use the Insights empty state as the shared pattern: a purpose-built illustration, concise heading, supporting copy, and one clear primary action when a useful action exists. Reuse AppEmptyState for consistent hierarchy, type, spacing, and action style. Empty-state visuals are illustrations, not icon glyphs. Where the ongoing action belongs in a floating action button, show an inline call to action while the collection is empty, then reveal the floating action button after an item exists. Keep search and filter no-results states distinct from a new empty data set, and give them a direct reset or next step. States for unavailable features may omit the action and retain a short availability note.

## Implementation rule
Do not invent a new style for an individual screen. Update tokens or reusable components when a genuine system-level change is needed. Check repeated roles across all affected surfaces after a shared style changes.

Page headers stay fixed while page content scrolls. Keep brand or title rows and their action buttons outside the body scrollable, using a fixed header above an `Expanded` scrollable or the `Scaffold.appBar` slot. Do not place a page header inside a `ListView`, `SingleChildScrollView`, or `CustomScrollView`; use a pinned sliver header only when the design intentionally makes the header participate in scrolling.

App-supplied icon glyphs use `iconify_flutter_plus` with the Tabler outline set. Navigation keeps the same outline glyph in every state; cobalt color, labels, and the top indicator show the active destination. Use `AppIcon` and `AppIcons` from `Frontend/lib/core/icons/app_icon.dart` so icon choice, sizing, and theme color stay consistent. Header actions use the shared flat `IconButtonTheme`, with a 24px glyph and a 48px minimum tap target; do not add per-screen backgrounds or elevation. The shared renderer removes the generated fill from stroked icons so their line work stays open. Material components may continue to draw their own built-in icons.
