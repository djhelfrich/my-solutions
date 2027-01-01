---
session_hash: 04809855
title: Meal-prep app D2 — "maybe on hand" shop hint
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 3 (slice D2 of D; the D3 history page is a separate spec)
status: approved
---

# Meal-prep app D2 — "maybe on hand" shop hint

## Summary
The shop page uses the D1 food log to point out food the selected user may already have: planned meals marked Skipped or Ate out. DJ cooks both ahead and day-of, and the app cannot tell which, so it covers both: a short list of meals to check for leftovers, and a per-ingredient hint. Nothing new to tap.

## User requirements
- DJ needs to see which recent meals went uneaten so that leftovers get used before more is bought.
- DJ needs shop lines flagged when their ingredient may be unused so that it is not bought twice.
- Not for: inventory tracking, quantities on hand, or anything done automatically.

## Scope of work
- Read-only query of `meal_log` for the selected user: rows with kind `skipped` or `ateout` and a recipe.
- Top of the shop page: "Not eaten lately: Chili (Dec 29). Check for leftovers before buying." Covers the last 7 days; left out when there is nothing to list.
- Per line: "maybe on hand: Chili" when the ingredient name matches one in an uneaten recipe. Stock lines look back 14 days, Fresh lines 7 days.
- Tests and README updated.

## Out of scope
- Changing quantities or counts, or marking anything Have.
- Estimating amounts or portions left.
- Asking how or when a meal was cooked.
- New tables or columns; hints on the home or plan pages; D3 history.

## Acceptance criteria
- [ ] AC1: A meal with a recipe marked Skipped or Ate out in the last 7 days appears in the top list with its date.
- [ ] AC2: A Stock line whose ingredient is in such a recipe from the last 14 days shows the hint; a Fresh line only from the last 7 days. Today counts as day 1.
- [ ] AC3: Meals marked Ate, unmarked meals, snacks and eat-outs with nothing planned produce no hint.
- [ ] AC4: Clearing the mark or changing it to Ate removes the hint on reload.
- [ ] AC5: One user's log never produces a hint for another.
- [ ] AC6: Quantities, counts and check states are the same with and without hints.
- [ ] AC7: Viewing the shop page writes no log rows; existing tests stay green.
- [ ] AC8: At phone width the list and hints cause no sideways scrolling.

**Example:** today is Jan 1. Chili (beans, onion) was marked Ate out on Dec 29. The top list shows "Chili (Dec 29)"; the beans and onion lines show "maybe on hand: Chili". On Jan 6 (day 9) the list and the onion hint are gone and the beans hint remains.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Hint query, shop page display, tests, README | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. Function returning uneaten recipes and their ingredient name keys for a date range, with `:memory:` tests — owner: builder, decision: reuse `getLogRange` and `nameKey`, default: yes.
2. Show the top list and line hints on the shop page, with today injected — default: server-rendered, existing Bootstrap classes, no script.
3. HTTP tests, README, scratch-copy smoke test at phone width.

## Test strategy
- **Unit:** kinds that count, day boundaries, name matching, user isolation.
- **Functional:** HTTP with an injected today: list and hints appear and clear.
- **Other:** all existing suites unedited and green; counts unchanged.
- Mapping: AC1–AC3, AC5 → unit tests; AC4, AC6, AC7 → HTTP and regression tests; AC8 → smoke step 4.

## Smoke test steps
1. Start a server on a free port against a scratch copy of the DB.
2. Home: mark a planned meal Ate out. Open Shop: the meal is listed and its ingredients are hinted.
3. Change the mark to Ate and reload Shop: list entry and hints are gone.
4. Narrow to phone width: no sideways scrolling.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's.
- Hot zone, real database: never opened by tests or smoke runs.

## Risks and open items
1. Leftovers eaten later without a log entry still show: the wording stays "maybe".
2. Matching is by ingredient name, so differently named items are missed.
3. A skipped meal whose ingredients were never bought still hints; DJ checks the pantry.

## Approval
- [x] Approved by DJ on 2027-01-01
