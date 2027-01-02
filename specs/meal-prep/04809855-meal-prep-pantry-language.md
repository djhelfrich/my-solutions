---
session_hash: "04809855"
title: "Meal prep: one name for Pantry Items"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 3
status: approved
---

# Meal prep: one name for Pantry Items

## Summary
The app uses "Pantry Items" for what is at home, and shows that list openly.

## User requirements
1. "Add title Pantry Items: notAlready have keep the languale the same thought out the app so maybe Inventory should be Pantry Items: dont hide list"

## Scope of work
1. The "Inventory" page and menu entry become "Pantry Items" (the address stays the same), including the Got it popup wording.
2. "Already have (N)" becomes a "Pantry Items (N)" title with the list always shown, on Home and both shopping views.
3. "+ pantry" also lists the item on the Pantry Items page (as "have", no count) if it is not there; "− pantry" leaves the page as it is.
4. Lines marked only for this week keep their "have it" label inside that list.

## Out of scope
1. Renaming database tables or files.
2. Changing what Got it, Have it and + pantry do to the shop list.

## Acceptance criteria
1. AC1: No page shows "Inventory" or "Already have".
2. AC2: The list is visible without a tap.
3. AC3: "+ pantry" on a new name adds one entry to Pantry Items; on a listed name adds none.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `ui.ts` (menu), `inventory.ts`, `shop-routes.ts`, `home.ts`; adjust tests.

## Test strategy
`bun test` on in-memory databases.

## Smoke test steps
1. Home, Shopping, Pantry Items, menu on a narrow window.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Household items (toilet paper, detergent) sit under "Pantry Items" too.

## Amendment 1 (approved)
Requirement: "Still PAntry items should have section header title format; the protien requirements should be at the top as a reminder that additional protein is needed". About 2 points.

1. "Pantry Items (N)" is its own section with a section title: on Home, the same size as "Shopping list", 60px below; on the shopping views, the same style as "To buy".
2. The protein amount moves to a plain-text reminder (no background or border; right aligned, in the yellow of the needs-review tag, DJ 2027-01-02) at the top, above the items: "Add protein: 24 oz cooked (about 30 oz raw): chicken, pork, beef or fish." (The 4-week view has cooked ounces only.)
3. The old protein line and Protein box are removed. No reminder when the amount is 0.
4. AC4: on Home and both shopping views the reminder comes before the first item, and "Pantry Items" has a section title.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
- [x] Amendment 1: DJ, 2027-01-02 ("1 approve")
