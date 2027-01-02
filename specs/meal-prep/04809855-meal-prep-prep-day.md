---
session_hash: "04809855"
title: "Meal prep: Prep Day page"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 5
status: approved
---

# Meal prep: Prep Day page

## Summary
One page lists the recipes to cook for the week, which are ready to cook after shopping, and what is still missing.

## User requirements
1. "we need a meal prep day with list of recipes based on the grocery shopping done"
2. Recipe links and picture "will help for meal prep day as user can then view the recipe tutorail".

## Scope of work
1. A "Prep Day" menu entry and page (`/prep`) for the selected user's week.
2. Week: the upcoming one (today's on a Monday), with a This week / Next week toggle, as on Home.
3. One entry per planned recipe: picture, name (opens the recipe), batches, YouTube / web / Instagram icons.
4. Two lists: "Ready to cook" (every ingredient marked Got it or Have, or kept in the pantry) and "Missing items", which names each missing ingredient and links to that week's shopping list.
5. On the prep weekday set in Settings, Home shows a "Today is prep day" link to the page.

## Out of scope
1. "Cooked it" and any change to Pantry Items amounts (step 4).
2. Judging readiness from Pantry Items amounts.
3. Cooking order, timers, scaled ingredient lists.

## Acceptance criteria
1. AC1: Only recipes planned that week are listed, each once; fasts add nothing.
2. AC2: A recipe moves to "Ready to cook" once all its ingredients are Got it, Have or pantry.
3. AC3: A missing ingredient is named under its recipe.
4. AC4: The toggle switches weeks; an empty week says so and links to the planner.
5. AC5: The Home link shows only on the prep weekday.
6. AC6: The page changes no data.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. New `prep.ts`; menu entry in `ui.ts`; route in `server.ts`; link in `home.ts`; tests.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Plan two recipes, mark one recipe's items Got it, open Prep Day.

## Guardrails
1. No database changes.
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Each user sees their own plan, not the household's.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
