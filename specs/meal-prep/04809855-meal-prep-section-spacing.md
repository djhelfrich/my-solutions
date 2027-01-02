---
session_hash: "04809855"
title: "Meal prep: section spacing and titles"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 2
status: approved
---

# Meal prep: section spacing and titles

## Summary
Page sections are clearly separated, each with a large title.

## User requirements
1. "Shooping list blend into this weeks place increate title and add global section apcing"

## Scope of work
1. Home: the "Shopping list" title gets the same large size as "This week's plan".
2. One shared rule: 60px between the main sections of a page, on every page that has them, including ones added later.
3. Smaller sub-headings inside cards and lists are unchanged.

## Out of scope
1. Colors, layout inside a section, and pages with a single section.

## Acceptance criteria
1. AC1: On Home, Top favorites, This week's plan and Shopping list are each 60px apart, and the last two have titles of the same size.
2. AC2: Main sections on other pages have the same gap.
3. AC3: Plan week blocks stay 60px apart, not doubled.
4. AC4: The gap holds on an upright phone.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. Shared rule in `ui.ts`; title size on Home in `home.ts`; a test in `ui.test.ts`.

## Test strategy
`bun test`; spacing checked by eye.

## Smoke test steps
1. Home, Shopping, History and Plan, wide and narrow.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. 60px may feel large on a phone.

## Amendment 1 (draft)
Requirement: "I think the titles should be outside of the bordere area as a global rule". About 2 points.

1. A section's title sits above its bordered or tinted box, never inside it, on every page, including ones added later.
2. Applies to: Home "This week's plan" (the locked tint starts below the title); History metric cards; Shopping "Protein"; Plan week blocks (date range and "locked" badge above the box; multiplier, shopping link and lock button stay inside).
3. Unchanged: the recipe name on a Top favorites slide and on recipe cards (it names the card's content, not a section); popups and the Today flyout.
4. AC5: none of the boxes in item 2 contains its section title.

## Approval
- [x] DJ, 2027-01-02 ("1 yes")
- [x] Amendment 1: DJ, 2027-01-02 ("1 approved"). Item 1 also covers Ingredients, Method and Notes on the recipe page.
