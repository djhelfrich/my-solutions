---
session_hash: 04809855
title: Meal-prep app D3d — mark wasted food
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 6 (slice D3d)
status: approved
---

# Meal-prep app D3d — mark wasted food

## Summary
The user marks food that was thrown out, an ingredient or a cooked meal, with a reason and a rough amount. History shows what gets wasted and why. Nothing is guessed.

## User requirements
- DJ needs to mark wasted ingredients and meals from the shop list and the home page so that waste patterns can be tracked.
- Every entry needs a reason.
- Not for: weights, money values, inventory.

## Scope of work
- New table `waste_log`: `id`, `user`, `date`, `kind` (`ingredient`, `meal`), `name`, `recipe_id`, `reason`, `amount`, `created_at`. Added to D3a tracking.
- Reasons, required: Spoiled, Didn't like, Made too much, Other.
- Amount: All, Half, A little; All is preselected.
- Tapping a reason saves the entry, so the required reason costs no extra tap.
- Shop lines (both shop views): a "Tossed" expander for that ingredient, dated today.
- Home card: "+ Wasted" picks a meal or ingredient from recipes planned in the last 14 days; follows the card's day. The day's entries are listed and removable.
- History: a "Waste" section (count, by reason, by amount, top items), which D3c can hide; entries appear in the day list.
- Tests and README updated.

## Out of scope
- Guessing waste, typed items, weights or cost, editing an entry (remove and add again), any change to shop quantities or checks.

## Acceptance criteria
- [ ] AC1: A shop line can be marked Tossed with a reason and amount; the list is otherwise unchanged.
- [ ] AC2: A recent meal or ingredient can be marked from the home card, on today or a past day.
- [ ] AC3: No reason, an unknown reason, amount or item, or a future date is rejected with 400 and no row.
- [ ] AC4: An entry can be removed by its own user only.
- [ ] AC5: History counts match the entries, per user and range; the section can be hidden and saved.
- [ ] AC6: Adding and removing an entry is recorded in `events`.
- [ ] AC7: Existing tests stay green; the only edits are to section counts and the tracked-table sample values.

**Example:** on the shop page DJH opens "Tossed" on cilantro, leaves Half selected and taps Spoiled. History shows Waste 1: Spoiled 1, Half 1, cilantro 1.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | `waste.ts`, routes, shop and home controls, History section, tests, README | AC1–AC7 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `waste.ts`: table, validation, add and remove, with `:memory:` tests; add to tracked tables — decision: own table, not `meal_log`, default: yes, meal marks stay untouched.
2. Routes, shop expander, home card control — default: plain forms, no script.
3. History section, HTTP tests, README, smoke test on a copy.

## Test strategy
- **Unit:** validation, removal, isolation, counts.
- **Functional:** HTTP from shop and home, History, events.
- **Other:** all existing suites green.
- Mapping: AC3, AC4 → unit tests; AC1, AC2, AC5, AC6 → HTTP tests; AC7 → regression run.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Mark one shop line and one meal as wasted; open History.
3. Remove one from the home card: History follows.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: one new table, nothing altered. Back up `meal-prep.db` before the first start. Tests use `:memory:`, the smoke test a scratch copy.

## Risks and open items
1. Only recently planned items can be picked on the home card.
2. Amounts are rough by design.

## Approval
- [x] Approved by DJ on 2027-01-01
