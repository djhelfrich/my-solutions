---
session_hash: "04809855"
title: "Meal prep: Wasted lowers Pantry Items and servings"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 4
status: approved
---

# Meal prep: Wasted lowers Pantry Items and servings

## Summary
Marking something with "+ Wasted" takes it off what the app thinks is on hand.

## User requirements
1. The agreed step: "Tossed / Wasted lowers inventory".

## Scope of work
1. A wasted ingredient lowers the soonest-dated amount of the matching Pantry Item (expired ones first, since that is what spoils): All empties it, Half halves it, A little takes a quarter.
2. A "no count" item marked All becomes out; Half and A little leave it.
3. A wasted meal lowers that recipe's servings left: All takes the rest, Half takes half, A little takes one serving. Pantry Items are not touched, because Cooked it already took the ingredients.
4. Removing the waste entry puts everything back.
5. An ingredient with no matching Pantry Item is recorded as before and changes nothing.

## Out of scope
1. New places to mark waste (Pantry Items rows, shopping lines).
2. Entries made before this change.

## Acceptance criteria
1. AC1: All, Half and A little lower the right amount of the right dated line.
2. AC2: A "no count" item goes out only on All.
3. AC3: A wasted meal lowers servings left and never below zero.
4. AC4: Removing an entry restores the amounts and servings.
5. AC5: The History waste figures are unchanged.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `waste.ts` with one new table (added only, tracked in the event log) for what was taken; `cook.ts` counts wasted meals in servings left.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Smoke script copy: add an item, mark it Wasted, check Pantry Items, remove the entry.

## Guardrails
1. Stop the server and back up `meal-prep.db` before the build starts (new table).
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. "+ Wasted" offers only ingredients that some recipe lists.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
