# Insights Overview

## Current screen

The Flutter Insights Overview follows the composition and visual direction of the Stitch reference in `stitch-insights-overview-hybrid-workspace.jpg`, with its generated HTML retained beside it. The page uses the existing Hitydes theme tokens and five-destination navigation shell.

The Overview includes the Life Systems Map, Personal Rhythm, Active Systems, Emerging Patterns, Capacity & Resources, and Notable Discoveries. The Insights secondary navigation also opens first-pass Systems and Patterns destinations.

## Data and interaction

The app has no Insights data source yet. The screen therefore shows honest empty states and does not display the illustrative values from the Stitch mockup as user data. The Personal Rhythm range selector supports Day, Week, Month, Quarter, Year, and a custom date range; selecting a period changes the selected range without generating chart values. The Custom picker opens with the most recent seven days selected, and cancelling it leaves the active range unchanged.

System links open Goals → Systems. Systems and Patterns currently explain what data is needed before deeper analysis is available. Connect real, provenance-aware records before adding relationship maps, rhythm series, capacity estimates, confidence values, or pattern interpretations.

## Responsive layout

The two leading visualizations and the supporting sections stack on compact screens. At expanded widths they use paired columns, within the shared Insights content width. System relationships and rhythm dimensions should retain separate meanings as future data visualizations are introduced.
