---
session_hash: 04809855
title: Meal-prep app UI4 — day-at-a-time planner on upright phones
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 6
status: approved
---

# Meal-prep app UI4 — day-at-a-time planner on upright phones

## Summary
On an upright phone the planner shows too much. It becomes: swipe through recipes, plan one day at a time, every row full width.

## User requirements
- DJ needs to plan one day at a time and swipe through recipes on a phone.
- Not for: landscape or larger screens, which keep the two-column planner.

## Scope of work
Upright phones (`max-width:767px` and portrait) on `/plan` only:
- Recipe catalog: one horizontal row of cards to swipe, with search above. Tap a card, then tap a meal, as today.
- One day at a time: a day bar (‹ Fri, Jan 1 ›) and that day's five meals as full-width rows. Swiping the meals left or right, or tapping the arrows, moves a day across the four weeks. Opens on today when it is in view, else the first day.
- The shown day survives the reload after a change.
- The week's badges, lock, shopping link and "Recipes, batches and multiplier" show for the week of that day; "Fast all day" for the shown day.
- Date jump and "Fast from / to" controls: each field and button takes a full-width row.
- Tests and README updated.

## Out of scope
- Landscape and desktop, new planner actions, other pages, the calendar.

## Acceptance criteria
- [ ] AC1: On an upright phone only one day's meals show, each row full width, with no sideways page scrolling.
- [ ] AC2: Recipes swipe in one row, and tap-to-place puts one on the shown day.
- [ ] AC3: Swiping or the arrows change the day, crossing weeks, and stop at the first and last day.
- [ ] AC4: After placing, clearing, fasting or locking, the same day is shown.
- [ ] AC5: Every date field and button on the phone view is full width.
- [ ] AC6: Landscape and larger screens are unchanged; without JavaScript the phone shows the stacked weeks as now.
- [ ] AC7: Existing tests stay green unedited.

**Example:** on an upright phone DJH swipes the cards to chili, taps it, taps Dinner; swipes the meals to Saturday and plans that.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Phone layout rules, day switching script, tests, README | AC1–AC7 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `ui.ts`: phone rules for the card row, full-width controls and one-day columns — decision: reuse the server's week tables and hide the other days, default: yes, no second planner to maintain.
2. `plan-routes.ts`: day bar and a small script for swipe, arrows and remembering the day.
3. Tests, README, smoke test.

## Test strategy
- **Functional:** HTTP checks for the day bar, script and CSS rules.
- **Other:** all existing suites; swipe and layout checked by DJ.
- Mapping: AC6, AC7 → tests; AC1–AC5 → smoke, markup tests.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Narrow upright window (or browser device mode for touch): swipe recipes, place one, change day.
3. Change a week, lock and unlock: same day stays.
4. Widen: two columns as before.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. Swipe needs a touch screen or device mode to try; arrows work everywhere.
2. Real-phone check waits for a way to reach the app from the phone (AWS).

## Approval
- [x] Approved by DJ on 2027-01-01
