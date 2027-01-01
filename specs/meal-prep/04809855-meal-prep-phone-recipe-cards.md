---
session_hash: 04809855
title: Meal-prep app UI7 — three recipe cards and slimmer margins on phones
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 2
status: approved
---

# Meal-prep app UI7 — three recipe cards and slimmer margins on phones

## Summary
On an upright phone, show more recipes at once and waste less width.

## User requirements
- DJ needs three recipes visible at a time, without full-width tags.
- DJ needs the app's left and right padding cut in half.
- Not for: landscape and desktop.

## Scope of work
Upright phones only:
- Planner recipe row: three cards across, swipe for more.
- Smaller card text and inner padding; tags sit side by side at their own width and wrap.
- Header and content side padding 1.5rem → .75rem, on every page.
- Tests and README updated.

## Out of scope
- Removing information from cards, other layouts, landscape and desktop.

## Acceptance criteria
- [ ] AC1: Three whole cards show side by side; swiping brings the next ones.
- [ ] AC2: Tags are only as wide as their text.
- [ ] AC3: Side padding is half of today's.
- [ ] AC4: Tap-to-place and the picked highlight still work.
- [ ] AC5: Landscape and larger screens are unchanged.
- [ ] AC6: Existing tests stay green.

**Example:** DJH opens Plan, sees Arroz con Pollo and two more, swipes to the next three, taps one, taps Dinner.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Phone CSS rules, tests, README | AC1–AC6 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `ui.ts`: phone rules for card width, card text, tag flow and side padding — default: CSS only.
2. Tests, README, smoke test.

## Test strategy
- **Functional:** HTTP checks for the rules.
- **Other:** all existing suites; DJ judges the look.
- Mapping: AC6 → regression; AC1–AC5 → smoke, rule checks.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Narrow tall window: Plan, swipe the cards, place one; widen the window.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. Three cards on a narrow phone are about 120px each; long names wrap to several lines.

## Approval
- [x] Approved by DJ on 2027-01-01
