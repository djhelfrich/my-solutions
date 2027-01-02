---
session_hash: "04809855"
title: "Meal prep: what Cooked it could not take"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 3
status: approved
---

# Meal prep: what Cooked it could not take

## Summary
After "Cooked it", the ingredients that were not taken from Pantry Items are listed with the reason, so they can be fixed by hand.

## User requirements
1. The agreed step: "List of what couldn't be subtracted", from "the app will need to be able to update inventory using conversions."

## Scope of work
1. A "Not taken (3)" line under "Cooked" on Prep Day and the recipe page, which opens to the list.
2. Each entry: the ingredient, the amount, and one reason: not in Pantry Items; no amount in the recipe; "no count" item; units do not convert; not enough.
3. "Not enough" says how much was short. An expired amount does not count.
4. Each entry links to Pantry Items, searched for that name.
5. The list is saved at the time of cooking. Undo removes it.

## Out of scope
1. Fixing amounts from the list itself.
2. A list for recipes marked cooked before this change.
3. Tossed or Wasted lowering Pantry Items (the next step).

## Acceptance criteria
1. AC1: Every ingredient not fully taken is listed once, with its reason.
2. AC2: Ingredients fully taken are not listed.
3. AC3: The list shows on Prep Day and the recipe page, and is gone after Undo.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `cook.ts`: one new table (added only, tracked in the event log), filled while cooking; the list is part of the "Cooked" block.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Smoke script copy: cook a recipe, open "Not taken", follow one link.

## Guardrails
1. Stop the server and back up `meal-prep.db` before the build starts (new table).
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Most ingredients will be listed until Pantry Items holds them.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
