---
session_hash: 04809855
title: Meal-prep app G2a — stacked four-week /plan with navigation
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 4 (sub-task G2a; G2b, the shared recipe palette, is a separate spec)
status: approved
---

# Meal-prep app G2a — stacked four-week /plan

## Summary
`/plan` becomes a Google-Calendar-style page: four weeks stacked, starting with the current week, each a 7-day × 3-meal grid with its own lock. DJ can slide the window by one week, jump to Today or to a date, anywhere from 4 years back to 2 years ahead. Every week keeps the controls it has today (per-week recipe pool, batches, multiplier, lock, shopping link). This supersedes the one-week `/plan` page and its "next Monday" default from B and G1. The shared recipe palette that replaces the per-week pool is G2b and is not part of this spec.

## User requirements
- DJ needs to see the current week and the next three on one page so that a month of meals is visible at once.
- DJ needs to move back and forward through time (4 years back, 2 years ahead), jump to Today and to a date, so that old plans can be reviewed and far-off ones started.
- DJ needs each week to keep its own lock, shopping link and flags so that nothing already built is lost.
- Not for: dragging a recipe between weeks, a shared recipe palette (G2b), shopping across weeks (G3), users, changing the month `/calendar` page.

## Scope of work
- `GET /plan`:
  - `?start=YYYY-MM-DD` (a Monday) shows four weeks from that Monday; `?week=` keeps working and means the same as `start`.
  - No parameter: the window starts at the current week (`mondayOf(today)`), replacing the old "next Monday" default.
  - `?date=YYYY-MM-DD` redirects to `?start=<that date's Monday>`.
  - Allowed window start: the Monday of (today − 4 years) up to the Monday of (today + 2 years). Outside that, 400 with a message page and a link to Today; no rows are created.
- Navigation bar: "← Prev" and "Next →" move the start by one week (disabled at the limits), "Today" returns to the current week, a date field jumps. A heading shows the window range (for example "Dec 21 – Jan 17").
- Each week block (anchor `id="week-YYYY-MM-DD"`):
  - header: date range, lock badge, "Lock in week" / "Unlock week" button, "Shopping list →" link, and counts of age flags and shortfalls;
  - the 7 × 3 grid with the existing per-cell select, "Fast all day", drag-and-drop;
  - a collapsed `<details>` holding the per-week pool (add form, cards), the "What to make" table with batches, the protein total, and the week multiplier. Weeks that are locked or past show the same read-only content as today.
- One "Fast from – to" form at the top of the page (replaces the per-week copy).
- Every existing POST route keeps its fields and rules (past weeks 403, locked weeks 403 except unlock). Each form also carries a hidden `start`; the redirect goes to `/plan?start=<start>#week-<week>`, falling back to `week` when `start` is missing or invalid. `fast-range` redirects to the window of its `from` week.
- Drag-and-drop: one script for the page; a drop is accepted only when the dragged card and the target cell are in the same week.
- Viewing any window creates no database rows (no `plans`, `plan_recipes` or `plan_meals`).
- Tests update for the new default, heading and redirects; README lines updated.

## Out of scope
- G2b (shared searchable palette, copy-on-drop), moving a meal between weeks, copying a week forward.
- Shopping across several weeks (G3), intake and ratings (D), users (U1).
- Schema changes (none), changes to the month `/calendar` page (its week links still work).
- Home page changes (its "Open planner" link keeps `?week=`).

## Acceptance criteria
- [ ] AC1: `/plan` with no parameters shows four week blocks starting at the current Monday, each with 7 day columns × 3 meal rows; `?start=` and `?week=` show the same four weeks from that Monday; a non-Monday returns 400; `?date=` redirects to that date's week start.
- [ ] AC2: Prev and Next move the window by exactly one week; Today returns to the current week; the date field jumps; Prev is disabled at the Monday of (today − 4 years) and Next at the Monday of (today + 2 years); a start outside the range returns 400 with a message and a Today link, and creates no rows.
- [ ] AC3: Each week block shows its date range, lock badge, lock/unlock button, shopping link (`/shop?week=<that week>`) and age-flag and shortfall counts that match the "What to make" flags for that week.
- [ ] AC4: Every existing action works per week and keeps its rules: assign, fast one slot, fast all day, pool add/remove, batches, multiplier, lock/unlock; past weeks and locked weeks stay read-only (403 on POST); a POST returns to `/plan?start=<start>#week-<week>`.
- [ ] AC5: The "Fast from – to" form at the top fasts across weeks (all-or-nothing against locked or past weeks) and returns to the window of its `from` week.
- [ ] AC6: Drag-and-drop assigns within a week; a card dropped on a cell of a different week is ignored; with two weeks in the window the second week's drop updates only that week.
- [ ] AC7: Viewing windows, including the limits and out-of-range requests, creates no rows; the per-week data (pool, grid, flags, shortfall, protein) is identical to what the old single-week page showed for the same week.
- [ ] AC8: The page uses the shared layout and only v6 classes that exist; no horizontal page scroll at 375 px (each grid scrolls inside its container); text contrast stays at least 4.5 : 1; all earlier suites are updated and green.

