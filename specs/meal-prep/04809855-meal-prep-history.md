---
session_hash: 04809855
title: Meal-prep app D3b — history and metrics page
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 6 (slice D3b; D3c metric picker and D3d waste are separate specs)
status: approved
---

# Meal-prep app D3b — history and metrics page

## Summary
A new read-only History page shows the selected user what they ate and the habits behind it: a day-by-day list and a set of numbers on eating out, common foods, fresh produce, sticking to the plan, snacks and grocery list size.

## User requirements
- DJ needs to look back at days and see metrics so that habits and patterns can be tracked and improved.
- Not for: calories, portions, comparing users.

## Scope of work
- `/history` page with a navbar link, selected user only. Default last 4 weeks; "Older" adds 4 more (`?weeks=`, up to 104).
- Day list, newest first: each meal's answer and snacks; days with nothing logged are left out. The date links to `/?day=` for fixing.
- Metrics for the shown range, as numbers and small tables:
  - **Eating out:** count, share of marked meals, by food type, by meal, by weekday.
  - **Common foods:** top 5 eaten (favorites starred), top 5 skipped, and your favorites with how often each was eaten (including zero).
  - **Fresh produce:** fresh ingredients in meals marked Ate (once per meal), per logged day, top items, plus Fruit and Veggies snacks.
  - **Sticking to the plan:** planned meals marked Ate, Skipped, Ate out and not logged; the percentage is Ate out of the marked ones.
  - **Snacks:** count by type, days with a snack.
  - **Grocery list size:** number of lines on each week's list.
- Tests and README updated.

## Out of scope
- Graphs; choosing which metrics show (D3c); waste and spoilage (D3d).
- Phone-specific layout (later spec).
- Editing from this page; new tables or taps; reading the `events` table.
- Amounts of food.

## Acceptance criteria
- [ ] AC1: The day list shows each logged day's answers and snacks, newest first, for the selected user only.
- [ ] AC2: The range is 28 days including today; "Older" adds 28; a bad `weeks` value falls back to 4.
- [ ] AC3: Eating out totals and breakdowns match the log; share is ate-out ÷ marked meals.
- [ ] AC4: Top eaten, top skipped and favorites counts match the log.
- [ ] AC5: Produce counts use each Ate meal's fresh ingredients (following the Fresh/Stock fixes) plus Fruit and Veggies snacks.
- [ ] AC6: Plan figures split planned meals up to today into the four states; unmarked meals do not lower the percentage.
- [ ] AC7: Grocery list size equals the line count of each week's shop list.
- [ ] AC8: An empty range shows "Nothing logged yet" with no errors.
- [ ] AC9: Viewing writes nothing except the D3a view event; existing tests stay green.

**Example:** in the range, 10 meals are marked: 6 Ate, 1 Skipped, 3 Ate out (2 Burger, 1 Pizza). The page shows "Ate out 3 (30%)", Burger 2, Pizza 1.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | `history.ts`, route, page, navbar link, tests, README | AC1–AC9 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `history.ts`: pure metric functions over a date range, with `:memory:` tests — decision: reuse `getLogRange`, `plannedMeals`, `buildShop`, default: yes.
2. Route and server-rendered page, navbar link — default: existing Bootstrap classes, no script.
3. HTTP tests, README, smoke test on a copy.

## Test strategy
- **Unit:** each metric, range edges, user isolation, empty range.
- **Functional:** HTTP with an injected today: page, Older link, bad input.
- **Other:** all existing suites unedited and green.
- Mapping: AC3–AC7 → unit tests; AC1, AC2, AC8, AC9 → HTTP tests.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Mark a few meals and a snack, open History: the list and numbers match.
3. Tap Older: a longer range shows.
4. Switch user: their own history only.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's.
- Hot zone, real database: never opened by tests or smoke runs.

## Risks and open items
1. Plan figures and grocery size come from the plan as it is now, so later edits to a past week change them.
2. Little data at first: numbers mean little for a few weeks.
3. Produce is a count of items, not an amount.

## Approval
- [x] Approved by DJ on 2027-01-01
