---
session_hash: "04809855"
title: "Meal prep: cooked servings left"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 4
status: approved
---

# Meal prep: cooked servings left

## Summary
After a recipe is marked cooked, the app shows how many servings are left, and each person's "Ate" takes one.

## User requirements
1. "Each user will need there own meal the serving size can be used for one day one for 2 people in the same household"
2. "once it cooked it is now recipe and not inventory"

## Scope of work
1. Cooked servings are the recipe's servings times the batches cooked.
2. Each "Ate" on that recipe, by any user, dated on or after the cooking day, takes one serving, oldest cooking first. Clearing the answer or changing it to Skipped or Ate out gives it back.
3. Servings past the recipe's "keeps" days no longer count.
4. "3 of 8 servings left" shows on the Today card, Prep Day and the recipe page.
5. A "In the fridge" list on Prep Day shows every recipe with servings left and the day it keeps until.

## Out of scope
1. Changing the count by hand (guests, freezing).
2. Blocking "Ate" when none are left.
3. The list of ingredients that could not be taken, and Tossed or Wasted.

## Acceptance criteria
1. AC1: Cooking a 4-serving recipe shows 4 left; two users marking Ate shows 2.
2. AC2: Clearing or changing an answer gives the serving back; Undo on the cooking removes the count.
3. AC3: An Ate dated before the cooking takes nothing; the count never goes below zero.
4. AC4: Servings past the keeping days are not counted.
5. AC5: The count shows in all three places, and the fridge list on Prep Day.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. A function in `cook.ts` that works the count out from the cooking records and the meal log (no new tables, nothing stored); show it in `prep.ts`, the Today card and the recipe page.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Smoke script copy: cook a recipe, mark Ate, check the count, clear it.

## Guardrails
1. No database change. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. A meal logged for a day before "Cooked it" was tapped is not counted.

## Amendment 1
DJ, 2027-01-02: "Actualyy today popup cooked should be removed as it will need to be cooked on prep day". The "Cooked it" button leaves the Today card; the servings count stays there. This replaces that part of the Cooked it spec.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
