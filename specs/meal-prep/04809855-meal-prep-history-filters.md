---
session_hash: 04809855
title: Meal-prep app D3c — choose and save History filters
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 3 (slice D3c; D3d waste is a separate spec)
status: approved
---

# Meal-prep app D3c — choose and save History filters

## Summary
History shows everything by default. Each user can hide sections and pick the range, and save that choice as their default for next time.

## User requirements
- DJ needs to see all metrics at first, hide the ones not wanted, and have that choice remembered.
- Not for: custom metrics, reordering, filtering by recipe or meal.

## Scope of work
- A "Choose what to show" panel on `/history`: a checkbox per section (eating out, common foods, fresh produce, sticking to the plan, snacks, grocery list size, days) and a range choice.
- "Apply" changes this view only (in the address). "Save as default" stores it for the selected user in `user_settings`.
- With nothing saved: all sections, 4 weeks. "Older" keeps the sections chosen.
- Tests and README updated.

## Out of scope
- New metrics, waste (D3d), filters by meal, recipe or food type, ordering, new tables, phone layout.

## Acceptance criteria
- [ ] AC1: With nothing saved, every section and 4 weeks show.
- [ ] AC2: Apply hides the unticked sections without saving anything.
- [ ] AC3: Save as default makes a plain `/history` show the same sections and range afterwards.
- [ ] AC4: One user's default never affects another's.
- [ ] AC5: Unknown section names and bad ranges are ignored; all unticked shows only the panel.
- [ ] AC6: "Older" keeps the chosen sections.
- [ ] AC7: Existing tests stay green.

**Example:** DJH unticks Grocery list size and Snacks, picks 8 weeks, saves. Opening History later shows 8 weeks without those two; Sam still sees everything.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Panel, save route, tests, README | AC1–AC7 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. Read and write the saved choice in `user_settings` — decision: store the hidden sections, default: yes, so later sections appear on their own.
2. Panel and section hiding in `history.ts`; `POST /history/save` — default: plain forms, no script.
3. HTTP tests, README, smoke test on a copy.

## Test strategy
- **Unit:** parsing and saving the choice.
- **Functional:** HTTP apply, save, reload, second user, Older.
- **Other:** all existing suites unedited and green.
- Mapping: AC5 → unit tests; AC1–AC4, AC6 → HTTP tests; AC7 → regression run.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. History: hide two sections, Apply, then Save as default.
3. Leave and return: the choice holds. Switch user: everything shows.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's.
- Hot zone, real database: never opened by tests or smoke runs.

## Risks and open items
1. "Filter" is read as sections plus range; filtering by meal or recipe would be a new spec.

## Approval
- [x] Approved by DJ on 2027-01-01
