---
session_hash: "04809855"
title: "Meal prep: a roomier shopping page"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 2
status: approved
---

# Meal prep: a roomier shopping page

## Summary
The shopping page gets more room between its parts and less on each line.

## User requirements
1. "This is all too close together and the recipe drop down is not needed also what is the tossed button?"

## Scope of work
1. More space between the title row, the back link, the date form, the "Plan may still change" notice, the counts and "To buy".
2. Remove the "N recipes" drop-down from every shopping line (both shopping views).
3. Remove the "Tossed" button from shopping lines. Waste is still marked with "+ Wasted" on the Home Today card, and History still shows it.

## Out of scope
1. The buttons Got it, Have it, + pantry and Move.
2. The Home shopping list.

## Acceptance criteria
1. AC1: No recipe drop-down and no "Tossed" on either shopping view.
2. AC2: The top parts are clearly separated on an upright phone and on a wide screen.
3. AC3: "+ Wasted" on Home still works.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `shop-routes.ts`, spacing rule in `ui.ts`; adjust tests.

## Test strategy
`bun test`; spacing checked by eye.

## Smoke test steps
1. Shopping, both views, wide and narrow.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Auto-subtract step 7 (tossed lowers inventory) would use "+ Wasted" only.

## Approval
- [x] DJ, 2027-01-02 ("2 approve")
