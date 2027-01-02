---
session_hash: "04809855"
title: "Meal prep: shop from Home and add your own items"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 6
status: approved
---

# Meal prep: shop from Home and add your own items

## Summary
The Home shopping list can be ticked off during a shopping trip, and anything can be added to the list, planned or not.

## User requirements
1. "SHOULD HAVE the feature buttons to update the shopping list form the hiomepage as a fast way to tracking shopping trip"
2. "need to be able to add things to shopping list that arent based on recipes or meal plan"

## Scope of work
1. Home shopping lines get "Got it" / "Undo" and "Have it". A tap returns to the same place in the Home list, and bought lines drop to the bottom.
2. "Got it" on Home opens the same Pantry Items popup as the Shopping page.
3. "Add item" on Home and Shopping: a name and an optional amount in your own words (for example "2 rolls").
4. An added item stays on the list, whatever week is shown, until it is bought or removed. It is shared by all users, like Pantry Items.
5. Added items have "Got it" and "Remove". A bought one shows crossed out for the rest of that day, then leaves the list.

## Out of scope
1. "+ pantry", "Move to Fresh/Stock" and "Need it" on Home.
2. Repeating items on a schedule (staples, a later step).
3. Added items in the History list-size figures.

## Acceptance criteria
1. AC1: A Home tap changes the same state the Shopping page shows, and stays on Home.
2. AC2: "Got it" on Home shows the popup; saving or skipping returns to Home.
3. AC3: An item added with no plan at all shows on Home and both shopping views.
4. AC4: A blank name is refused; the same name twice is listed once.
5. AC5: A bought added item leaves the list the next day; "Remove" takes it off at once.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. New `extras.ts` (one new table, added only; tracked in the event log), `shop-routes.ts`, `home.ts`; update the test that says the Home list has no buttons.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Smoke script copy, narrow window: add "Paper Towels", tap Got it on two lines from Home.

## Guardrails
1. Stop the server and back up `meal-prep.db` before the build starts (new table).
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. The Home list is long on a phone; shortening it would be a separate change.

## Amendment 1 (approved)
Requirement: "Add shopping list item should be like adding a pantry item essentially same thing right? Aside from not knowing the exipration date Also should be a button and use popup modal like what done for today button on home page ux". About 3 points.

1. An "Add item" button replaces the inline name and amount boxes, on Home and both shopping views.
2. It opens a popup that moves like the Today card (slides in from a random side, grows; no motion with reduced motion). It closes with ✕, Esc or a tap outside.
3. Fields as on Pantry Items, without the expiry date: name, Food or Household, count it or not, how many, weight or volume, unit. Only the name is required.
4. The list shows those details ("Paper Towels — 2 × 6 count"). On "Got it" the Pantry Items popup opens already filled in, so only the expiry date is left.
5. Without JavaScript the form stays in the page.
6. AC6: the button opens the popup; AC7: the details appear on the list and prefill the Got it popup.

## Approval
- [x] DJ, 2027-01-02 ("2 approve")
- [x] Amendment 1: DJ, 2027-01-02 ("1 approve")
