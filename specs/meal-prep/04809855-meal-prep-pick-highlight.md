---
session_hash: 04809855
title: Meal-prep app UI5 — picked recipe and drop zone highlight
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 2
status: approved
---

# Meal-prep app UI5 — picked recipe and drop zone highlight

## Summary
On the planner it must be obvious which recipe is picked and where it will land.

## User requirements
- DJ needs the picked or dragged recipe to stand out, and the meal slots that can take it to show themselves.
- Not for: changes to how placing works.

## Scope of work
On `/plan`:
- Picked (tapped, keyboard) or dragged recipe card: filled purple (`#7748D7`), white text, thick border. Today's thin outline is too faint.
- While a recipe is picked or dragged, every slot that can take it gets a dashed purple border.
- The slot under the pointer or finger gets a solid border and a purple tint.
- All of it clears after placing, unpicking, Esc or ending the drag.
- Tests and README updated.

## Out of scope
- New placing behavior, locked and past weeks (they take no drops), other pages.

## Acceptance criteria
- [ ] AC1: Tapping a card fills it; tapping it again or Esc clears it; only one card is filled.
- [ ] AC2: With a card picked or dragged, editable slots show dashed borders; locked and past ones do not.
- [ ] AC3: The slot pointed at or dragged over shows solid border and tint, one at a time.
- [ ] AC4: Nothing stays highlighted after a drop or a cancelled drag.
- [ ] AC5: Works in the phone one-day view and the two-column view.
- [ ] AC6: Existing tests stay green unedited.

**Example:** DJH drags chili; open dinners show dashed boxes; the one under the cursor turns solid purple; dropping places it.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Highlight rules, small script changes, tests, README | AC1–AC6 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `ui.ts`: highlight rules — default: CSS keyed on attributes.
2. `plan-routes.ts`: set the attributes on pick, drag, hover and end.
3. Tests, README, smoke test.

## Test strategy
- **Functional:** HTTP checks for rules and script hooks.
- **Other:** all existing suites; DJ judges the look.
- Mapping: AC6 → regression; AC1–AC5 → smoke, markup tests.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Tap a recipe, point at slots, press Esc.
3. Drag one onto a slot; cancel another drag.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. "Drop the zone focus" is read as "drop zone focus": highlight the target slots.

## Tuning (2027-01-01, DJ)
1. The picked recipe stays purple; the drop slots (dashed, pointed and tint) are green instead of purple.

## Amendment 1 (2026 UI round, 2027-01-01)
Links are never underlined, at rest, hover or press, on any page, locked weeks included. Hover still brightens the green. The old hover-underline assertions change to match. Approved by DJ on 2027-01-01.

## Approval
- [x] Approved by DJ on 2027-01-01
