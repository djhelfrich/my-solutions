---
session_hash: "04809855"
title: "Meal prep: low-stock warning (INV2)"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 7
status: approved
---

# Meal prep: low-stock warning (INV2)

## Summary
The Inventory page marks a counted item "Low" when what is left of it is running out.

## User requirements
1. "Qty is 1 and not enough for 2 recipes on average."
2. Recipes use amounts from a box, so the app must be able to tell how much of a container is left.
3. Toilet paper and paper towels are low under 4 rolls.
4. "We only buy whole, but milk is milk."

## Scope of work
1. A Low flag on Inventory for counted items.
2. Items with their own limit: an optional "Low under" number per item, compared with the total count (How many × Weight / volume, or How many when that is blank). Toilet paper and paper towels start at 4.
3. All other items: total "How many" is above 0 and at most 1, and what is left is less than twice the average recipe use.
4. Average recipe use = the mean quantity of that ingredient across the active recipes that list it, as written in the recipe. "Whole milk" and "milk" are the same item.
5. Units are converted within volume (gal, qt, pt, cup, fl oz, L, ml, tbsp, tsp), within weight (lb, oz, g, kg) and within count.
6. A box measured in weight with recipes in cups: the app converts with a built-in table of approximate weights per cup (flour, sugar, brown sugar, powdered sugar, rice, oats, pancake mix, butter, shredded cheese, grated parmesan, honey, oil, salt, bread crumbs, pasta). An optional "One package makes" amount and unit per item overrides it, or covers a food the table lacks. Conversions live in one place so that subtracting stock can use them later.
7. Part packages are entered as decimals in "How many" (0.5 = half a box); the page shows what that leaves, for example "0.5 × 32 oz (about 3.5 cups left)".
8. When nothing can be compared (no recipe uses the item, or units do not match and "One package makes" is blank), the item is Low at 1 package or less.
9. Expired amounts are not counted.

## Out of scope
1. Putting low items on the shop list (INV3).
2. Lowering amounts by itself when a meal is marked Ate (a separate, later task).
3. Converting between volume and weight for foods that are neither in the table nor given "One package makes".

## Acceptance criteria
1. AC1: 1 × 1 gal of milk, with recipes averaging 2 cups, is not Low; 0.2 × 1 gal is Low.
2. AC2: Recipes listing "whole milk" count for an item named "milk".
3. AC3: A 32 oz box with "One package makes 7 cups" and recipes averaging 2 cups shows the cups left and is Low below 4 cups.
4. AC4: A 32 oz box of pancake mix with no such amount shows about 7 cups; a food not in the table, with no amount, is Low at 1 package or less.
5. AC5: Toilet paper with "Low under 4": 1 × 36 count is not Low; 3 rolls left is Low; exactly 4 is not.
6. AC6: Nothing left shows Out, not Low. Uncounted items are never Low.
7. AC7: Expired amounts do not count toward what is left.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. New `low.ts`: unit conversion, average recipe use, the rule.
2. `inventory.ts`: three new columns (low under, package makes, its unit), fields under "Edit item", flag and "left" text. Toilet paper and paper towels get 4, both when added and once for existing items.
3. New `low.test.ts`; one line in `README.md`.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Add milk 1 × 1 gal, then edit How many to 0.2: Low appears.
2. Add toilet paper 1 × 36 count, then set How many to 0.08 (about 3 rolls): Low appears.

## Guardrails
1. Never open the real database in tests or smoke runs.
2. Only new columns; existing data is kept. Back up `meal-prep.db` first.
3. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Apart from "whole milk", names must match the recipe ingredient.
2. Counting rolls with decimals of a pack is awkward; entering "36 × (blank) count" and using − for each roll also works.

3. Table weights are approximate, so "cups left" is an estimate.

## Approval
- [x] DJ, 2027-01-01 ("1 yes 2 ok")
