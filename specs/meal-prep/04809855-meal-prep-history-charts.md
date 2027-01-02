---
session_hash: "04809855"
title: "Meal prep: history charts"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 5
status: approved
---

# Meal prep: history charts

## Summary
The History page shows its metrics as charts, so habits and trends are seen at a glance.

## User requirements
1. "I would like graphs and charts on history/metric pages. lists are great but need some graphs and charts are beter user experince"

## Scope of work
1. Horizontal bar charts, each bar labelled with its name and number, replace the count tables: eating out by food type and by meal; top eaten, top skipped and favorites; top produce; snacks by type; waste by reason, by amount and most wasted; sticking to the plan (Ate, Skipped, Ate out, Not logged).
2. Column charts where order in time matters: eating out by weekday; grocery list size per week.
3. New "Trends" card with two weekly column charts: times ate out, and percent of marked planned meals eaten. It can be hidden like the other sections.
4. Headline numbers stay as large figures above their chart.
5. Charts are drawn by the server with HTML and CSS. No new library, and they work without JavaScript.
6. One colour (the app green) for all bars; values are text, so nothing depends on colour alone.
7. Charts fit any width, including an upright phone.
8. The Days list stays as a list.

## Out of scope
1. Pie or donut charts.
2. Animation, zooming, export.
3. Charts on pages other than History.

## Acceptance criteria
1. AC1: Each count table listed in scope 1 shows as bars; the longest bar is the largest number and every bar shows its number.
2. AC2: Weekday and grocery charts run in time order, including weekdays with zero.
3. AC3: Trends shows one column per week in the chosen range; a week with nothing marked shows no value, not 0%.
4. AC4: Trends can be hidden and saved with "Save as default".
5. AC5: A section with no data says "None." with no empty chart.
6. AC6: Each chart's names and numbers are readable as text by a screen reader.
7. AC7: No sideways scroll on an upright phone.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. New `charts.ts` (bar and column markup); chart rules in the shared style block in `ui.ts`.
2. `history.ts`: use the charts, add weekly figures and the Trends section.
3. New `charts.test.ts`; adjust history tests; README line.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion except AC7, which is checked by eye.

## Smoke test steps
1. Run the smoke script (database copy), open History, try 4 and 12 weeks, then a narrow window.

## Guardrails
1. No change to stored data.
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. A database copy with little logged will show mostly empty charts.
2. Long ranges (52 weeks or more) make thin columns; only some weeks get a date label.

## Approval
- [x] DJ, 2027-01-01 ("1 approve")
