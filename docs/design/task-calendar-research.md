# Task calendar research

Researched on 2 December 2026 against first-party product and package documentation. The current Flutter task model stores an optional scheduled date and time, but no duration. The calendar is an inner page opened from Tasks.

## Inspiration and interaction

Google Calendar's Android guidance uses both Month and Schedule views, lets a user tap a date to see that day's items, and provides a Today action. Those are useful interaction patterns for Hitydes, not a visual specification. See [Google Calendar: view your day, week, or month](https://support.google.com/calendar/answer/6110849?co=GENIE.Platform%3DAndroid&hl=en).

Keep the calendar outside the primary navigation shell. The calendar is a scheduling workspace for events and scheduled tasks, so use Syncfusion's native Day, Week, Work Week, Month, Schedule, and timeline views rather than a date grid surrounded by app-owned controls. Month cells show appointment titles and the built-in Month agenda lists selected-day appointments. Users can create tasks and events, inspect or complete tasks, edit or delete events, and drag or resize appointments to change their schedule.

Scheduled tasks need a visible interval in Day and Week views. Until the task editor gains a duration field, new tasks created from the calendar default to 30 minutes. Existing tasks with no scheduled date remain in the task list and are not assigned invented calendar dates. Calendar events and task state currently live in in-memory Riverpod providers because persistence and a backend event model do not exist yet; both reset on app restart.

## Package comparison

| Package | Useful capabilities | Cost and integration notes | Fit |
|---|---|---|---|
| [table_calendar](https://pub.dev/packages/table_calendar) | Month, two-week, and week formats; event loading; custom day and marker builders; localization. Current release is 3.3.0 under Apache-2.0. | The documented formats are date grids rather than an hourly day/week time grid. The task agenda or timeline would remain app-owned. | Good option if replacing only the month grid. |
| [calendar_view](https://pub.dev/packages/calendar_view) | Month, day, and week views; event controller; custom event tiles; DayView and WeekView expose configurable hours, time lines, and time-slot interactions. | MIT license. The package warns that 2.x may include breaking changes and says to pin the exact version instead of using a caret constraint. Mapping the task provider to its event controller needs care to preserve one source of truth. | Best open-source candidate if Hitydes later needs a full hourly day/week grid; prototype with version 2.0.0 pinned. |
| [syncfusion_flutter_calendar](https://pub.dev/packages/syncfusion_flutter_calendar) | Built-in month, schedule, day/week, and timeline day/week/month views, with appointment customization and drag-and-drop. | Requires a commercial license or eligibility for Syncfusion's free Community license. Version 35.2.15 requires Dart 3.12 and targets Flutter 3.44.0. | Selected as the calendar scheduler and appointment renderer for all calendar views. |

## Recommendation

Decision on 2 December 2026, clarified on 3 December 2026: use `syncfusion_flutter_calendar: ^35.2.15` as the task and event calendar scheduler. The dependency requires Dart 3.12 and Flutter 3.44, so the app's declared minimum Dart SDK moves to 3.12.0. Since Syncfusion moved its Material imports to the standalone `material_ui` package, `material_ui` is also a direct dependency; the calendar gets its own localized, token-colored Material subtree while the rest of the app stays on the existing Flutter Material API. Use Syncfusion's built-in views, native view navigation, appointment titles, and Month agenda. Map scheduled, incomplete tasks and calendar events to appointments. New calendar tasks default to 30 minutes; users can move and resize them, while event appointments preserve their explicit duration and all-day state. Keep Riverpod as the source of truth and drag-and-drop enabled because rescheduling is now persisted to local task/event state. Event state is currently in-memory only and must move to durable storage when the event data layer is added.

Syncfusion identifies this as a commercial package; production use requires a commercial license or an eligible Community license. Confirm the applicable license before release. Keep Riverpod as the task source of truth and avoid enabling drag-and-drop until task rescheduling behavior is explicitly designed.

Package references: [table_calendar package and API](https://pub.dev/packages/table_calendar), [calendar_view package](https://pub.dev/packages/calendar_view), [DayView API](https://pub.dev/documentation/calendar_view/latest/calendar_view/DayView-class.html), [WeekView API](https://pub.dev/documentation/calendar_view/latest/calendar_view/WeekView-class.html), [Syncfusion Calendar package](https://pub.dev/packages/syncfusion_flutter_calendar), [Syncfusion Calendar API](https://pub.dev/documentation/syncfusion_flutter_calendar/latest/calendar/SfCalendar-class.html), and [Syncfusion changelog](https://pub.dev/packages/syncfusion_flutter_calendar/changelog).
