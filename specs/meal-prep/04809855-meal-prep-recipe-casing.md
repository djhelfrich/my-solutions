---
session_hash: "04809855"
title: "Meal prep: recipe casing and spelling"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 3
status: approved
---

# Meal prep: recipe casing and spelling

## Summary
Ingredient names are capitalised consistently and known misspellings are corrected, in the starter recipes and in the recipes already in the database.

## User requirements
1. "Fix casing and mis spellings in all recipes."
2. "Boneless Chicken" (every word) for nouns.
3. Recipes typed in by DJ are fixed too.
4. "Chicken Chakauni" is correct as it is.

## Scope of work
1. Ingredient names: every word capitalised ("Boneless Chicken", "Extra-Virgin Olive Oil"). Small joining words stay lowercase (and, or, of, with, to, the). Words already holding a capital or digit are left as they are (2%, BBQ, 16/20).
2. Recipe names get the same rule.
3. Spelling, in names, notes, methods and group labels: corn starch to cornstarch; jalapeno to jalapeño; cauliflowerets to cauliflower florets; "thin sliced" to "thinly sliced"; stone ground to stone-ground; dairy free to dairy-free; greek to Greek; dijon to Dijon; sriracha to Sriracha.
4. A one-time fix run at start-up on the database, and the same corrections in `seed-data.ts`.
5. The same capital rule is applied when a recipe is saved, so new ones stay consistent.

## Out of scope
1. Casing of notes, methods, group labels and tags, apart from the spellings listed.
2. Inventory items, shop list history, and rows already saved in the plan or food log (they keep the old recipe name).
3. A general spell checker.

## Acceptance criteria
1. AC1: "boneless chicken" becomes "Boneless Chicken"; "salt and pepper" becomes "Salt and Pepper".
2. AC2: Each listed spelling is corrected wherever it appears in a recipe.
3. AC3: The fix runs once; editing a recipe afterwards is not undone at the next start.
4. AC4: Running the seed after the fix adds no duplicate recipes.
5. AC5: A recipe saved with lowercase ingredient names is stored capitalised.
6. AC6: "have", "got" and Fresh/Stock marks on the shop list still apply.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. New `casing.ts` (rule, spellings, one-time fix); call it from `db.ts` and recipe save.
2. `seed.ts` applies the same rule to `seed-data.ts` as it loads (the data file itself is not retyped); new `casing.test.ts`; adjust tests that expect lowercase names.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Run the smoke script (database copy) and read through several recipes and the shop list.

## Guardrails
1. Back up `meal-prep.db` before the fix reaches it; stop the server first, since it reloads on save.
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. "Corn starch" renamed to "Cornstarch" is a new name on the shop list: an old mark under the old spelling no longer applies.

## Approval
- [x] DJ, 2027-01-01 ("1 approve")
