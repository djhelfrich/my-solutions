---
session_hash: "04809855"
title: "Meal prep: Cooked it takes ingredients from Pantry Items"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 6
status: approved
---

# Meal prep: Cooked it

## Summary
Marking a recipe cooked takes its ingredients out of Pantry Items, with undo.

## User requirements
1. "once it cooked it is now recipe and not inventory"

## Scope of work
1. A "Cooked it" button on Prep Day, the recipe page and the Today card.
2. It takes the recipe's amounts times the batches planned that week (one batch if not planned) from Pantry Items, soonest expiry first. Part of a package is left as a fraction (1 gal of milk less 2 cups shows 0.88 gal).
3. A recipe is cooked once per week: all three places then show "Cooked" with "Undo". Undo puts back exactly what was taken.
4. Shared by the household: one person marks it, everyone sees it.
5. Never guess: an ingredient with no matching item, no amount, or units that do not convert is left alone. Expired amounts and "no count" items are left alone.

## Out of scope
1. The list of what could not be taken (a later step).
2. Servings left, and Ate taking one serving (the next step).
3. Tossed or Wasted lowering Pantry Items.

## Acceptance criteria
1. AC1: Cooked it lowers matching items by the right amount, including between cups and weight where the app already knows the food.
2. AC2: The soonest-expiring amount is used first, and nothing goes below zero.
3. AC3: What cannot be matched or converted is unchanged.
4. AC4: A second tap the same week takes nothing more.
5. AC5: Undo restores the amounts.
6. AC6: The button and its state appear on all three places.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. New `cook.ts` (two new tables, added only; tracked in the event log), using the conversions in `low.ts`; buttons in `prep.ts`, the recipe page and the Today card.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Smoke script copy: add milk 1 × 1 gal, cook a recipe using milk, check Pantry Items, then Undo.

## Guardrails
1. Stop the server and back up `meal-prep.db` before the build starts (new tables).
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Until the later step lists them, ingredients left alone are not shown.

## Approval
- [x] DJ, 2027-01-02 ("1 approved")
