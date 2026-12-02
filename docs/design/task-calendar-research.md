# Task calendar research

Researched on 2 December 2026 against first-party product and package documentation. The current Flutter task model stores an optional scheduled date and time, but no duration. The calendar is an inner page opened from Tasks.

## Inspiration and interaction

Google Calendar's Android guidance uses both Month and Schedule views, lets a user tap a date to see that day's items, and provides a Today action. Those are useful interaction patterns for Hitydes, not a visual specification. See [Google Calendar: view your day, week, or month](https://support.google.com/calendar/answer/6110849?co=GENIE.Platform%3DAndroid&hl=en).

For Hitydes, keep the calendar outside the primary navigation shell. Use a compact Month / Timeline switch: Month answers which dates have tasks; Timeline answers what is scheduled on the selected day. Mark task dates in the month grid, use a short selected-date label, order time-specific tasks by their scheduled time, and put flexible tasks in a separate Anytime section. Until tasks have explicit durations, use an agenda-style timeline rather than blocks that imply an end time.

## Package comparison

| Package | Useful capabilities | Cost and integration notes | Fit |
|---|---|---|---|
| [table_calendar](https://pub.dev/packages/table_calendar) | Month, two-week, and week formats; event loading; custom day and marker builders; localization. Current release is 3.3.0 under Apache-2.0. | The documented formats are date grids rather than an hourly day/week time grid. The task agenda or timeline would remain app-owned. | Good option if replacing only the month grid. |
| [calendar_view](https://pub.dev/packages/calendar_view) | Month, day, and week views; event controller; custom event tiles; DayView and WeekView expose configurable hours, time lines, and time-slot interactions. | MIT license. The package warns that 2.x may include breaking changes and says to pin the exact version instead of using a caret constraint. Mapping the task provider to its event controller needs care to preserve one source of truth. | Best open-source candidate if Hitydes later needs a full hourly day/week grid; prototype with version 2.0.0 pinned. |
| [syncfusion_flutter_calendar](https://pub.dev/packages/syncfusion_flutter_calendar) | Built-in month, schedule, day/week, and timeline day/week/month views, with appointment customization and drag-and-drop. | Requires a commercial license or eligibility for Syncfusion's free Community license. Current 35.2.15 requires Dart 3.12, while this app permits Dart 3.11.5 as its minimum. Verify SDK and license terms before adopting. | Broadest built-in scheduler, but more than the current session-only task model needs. |

## Recommendation

Keep the existing custom month grid and build the task timeline from existing task records. This avoids a dependency for behavior already represented by the app and keeps Riverpod as the source of task state. The UI should not invent a duration for a task that only has a scheduled start time.

If a draggable hourly grid becomes a product requirement, evaluate calendar_view 2.0.0 first with an exact version pin and a small Riverpod adapter. Consider Syncfusion only after confirming license eligibility and the app's minimum SDK. table_calendar is a lighter month-grid option, but does not replace the separately built task timeline.

Package references: [table_calendar package and API](https://pub.dev/packages/table_calendar), [calendar_view package](https://pub.dev/packages/calendar_view), [DayView API](https://pub.dev/documentation/calendar_view/latest/calendar_view/DayView-class.html), [WeekView API](https://pub.dev/documentation/calendar_view/latest/calendar_view/WeekView-class.html), [Syncfusion Calendar package](https://pub.dev/packages/syncfusion_flutter_calendar), [Syncfusion Calendar API](https://pub.dev/documentation/syncfusion_flutter_calendar/latest/calendar/SfCalendar-class.html), and [Syncfusion changelog](https://pub.dev/packages/syncfusion_flutter_calendar/changelog).