**Example (today = 2026-12-21):** `/plan` shows the weeks of Dec 21, Dec 28, Jan 4 and Jan 11. Next → shows Dec 28 – Jan 18. Locking Jan 4 returns to `/plan?start=2026-12-21#week-2027-01-04` with only Jan 4 locked. `/plan?start=2020-01-06` is 400 (more than 4 years back) and creates nothing; `/plan?start=2022-12-19` is allowed.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Refactor `planPage` into a per-week block, add window routing, limits, navigation, redirects, drag script; update tests | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; the work is in `plan-routes.ts`, `plan.ts` and `plan.test.ts`.
- Bound by Guardrails below.

## Implementation plan
1. `plan.ts`: add `WINDOW_WEEKS = 4`, `windowBounds(today)` (earliest and latest allowed start Mondays), `inWindowRange`, and `windowWeeks(start)`; unit tests for these.
2. `plan-routes.ts`: split `planPage` into `weekBlock(db, week, today, start)` and `planPage(db, start, today)`; add the navigation bar, top fast-range form, per-week header and counts, collapsed `<details>`, `week-` anchors, the same-week drag guard; one script for the page.
3. Routing: `start`/`week`/`date` handling, default `mondayOf(today)`, out-of-range 400 page; POST redirects with `start` and `#week-`; `fast-range` redirect.
4. Tests: update existing plan and shop tests for the default, heading and redirects; add tests for AC1–AC7 (including the no-rows check, the limits, and the same-week drag guard markup); README.
5. Browser check on a scratch copy: navigation, a lock in week 3, drag in week 2, 375 px, contrast.

## Test strategy
- **Unit:** `windowBounds` (leap years, Monday alignment), range check, `windowWeeks`.
- **Functional / integration:** HTTP on a test port with an injected today: four blocks, parameters, redirects with `start` and anchor, limits (just inside and just outside), per-week header counts against the summary, read-only past and locked weeks, no rows created, fast-range across weeks, redirect fallback when `start` is bad.
- **Other:** class-token and no-external-hosts tests on the new page, browser drag test in week 2, 375 px overflow, contrast sweep.
- Mapping: AC1, AC2 → routing and unit tests; AC3 → header-count tests; AC4, AC5 → action and redirect tests; AC6 → markup test plus browser drag; AC7 → no-rows and parity tests; AC8 → class, layout, browser checks and regression.

## Smoke test steps
1. Copy the real DB to the scratch folder; start a second server on port 3001 from the project code (stopped afterward).
2. Open `/plan`: four weeks from the current Monday; step Next and Prev; use Today and the date jump; try a date 5 years back (message page).
3. In the second week add a recipe to its pool, drag it onto a cell, then check the third week is unchanged.
4. Lock the third week and check the redirect lands on that week's anchor; unlock it.
5. Fast a range that crosses two weeks; check both weeks show the fast cells.
6. Resize to 375 px: no page-level horizontal scroll; measure contrast of the new header text and buttons.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; G2b, G3, D and U1 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, scratch DB copy, git) presented for DJ to approve, or run only on explicit "you run it"; stop only servers I started. New branch for this work is created only with DJ's say-so (local `main` is behind the merged `home-dashboard`; update it first).
- Hot zones: no schema change; viewing creates no rows; the real `meal-prep.db` is never opened by a test or smoke server (scratch copy only).

## Risks and open items
- The pool, batches and multiplier live in a collapsed `<details>` per week, so a recipe card can only be dragged after opening it; the per-cell select works without opening. G2b removes the per-week pool.
- Four weeks render four sets of queries and a longer page; expected to be fast for one user, measured in the smoke test (page responds in well under a second on the scratch copy).
- The default start changes from next Monday to the current Monday; bookmarks with `?week=` keep their meaning.
- Redirect format changes (`?start=…#week-…`); any test or link that asserted the old redirect is updated, not left red.
- Defaults assumed, confirm at approval: prev/next move one week with no ±4-week buttons; lock stays in the week header; the limit applies to the window start, so the last block can sit up to three weeks past +2 years.

## Approval
- [x] Approved by DJ on 2026-12-21
