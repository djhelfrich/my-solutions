---
session_hash: "04809855"
title: "Meal prep: uncluttered recipe list (UI10)"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 3
status: approved
---

# Meal prep: uncluttered recipe list (UI10)

## Summary
Fewer things per recipe on the Recipes page, a compact layout on upright phones, and a heart for "favorited by".

## User requirements
1. "Way too cluttered."
2. The column heading reads "Keeps (Days)".
3. Instead of "Favorited by 1", a heart icon with the count, in line with the star.

## Scope of work
1. Heading "Keeps" over "(Days)".
2. Star and heart side by side: the star marks your own favorite; the heart shows how many people favorited it and, tapped, their names. The heart is hidden at 0.
3. The State column and the Deactivate button leave the list; both are on the recipe page, and inactive recipes stay greyed.
4. Upright phone: no table. Each recipe is three short lines: name with star and heart at the right; "4 servings · keeps 4 days"; tags in one wrapping row.
5. Upright phone: the "needs-review" tag is hidden in the list.

## Out of scope
1. Filters, search, the recipe page and the planner.
2. Any change to data.

## Acceptance criteria
1. AC1: The heading reads "Keeps (Days)" on two lines.
2. AC2: A favorited recipe shows the star and a heart with the count on one line; tapping the heart lists the names. No "Favorited by" text.
3. AC3: The list has no State column and no Deactivate or Activate button.
4. AC4: On an upright phone each recipe takes the three lines of scope item 4, without "needs-review".
5. AC5: The star still adds and removes your favorite.

## Amendment 1 (DJ, 2027-01-01)
Servings and "Keeps (Days)" are centred, heading and values. Tags in the recipe list are dimmed.

## Amendment 2 (DJ, 2027-01-01: "Drop the heart and add the count to the star icon")
No heart. The star shows the favorite count (requirement 3, scope item 2 and AC2 are replaced). Names of who favorited are on the recipe page.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `server.ts`: list markup. `ui.ts`: upright-phone rules.
2. Tests; one line in `README.md`.

## Test strategy
`bun test`; the look is checked by eye.

## Smoke test steps
1. `/recipes` wide and narrow; star a recipe, tap the heart, open a recipe to deactivate it.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Deactivating takes one more tap, on the recipe page.

## Approval
- [x] DJ, 2027-01-01 ("1 sure lets sse what it looks like")
